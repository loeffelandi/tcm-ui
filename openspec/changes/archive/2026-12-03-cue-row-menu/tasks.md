# Tasks

## 1. Selection and columns

- [x] 1.1 Remove the checkbox column and the Color column, select a cue on click, extend with Shift-click, and toggle with Command-click, and verify `sh scripts/check.sh` exits 0 with tests for those three gestures and for the absence of a checkbox column
- [x] 1.2 Stop forcing a column width every frame so a dragged heading stays where it was moved, and verify the cue list script no longer calls `TableSetColumnWidth` on each draw and `sh scripts/check.sh` exits 0

## 2. Row menu

- [x] 2.1 Open one menu on right-click that sets or clears the cue color, tint every cell of that row except Executor, and apply the color to the whole selection only when the clicked cue is selected, and verify `sh scripts/check.sh` exits 0 with tests for the tint, the skipped Executor cell, a lone cue, and a shared selection
- [x] 2.2 Move Name, Interval, and Rename into that menu, remove them from the toolbar, and keep the existing rename rules on the same cues the color would change, and verify the toolbar script no longer draws those three controls and `sh scripts/check.sh` exits 0
- [x] 2.3 Rest every cell as text, edit a field only on a later plain click of an already selected cue, and open the row menu with BeginPopupContextItem so a right-click reaches it, and verify `sh scripts/check.sh` exits 0
- [x] 2.4 Add Add above, Add below, and Delete to that menu, place the new cue halfway toward the neighbor or one second away, delete the selection only when the clicked cue is selected, and verify `sh scripts/check.sh` exits 0 with tests for those times

## Workflow follow-up

- Archive `cue-list-columns` and `cue-list-toolbar` before this change.
- Replace the Color-column sentence, the checkbox selection sentence, and the toolbar sentence that still requires Name, Interval, and Rename.
- Then archive `cue-row-menu`.
