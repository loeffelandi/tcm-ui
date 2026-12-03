# Design

## Context

See proposal.md for why. The current code, in the tree with `cue-window-modules` applied:

- `src/cue_window/table.lua:539-560` draws the `neben` layout by looping over every executor folder. Each folder gets its own child, heading, table, nine `TableSetupColumn` calls, and its own clipper pass. With 40 executors that is 40 tables per frame, each about `width / 40` wide.
- `scripts/tcm-cues.lua:202` calls `view.frame_index(rows, rate)` on every frame. It copies all cues, sorts them again although `capture().ordered` is already sorted (`src/reaper_host.lua:191-202`), and builds `at`, `by_folder`, `duplicates`, and `colors`. A filter or a live row outside the filter adds a second full index (`tcm-cues.lua:204-206`).
- `src/cue_window/toolbar.lua:173` calls `view.time_clashes` over every cue on every frame: one key string per cue, one group per folder and frame number, four `string.format` calls per group through `clock_text`, and a sort. At 1000 cues that is roughly 8,000 to 10,000 Lua objects per frame while 40 rows are drawn.
- A visible row allocates roughly 40 objects: four `field_apply` closures that exist even when nothing is edited, a `target_ids` table, a `duplicate_times` table plus key, eleven token and display-id strings, and about 24 strings from timecode and delta formatting.
- `src/cue_window/table.lua:497-506` resolves the scroll target and the open command menu with `include_row`, a linear scan over that table's rows, called once per table plus once more when scrolling. A far target makes `IncludeItemByIndex` expand the display range to everything in between.
- `src/cue_window/theme.lua:247-258` calls `ColorFromNative` uncached once per pane heading, and `theme.tab` pushes up to eight style colours per tab per frame.
- The loop has no idle gate: every deferred frame reads the playhead, the selection, the project state count, `last_played`, `visible`, `frame_index`, and `time_clashes`, whether or not anything changed.
- The recorded profile is 1050 rows and 40 executors. That project is generated, so its numbers mix the synthetic worst case with a real show.

## Goals / Non-Goals

**Goals:**

- Find where the frame time actually goes in the current tree before changing the draw path.
- Stop paying a full copy, sort, index build, and clash scan on a frame where nothing changed.
- Make the `neben` layout's cost follow the visible columns, not the executor count.
- Stop allocating objects per visible row that no frame reads.
- Make an untouched window cost almost nothing, without stepping a running fade bar.
- Keep the numbers checkable and repeatable in the change.

**Non-Goals:**

- New widgets, a layout redesign, or different column contents.
- The arrange follow loop and `tcm-arrange.lua`.
- Rewriting the draw path for a native renderer.

## Decisions

### Measure in four segments first

One frame is split at four points: after `host.list_cue_rows`, after `view.visible`, after the table draw, and at the end of the loop. 300 samples per layout go to a ring buffer and are written to `tcm-cues-err.txt` on request. The same probe runs on a generated 1000-cue project and on the operator's real show, because the recorded profile's 40 executors are synthetic and may not describe the case that feels slow.

Alternative: trust the recorded profile. Rejected. It predates the `cue-window-modules` refactor, and it cannot say whether the cost is the row model, the table setup, or the per-cell drawing.

### The frame index is built from the sorted snapshot, not rebuilt

`capture().ordered` is already sorted by time. `frame_index` therefore stops copying and sorting: it builds its lookup tables from the snapshot table directly and caches them under the project state count plus the frame rate. The filtered variant is built only when a filter is active, and from the filtered list, not from a fresh full copy.

This is the single largest model win, because it removes an `n log n` sort plus a full copy from every frame, including frames where nothing changed.

Alternative: keep the sort and rely on the clipper to hide it. Rejected. The clipper hides rows, not the model, and the sort is exactly the cost that the existing "same order of work" requirement was meant to forbid.

### Clash detection runs on change, not per frame

`time_clashes` is computed when the project state count, the frame rate, or the layout's need for it changes, and cached. The toolbar's clash indicator reads the cache. Its result is a small table of groups, not a per-frame list of strings.

Alternative: keep the per-frame scan and only cache `clock_text`. Rejected. The key strings and group tables dominate the allocation, not the format call.

