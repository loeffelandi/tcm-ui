# Tasks

## 1. Toolbar icon

- [x] 1.1 Draw an idle line icon named `export` in `src/cue_window/theme.lua`, and add an icon-only button with the tooltip `Export markers` in `right_tools` immediately before the settings gear. Grow that cluster's reserved width by one 22px button plus the item spacing. The gear stays the rightmost control, and the button does not look armed. Verify `tests/cue_list_view_test.lua` requires the tooltip `Export markers` before the settings gear, requires the gear to stay last, and `lua tests/cue_list_view_test.lua` exits 0.
- [x] 1.2 In `docs/manual.md`, in the cue list section, say the toolbar icon Export markers opens REAPER's marker and region export. Verify `lua tests/install_keys_test.lua` exits 0 and the manual contains that statement.

## 2. Export click

- [x] 2.1 On click, while the window's project is the active project, resolve `Markers/Regions: Export markers/regions to file` and run it with `Main_OnCommand`. Remember a found command id. Do not add an undo block and do not change markers, items, or the selection. A project with no markers, one marker, many markers, two markers that share a name, or a marker renamed outside the window still runs that one action and leaves those markers in place. Verify with a fake in a new `tests/marker_export_test.lua` that records the command and the undo list, and that `lua tests/marker_export_test.lua` exits 0.
- [x] 2.2 While another project tab is active, do not look up or run the action, do not write a file, and do not replace the existing notice that names the project the window edits. Verify that case in `tests/marker_export_test.lua` exits 0.
- [x] 2.3 When the action is missing, set the notice `Marker export is not available.`, run nothing, and leave the project unchanged. Do not treat a missing action, false, or a negative id as success, and do not remember the miss. Verify that case in `tests/marker_export_test.lua` exits 0.
- [x] 2.4 Drawing a frame must not enumerate actions and must not run the export. The lookup runs only on the click. Verify a draw in `tests/marker_export_test.lua` counts zero enumerations and zero runs, and that the file exits 0.

## 3. Check

- [x] 3.1 Run `sh scripts/check.sh` and record the result, including a failure.
