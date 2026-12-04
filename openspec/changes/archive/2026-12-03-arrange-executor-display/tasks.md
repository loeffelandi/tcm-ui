# Tasks

## 1. The length and the line

- [x] 1.1 Add pure functions in `src/executor_timeline.lua` for the item line, the hover text, and the item length. The line is the cue number and the cue name joined by one space, with empty parts omitted. The hover text carries the command, the cue command, the fade, the delay, and the marker id. Status length runs to the next cue of that executor across sub-tracks. Off and Kill end the previous hold and are themselves half a second, or the fade when the fade is longer. The last holding cue runs to the program end, or 4 seconds when that end is not after the cue. A gap that is not positive stays half a second. A fade longer than the span widens the item to the fade. Delay does not change the length. Bump length is half a second, or the fade when the fade is longer, and does not run to the next cue. A missing mode is status. Verify each scenario from this change in `tests/executor_timeline_test.lua`, and `sh scripts/check.sh`.

## 2. Store the fields where the arrange does not paint them

- [x] 2.1 Keep the cue fields on the item extended state as the same key=value lines, and leave the item notes empty when those notes are cue fields. A read with empty extended state and key=value notes still uses the notes, then writes them across. Other note text stays. The take name is the item line from 1.1. `host.add_cue_item` uses the planned length instead of a fixed half second. Verify `tests/executor_timeline_test.lua` checks the host writes the take name from the line function and does not write the field lines into the notes, and `sh scripts/check.sh`.

## 3. Follow length, fade, and hover

- [x] 3.1 From the arrange defer loop, apply the planned length and set the fade-in length to the stored fade. A fade-in that differs from the stored fade is stored as the fade and the marker name is rewritten, keeping the marker id. A right edge that differs from the plan is reset and does not change the fade or the marker time. The loop's own writes do not count as an edit. Hovering a cue item shows the hover text from 1.1. Verify `tests/executor_timeline_test.lua` checks the arrange script calls that follow, and `sh scripts/check.sh`.

## 4. The mode on the folder track

- [x] 4.1 Store `status` or `bump` on the folder track. Missing means status. Sub-tracks read the folder. The folder name does not change. The folder track icon shows the choice. An action on the selected track toggles the folder, including when the selected track is a child. Register that action from `scripts/install.sh` the same way as the color action. Verify `tests/executor_timeline_test.lua` checks the toggle targets the folder and the icon follows the stored choice, and `sh scripts/check.sh`.

## 5. The color action colors the selected track

- [x] 5.1 A selected folder still sets the executor color. A selected child sets that child's color only and does not change the folder color, the marker names, or the marker colors. A track outside a folder sets its own color and does not rewrite a marker name. The picker window stays. Verify `tests/cue_list_view_test.lua` checks the child path calls `host.set_child_track_color` and that path does not call `set_marker`, and `sh scripts/check.sh`.

## Workflow follow-up

- The Executor cell gradient stays in `executor-cell-gradient`. Do not paint the cell in this change.
- This change replaces the main-spec rule that a child track sets the folder color.