### Per-row allocations are hoisted or dropped

The four `field_apply` closures are created only for the row whose field is being edited, not for every visible row. `target_ids` is computed once per frame for the selection and consulted per cell. `duplicate_times` is cached per marker id alongside the display strings. Token and display-id strings are built once per row per frame from a cached prefix.

Alternative: accept the churn and tune the collector. Rejected. It is the tail of the frame-time distribution that the budget measures, and a tuned collector only moves the pause.

### The side-by-side layout draws only visible columns

The `neben` layout gets a horizontal scroll container and a computed column range: a minimum column width, the current scroll offset, and the content width decide which executor columns are submitted. One column on each side is drawn as a margin so scrolling does not show a gap.

This is also the layout fix: 40 columns of 25 pixels are not readable, and no amount of micro-optimization makes 40 tables per frame cheap.

Alternative: cap the layout at a fixed number of columns and page with tabs. Rejected. That is a second navigation model next to the existing tabs layout, and it hides executors the operator expects to see by scrolling.

### Clipper inclusion uses an index

A `marker_id -> row index` map is built once per drawn table, so `include_row` is a lookup instead of a scan. The map is built from the same `drawn` list the clipper uses, so the two cannot disagree. The scroll target is only requested when the marked cue is outside the viewport, so a far jump does not make ImGui draw every row in between.

Alternative: keep the scan. Rejected. It is waste proportional to the executor count, which is exactly the dimension this change is about.

### Filtered rows are cached per invalidation key

When a search or a filter is active, `view.visible` copies every match on every frame. The result is cached under a key of project state count, search text, executor filter, track filter, and sort. With no search and no filter the cache is bypassed and the snapshot is returned as it is today.

Alternative: cache unconditionally. Rejected. The uncached path already returns the existing table without copying, and a cache in front of it would only add an invalidation bug.

### The window stops drawing when nothing changed

The loop checks four cheap conditions before submitting a frame: whether ReaImGui reports input since the last frame, whether the project state count changed, whether the playhead moved, and whether a text field or a popup is open. When none is true, the loop re-defers without touching ImGui, so the previous frame stays on screen.

While a fade bar is inside its fade window, the gate stays fully open, because a one-second fade sampled at ten hertz visibly steps. While playback runs without an active fade, the gate opens on a timer at ten to twelve frames per second for the countdown. The playhead and `last_played` are read only while playback runs or live mode is on, and the marked row is otherwise left as it is.

The risk is that a frame submitted by another script invalidates ImGui's state. The gate therefore also opens when the window's size or dock changed, which is read without submitting a frame.

Alternative: keep drawing every frame and lower the rate to 30 Hz. Rejected. It still costs half of what it costs now while nobody is looking, and it halves smoothness during interaction, which is when the operator needs it.

### Display strings are cached per row and field

Timecode, delta, fade, and delay strings are rebuilt only when the row's value or the frame rate changed. The cache is keyed by marker id and field, and dropped wholesale when the project state count changes.

Alternative: cache the whole cell widget tree. Rejected. ImGui widgets are submitted per frame by design and cannot be reused.

## Risks / Trade-offs

- [A missed invalidation key shows an old cell] → The cache key includes the project state count, which changes on every write. Tests cover a write, a search change, and a theme change.
- [Skipping frames leaves ImGui's state stale] → The gate reads the window size and the input state without submitting a frame. A smoke test collapses and expands the window while idle.
- [Horizontal scrolling in `neben` changes how the layout feels] → Columns stay in their order and one margin column is drawn on each side. The change records a before and after screenshot in its verification.
- [The 10 ms budget is not reachable with these levers] → The fourth measurement decides. The change stops and reports which segment is still over budget instead of shipping a hidden rate cut.
- [The operator's show has few executors and the felt cost is elsewhere] → The second profile point runs on that show, and the split names the segment.

## Migration Plan

No data migration. The change touches the draw path and the loop gate only. Rolling back restores the previous draw path; the cached values are in memory and disappear with the script.

## Open Questions

None that change the spec. The minimum column width and the exact margin are set during implementation against the theme's metrics.
