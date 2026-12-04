# Design

## Context

See proposal.md for why. The cue list toolbar ends in a right cluster: the time-clash icon when needed, Help, a split, and the settings gear. The gear is the rightmost control. Icon buttons take a tooltip as their label and draw a line icon from `theme.paint_icon`. A named REAPER action is already resolved by walking `CF_EnumerateActions` and run with `Main_OnCommand`, locally in `cue_items.lua` and `scripts/tcm-arrange.lua`. The stock action is `Markers/Regions: Export markers/regions to file`. It opens REAPER's save dialog and writes markers and regions in the ruler's time unit. The window already refuses edits while another project tab is active and shows `This window edits <project>. Switch back to that project to edit.`

## Goals / Non-Goals

**Goals:**

- One idle icon immediately before the settings gear.
- On click, and only while the shown project is active, run that stock action.
- A missing action sets one English notice and runs nothing.

**Non-Goals:**

- An ADR. The rejected alternatives below are local to this control.
- A CSV writer, a path of our own, or a change to the ruler time unit.

## Decisions

1. The control is an `icon_button` with tooltip `Export markers` and a new line-icon kind `export`, drawn in `paint_icon` like the gear. It sits in `right_tools` immediately before `settings_menu`, and that cluster's reserved width grows by one 22px button plus the item spacing. The gear stays last.

   Invariant: the gear is still the rightmost control, and the export icon is the control before it. A violation either hides the export or pushes the gear off the right edge. The toolbar string test detects a missing tooltip or a gear that is no longer last.

   Rejected: an icon to the right of the gear. That breaks the cue-editor rule that the gear is the last control. Rejected: a control inside the settings menu. That costs a second click, and an icon-only control inside a text menu is not the hover icon the toolbar already uses.

2. The click resolves `Markers/Regions: Export markers/regions to file` and calls `Main_OnCommand` only when the window's project is the active project. The lookup runs on the click, never while drawing. A found command id is remembered for later clicks. A miss is not remembered, and the notice `Marker export is not available.` is set. The other-tab click does not look up or run the action, and does not replace the existing project notice.

   Invariant: the action runs only for the project the window shows, and only while that project is active. A violation exports the other tab. The other-tab test detects a call. A frame that enumerates actions violates the redraw rule. A test that draws a frame and counts zero enumerations detects it.

   Rejected: writing the CSV in TCM-UI. That owns a second format and a save path, and it drifts from the file Timecode Mate imports. The cost of the stock action is that regions are included and the time text follows the ruler. Rejected: sharing the lane-action lookup in `cue_items.lua`. That couples the toolbar to item landing for a twenty-line loop.

3. The click adds no undo block and does not write markers or items. Cancel is REAPER closing the dialog with no file. The window does not redraw while that dialog is open.

   Invariant: after a click, the undo list and the project snapshot are the same as before it. A test with a fake that records `Main_OnCommand` and undo blocks detects a write.

## Risks / Trade-offs

- [The action name differs on a REAPER build] → The missing-action notice is the failure the user sees. The test locks the exact string `Markers/Regions: Export markers/regions to file`. If a real build uses another string, stop and report it.
- [The dialog blocks the cue window until it closes] → Accepted. The export is not on the frame path.
- [Times in the file follow the ruler unit] → Out of scope. The dialog is REAPER's, so the file matches what the action list already writes.
- [Regions are in the file] → Out of scope. Filtering them would be a writer of our own.

## Migration Plan

No project conversion and no installer change. Rollback is reverting the change. No file and no undo step are left behind by the control itself.

## Open Questions

None.
