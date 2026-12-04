# Proposal

## Why

Timecode Mate and the other tools that read a REAPER marker file expect REAPER's own marker export. That export already exists as a REAPER action, and the cue list has no control for it, so the user leaves the window and hunts through the action list at the end of a show.

## What Changes

- The cue list toolbar gains an icon-only control immediately before the settings gear. It has no label. Hovering it shows Export markers. The settings gear stays the rightmost control.
- Activating it, while the window's project is the active project, opens REAPER's save dialog for exporting that project's markers and regions. The project, the selection, and the undo history stay unchanged. Cancelling the dialog writes no file.
- While another project tab is active, the control does not open the dialog and does not write a file. The window's existing notice that it edits the bound project stays.
- When REAPER does not provide that export, the user sees an English notice and no dialog opens.

Out of scope: writing a CSV in TCM-UI, filtering the file to cue markers, dropping regions, changing the ruler time unit, picking a path without the save dialog, importing a marker file, and handing the file to the console plugin.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cue-editor`: the toolbar can open REAPER's marker and region export for the project the window shows.

## Impact

- `src/cue_window/toolbar.lua` draws the control and starts the export.
- `src/cue_window/theme.lua` draws the icon.
- `docs/manual.md` names the control.
- Tests cover the icon, the active-project dialog, the other-tab refusal, and a missing export.
