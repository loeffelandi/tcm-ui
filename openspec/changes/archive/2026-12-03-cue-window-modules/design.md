# Design

## Context

`scripts/tcm-cues.lua` mixes the entry point with everything the window does: state tables at file scope, theme reading, icon painting, toolbar, table, menus, undo wrappers, and the deferred loop. `src/reaper_host.lua` mixes the public API with the storage codec, the project scan, marker and item writes, executor folders, follow loops, hover, and theme buttons. The pure modules already show the better shape: data in, decision out, no host dependency. This change extends that shape to the two large files without changing behaviour.

## Goals / Non-Goals

**Goals:**

- One place creates the ImGui context, the host, the UI state, and the wiring: the entry script.
- Domain modules are stateless. The snapshot, batch, caches, and undo blocks have exactly one owner.
- The entry script and the host façade become readable in one sitting.
- Each stage is a separate commit with `sh scripts/check.sh` green and a manual smoke pass.
- No observable behaviour change.

**Non-Goals:**

- Splitting `src/cue_list.lua`, `src/marker_syntax.lua`, or `src/executor_timeline.lua`. They are cohesive; revisit if one passes 800 lines.
- A widget framework, a class per control, or an event bus.
- Fixing bugs found on the way. They get their own change.
- Changing any requirement in `openspec/specs/`.

## Decisions

**1. The entry script is the composition root.**
`scripts/tcm-cues.lua` creates `ctx`, `host`, `view`, `editor`, `frames`, `chrome`, the `ui` table, and the state. It owns `loop`, layout dispatch, the popup hand-off, and the error path. It requires the window modules and calls them. Target: under 350 lines.

**2. Window modules receive one explicit `ui` table.**
`ui` is a plain table created once in the entry script:

- `reaper`, `ctx`
- `host`, `view`, `editor`, `frames`, `chrome`
- `roles` (theme colours), `state` (the UI state object)
- `commit(label, fn)`, `mark_popup(open)`
- `last_error`, `status` (the status line)

Modules read `ui` and write only `ui.state` and their own `ui` fields. They do not create module-level mutable tables and do not require `reaper_host`. The entry script is the only writer of the wiring keys.
Alternative rejected: an event bus or a service locator. Both hide who calls whom, which is the problem this change removes.

**3. The host is a façade over stateless domain modules.**
`src/reaper_host.lua` keeps `new()`, the snapshot, `batch`, `invalidate`, `remember_marker`, the caches, and the public methods. Each public method is a short composition of domain calls. The domains:

- `src/cue_fields.lua`: encode, classify, read, write, migrate item fields; item state and notes; the colour helpers move to `src/cue_color.lua`.
- `src/project_scan.lua`: `assign_tracks`, `read_markers`, `scan_project`, the program item, and the item-key map.
- `src/arrange_follow.lua`: pure plans for marker positions, item length and fade, and hover text.
- `src/executor_tracks.lua`: folder creation, mode read and write, icons, executor and child colours, track context.

The façade is the only place that calls `invalidate` or touches the snapshot. Domain modules take `api` and data, return data or write through an explicit item handle, and never cache.
Alternative rejected: a module per host method. It produces many tiny files and spreads the cache rules again.

**4. One cache owner, one invalidation rule.**
The snapshot, the batch flag, `followed_state`, `display_state`, `display_written`, and the theme patch state stay in `new()`. A domain module that changes the project returns a value; the façade decides whether to remember, invalidate, or batch.
Alternative rejected: letting `project_scan` own the snapshot. The scan would need the invalidation rules that the façade and the batch depend on.

**5. Flat host modules, one subdirectory for the window.**
The host domains use flat names next to `marker_landing` and `executor_timeline`. The window modules live in `src/cue_window/` because they form one unit and share `ui`; `require("cue_window.table")` resolves through the existing `src/?.lua` path with Lua's dot-to-slash rule. No package-path change.
Alternative rejected: `cue_window_*.lua` flat names. The prefix is noise and the directory makes the unit visible.

**6. Order: foundation, fixes, hot paths, then split.**
Implement after `repo-hygiene` (fake REAPER, parse pass), `cue-window-reliability` (edit sessions, undo helper), `cue-marker-consistency` (marker link state), and `cue-list-frame-budget` (frame index, cached constants), so the split moves finished code instead of code that is about to change. Each stage below is a commit:
1. `cue_fields` and the colour move.
2. `project_scan`.
3. `arrange_follow`.
4. `executor_tracks`.
5. The host façade shrinks.
6. `cue_window/state`.
7. `cue_window/theme`.
8. `cue_window/input`.
9. `cue_window/editing`.
10. `cue_window/toolbar`.
11. `cue_window/table`.
12. `cue_window/menus` and the entry script.

**7. Size targets are review triggers, not gates.**
Entry under 350 lines, host façade under 500, each host domain under 400, each window module under 500. A module that grows past its target is a signal to look at the boundary, not an automatic split. If `table` passes 500, split the executor cell into its own module before splitting anything else.

**8. Behaviour stays frozen.**
The existing tests and the manual smoke list are the characterization. A stage that changes a rendered label, an undo name, a draw order, or a write order has changed behaviour and must stop. If a bug surfaces, record it and open a separate change.

## Risks / Trade-offs

- Moving ImGui calls can change widget IDs and draw order → keep IDs derived from the marker id and the same call order; smoke every layout, menu, and popup.
- Moving host writes can change undo and invalidation timing → the façade keeps `begin_batch`/`invalidate`; fake tests assert block pairing and one snapshot per batch.
- A large diff is hard to review → one module per commit, no mixed renames, `check.sh` per stage.
- Two modules may need a helper that lives in the other → move the helper down into a pure module, never require sideways between window modules.
- The split can stall on the UI because there is no ImGui test harness → extract pure decisions first, keep a written manual smoke list per stage.

## Migration Plan

No data migration and no user-visible change. Each stage is independently revertable. The recommended sequence is `repo-hygiene` → `cue-window-reliability` → `cue-marker-consistency` → `cue-list-frame-budget` → this change.

## Open Questions

None.
