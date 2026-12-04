# Tasks

## 1. Move plan

- [x] 1.1 Add `src/cue_move.lua` and plan a move from cue rows, target marker ids, and a destination executor and track. A changed executor rewrites that marker through `edit_fields` and keeps the cue number, cue name, command, fade, delay, time, and marker id. The same executor leaves the marker name unchanged. A cue already on the destination is omitted. When every target is already there, the plan is a no-op and names no write. Refuse the whole plan for a missing, nil, or negative id, an unlinked cue, a marker id held by an item outside the targets, a missing item, a missing executor, or a missing track, using the messages in the cue-editor delta. Verify these cases in `tests/cue_move_test.lua` and that `lua tests/cue_move_test.lua` exits 0.
- [x] 1.2 Refuse a new-track name that is empty after trimming, or that matches the executor or one of its children. A name with surrounding spaces stores the trimmed name. Verify the messages `The track needs a name.` and `A track with that name already exists.` in `tests/cue_move_test.lua` and that `lua tests/cue_move_test.lua` exits 0.
- [x] 1.3 Plan the new child as the last child with folder depth `-1`. A plain executor changes from depth `0` to `1`. The track that previously closed the executor has its depth increased by 1, including a closer of `-2` that becomes `-1`. A following track stays outside the executor. Verify the plain Main followed by Video, the Main whose last child already closes it, and the nested child folder in `tests/cue_move_test.lua` and that `lua tests/cue_move_test.lua` exits 0.

## 2. Apply

- [x] 2.1 Apply an accepted plan in one undo named TCM Move. Move each item onto the destination track and keep its position, length, and fade-in. Write only the planned marker names. Insert the child after the executor's last track, set the planned depths, and store the color the same way the track-color action does. A cleared color stores no custom color. A no-op or a refusal adds no undo and writes nothing. Verify with a fake REAPER in `tests/cue_move_test.lua` that one TCM Move restores the items, the marker names, and a removed first child, and that `lua tests/cue_move_test.lua` exits 0.
- [x] 2.2 When a marker write fails, undo that block before returning, leave every cue on its previous track, leave no new track, and set the notice `The marker write failed.` Verify the fake undo list does not keep TCM Move and that `lua tests/cue_move_test.lua` exits 0.

## 3. Row menu

- [x] 3.1 Add `Move exec` and `Move track` to the row menu. Choosing one stores the `menu_targets` ids and opens one modal on the following frame. `Move exec` lists executors in project order and offers no new executor, beside that executor's own track, its children in project order, and `New track`. Selecting a row does not move. `Move track` lists the clicked cue's executor the same way and lists no other executor. A cue with no executor does not open the modal. `New track` asks for a name and a color in that modal and confirms into the apply path. Dismissing the modal or drawing the menu writes nothing and adds no undo. The Executor cell menu gains neither entry. Verify `tests/cue_list_view_test.lua` requires both entries on the row menu, requires them absent from the Executor cell menu, requires `BeginPopupModal` for the move, and requires no move call while the menu body is drawn, and that `lua tests/cue_list_view_test.lua` exits 0.
- [x] 3.2 In the cue list section of `docs/manual.md`, say that the row menu moves the clicked cue or the selection onto another track of an executor, or onto a new child track named and colored there, and that moving to another executor rewrites the marker's executor. Verify the manual contains that statement.

## 4. Check

- [x] 4.1 Run `sh scripts/check.sh` and record the result, including a failure.
