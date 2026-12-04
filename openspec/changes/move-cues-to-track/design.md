# Design

## Context

See proposal.md for why. The row menu in `src/cue_window/menus.lua` already chooses its cues with `menu_targets`: the selection when the clicked cue is selected and more than one cue is selected, otherwise the clicked cue. The Executor cell menu in `src/cue_window/executor.lua` is only the color controls. Marker names are planned by `cue_editor.edit_fields`, which patches the executor and writes the canonical name for the active dialect. A childless executor stays a plain track; the first child must make it a folder without pulling the next track in, which is the rule in ADR 0015. `executor_tracks.ensure_folder` inserts a new folder at the end of the project and is the landing path, not a way to add a child.

## Goals / Non-Goals

**Goals:**

- One pure plan that decides the cues, the destination, the marker names, and the folder depths before any write.
- One undo named TCM Move when something changes, and no undo when the plan refuses or changes nothing.
- The new child is the last child of that executor, and every track that was outside it stays outside.

**Non-Goals:**

- An ADR. The rejected alternatives are local to this menu.
- A new executor, a shortcut, or a change to dragging items in the arrange view.

## Decisions

1. `Move exec` and `Move track` are entries in the row menu. Choosing one stores the target marker ids and, for Move track, the clicked cue's executor, then opens one modal on the following frame. `Move exec` lists the executors in project order beside the selected executor's own track, its children in project order, and `New track`. Selecting a row does not move. `Move` confirms an existing track. `New track` reveals a name field and a color editor in that same modal, and `Create` confirms. `Move track` uses the same modal with the executor fixed, so no other executor is listed. Dismissing the modal clears that stored choice and writes nothing. The Executor cell menu is left as it is. The rows are radio buttons. A `Selectable` closes the surrounding popup in this ReaImGui build, which the executor-mode dialog already ran into.

   Invariant: opening the menu and either entry writes nothing. A violation moves a cue or adds TCM Move before a track is confirmed. The menu-body test detects a write on the open path.

   Rejected: a chain of menu popups, one for the executor, one for the track, and one for the new name. The operator asked for one modal after finding that chain unusable. Rejected: one Move entry that always asks for an executor first. That adds a step to the common case, a move inside the current executor. Rejected: putting the entries on the Executor cell. That cell sets a track color for every cue on the track, and a move is about the clicked cue or the selection.

2. A new module `src/cue_move.lua` plans the move and does not call REAPER. It takes the project's cue rows, the target ids, the destination executor and track, and the track rows with their folder depths. It returns a refusal with one of the spec's messages, a no-op, or a plan: the items that change track, the marker names to write, and any child to create. The marker name for a changed executor comes from `edit_fields` with the executor patched, so the dialect stays the one the list already writes. A cue that is already on the destination is omitted. When every target is already there, the plan is a no-op. A missing, nil, or negative id, an unlinked cue, a shared marker id held by an item outside the target set, a missing item, a missing executor, or a missing track refuses the whole plan. The name check trims spaces and refuses an empty name or a name equal to that executor or one of its children.

   Invariant: a refusal and a no-op describe no write. A violation would create the track or rewrite one marker while leaving another target behind. `tests/cue_move_test.lua` feeds the rows and asserts the plan.

   Rejected: planning inside `menus.lua`. That cannot be tested without ImGui, and the refusal rules would sit next to the popup code. Rejected: recreating the cue item on the destination track. That drops the item length and the fade-in handle. The item moves onto the destination track and keeps its position, length, and fade-in.

3. The host applies an accepted plan inside one `TCM Move` block, after the plan has passed. It inserts the child directly after the executor's last track, sets the name and the color with the same native color the track-color action stores, and applies the depth edits from the plan. A cleared color stores no custom color. It then moves each planned item and writes each planned marker name. The block records track configuration, items, and markers (`1|4|8`). A flag of `-1` still leaves marker edits out of this step. The length update the executor mode already applies, and the executor icon, run inside the block, so they are not a second undo. The arrange refresh runs after the block closes. If a marker write fails, the block is undone immediately, so the project shows no TCM Move and no half-applied track. The notice is the plan's message, or `The marker write failed.`

   The depth rule: a new child is the last child and its folder depth is `-1`. The track that previously closed the executor has its depth increased by 1. A plain executor changes from depth `0` to `1`, and the new child is the closer. A closer that shut more than the executor, such as `-2` after a nested child folder, becomes `-1`, so the nested folder still closes and the new child closes the executor.

   Invariant: a track that sat outside the executor still sits outside it, and the new track is that executor's last child. A violation swallows the following track into the executor. The depth tests are a plain Main followed by Video, a Main whose last child already closes it and is followed by Video, and a nested child folder whose last track closes two levels.

   Rejected: `ensure_folder`. It appends a folder at the project end and the landing pass then clears a childless folder back to depth `0`. That cannot insert a child under an existing executor.

4. The lists read the snapshot the cue list already holds. The planner runs when the user confirms, not while rows are drawn. A frame with no move popup open adds no track enumeration for this feature.

   Invariant: a closed menu does not plan a move. The redraw stays inside the existing frame budget. A test that draws the menu body and records no plan call detects a violation.

## Risks / Trade-offs

- [Folder depth is one integer per track, and a wrong closer swallows the next track] → The depth function is pure and the three cases above are tests. The host applies those edits and does not invent a second correction.
- [A marker write fails after the item has moved] → The block is undone before the user sees the result. The notice is the existing marker-write failure.
- [The destination is deleted while the modal is open] → Confirm plans against the current snapshot and refuses with the spec's message. The modal does not keep a track index.
- [Two items share a marker id] → The plan refuses, because rewriting the marker would change the executor of the item that stays.

## Migration Plan

No project conversion and no installer change. Existing cues stay where they are until the user moves them. Rollback is reverting the change. A move the user already confirmed is removed with the undo step TCM Move. A move that created the first child restores the plain executor track on that undo.

## Open Questions

None.
