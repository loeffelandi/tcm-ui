# Design

## Context

`draw_rows` calls `view.delta_text` and `view.countdown_fill` for every drawn row. Both call `by_time`, which copies and sorts every cue. `delta_text` reaches `neighbor`, which calls `by_time` again. `host.list_cue_rows` sorts the cached snapshot on every frame. `view.visible` copies every row even with an empty search. `duplicate_times` scans all cues per row. `push_theme` re-reads 11 theme keys and builds about 50 tables per frame. `host.track_context` calls `GetTrack` per folder and child. `read_program_end` walks every track and item on every state change. `land_markers` rescans the project per created item.

## Goals / Non-Goals

**Goals:**

- Per-frame work grows with the visible rows, not with visible rows times all cues.
- One sort and one theme read per frame at most.
- Large shows stay interactive in list, side-by-side, and tab layouts.

**Non-Goals:**

- Changing the visual design, column order, or filter semantics.
- A virtualised model that keeps rows alive between frames.
- A profiler in the shipped script.

## Decisions

**1. One frame index.**
`cue_list.frame_index(rows, fps)` returns the ordered rows, an id-to-position map, a duplicate map keyed by folder and cue number, the folder list, and rows per folder. `delta_text`, `gap_text`, `countdown_fill`, and `duplicate_times` take that index and run in constant time per row. The index is built once in `loop` and passed into `draw_rows`.
Alternative rejected: memoising `by_time` in a module-level cache keyed by row identity. The rows change every frame, and the cache would be another invalidation bug.

**2. The snapshot owns the sort.**
`capture` sorts a copy once and stores it as `snapshot.ordered`. `list_cue_rows` returns that list without sorting. `with_marked` inserts the one missing row at its ordered position instead of sorting the filtered list.
Alternative rejected: sorting in `list_cue_rows` only when the state changed. The state object is already there, but the in-place sort of the shared array remains a trap for any caller.

**3. Draw only the visible rows.**
When `ImGui_ListClipper_Begin` exists, the row loop is driven by `Step`, with the row count from `#drawn`. Without the API, the current loop stays. The table flags and column setup are unchanged.
Alternative rejected: manual culling from the scroll position. It duplicates ImGui's row height and clipping maths and breaks with wrapped text.

**4. Filter without copies.**
`visible` returns the snapshot rows when the query is empty, no filter is set, and live mode does not need an inserted row. A search copies only matching rows, as today. Folder lists and per-folder rows come from the frame index. `executor_color_of` reads the folder map in the index.
Alternative rejected: caching the projection per query string. A search changes on every keystroke and the rows change on every edit; the cache would miss almost always.

**5. Cache what is constant for a frame or a snapshot.**
- Frame rate: one `host.frame_rate()` per frame.
- Theme: read once and refresh when one probe key changes or every two seconds; cache the style list and push the cached colours each frame.
- Packed colours: memoise `imgui_color` by native value; clear on a theme refresh.
- Track context: store the track handle in each folder and child during the scan and compare the selected handle once per frame.
- Marker lookup: `marker_by_id` on the snapshot.
- Program end: find the program item during the scan and read only its position and length afterwards.
Alternative rejected: leaving the caches out and relying on the APIs being cheap. The calls are cheap individually; the counts are the problem.

**6. Two-phase landing and batched writes.**
`land_markers` creates all items, then calls `capture` and `lengths_for` once and applies the lengths. `set_executor_color` runs inside one batch and resolves markers through `marker_by_id`.
Alternative rejected: keeping the per-item rescan and relying on `structure_dirty`. Correct, but still quadratic.

**7. Per-row strings and popups.**
Each row stores `id_text` at scan time. `BeginPopup` is called only for the row whose menu is open; other rows skip it.
Alternative rejected: caching `tostring` in a global weak table. More state, no clearer win.

## Risks / Trade-offs

- The clipper changes which widgets are submitted per frame; a table state that depends on all rows being submitted could regress → verify sticky headers, column widths, and the row menu in all three layouts.
- A two-second theme refresh can lag a theme switch → one probe key per frame detects most switches immediately; the timer is a fallback.
- A cached program item can go stale when the item is replaced → the snapshot state invalidates it; verify with a moved program item.
- The index adds memory proportional to the cue count → 1000 rows of small tables is well below the audio buffers REAPER already holds.

## Migration Plan

No data migration. The change is runtime behaviour; a rollback is a revert.

## Open Questions

None.
