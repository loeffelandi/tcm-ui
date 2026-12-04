# TCM-UI

TCM-UI is a REAPER extension for a Timecode Mate show. One open project is one song. An executor is a folder track. A cue is an item on an executor track, and the marker on that item is what Timecode Mate reads.

The cue list is the place where the show is edited. The arrange view is where the cues sit in time. Five actions are installed. Two of them have a suggested shortcut.

## Cue list

`Script: tcm-cues.lua` opens the cue list, docked under the arrange view. The list shows the time, the gap to the previous or next cue, the cue number and name, the command, the fade, and the delay. In the tab layout the tab is the executor. In the list layout the executor has its own column.

Live follows the playhead. With Chase on, the open tab follows the executor at the playhead. Jump scrolls the arrange view to a cue. The time buttons move the selected cues by one frame, ten frames, or one second.

Suggested shortcut: Command-Shift-C. On a machine that is not macOS the same suggestion is Ctrl-Shift-C. The install sets this action as the startup action, unless `TCM_SKIP_STARTUP=1` is set, so the list opens again on the next launch.

Opening the list lands unlinked markers and hides the ruler marker lane. Settings contains Land markers to run that again. The toolbar icon Export markers opens REAPER's marker and region export.

The row menu moves the clicked cue or the selection onto another track of an executor, or onto a new child track named and colored there. Moving to another executor rewrites the marker's executor. Move exec opens one dialog with the executors beside that executor's tracks. Move confirms the track. New track asks for the name and the color in that dialog.

An idle cue list passes a main shortcut through. While the list is focused, no text cell is being edited, and no menu is open, a main shortcut runs in REAPER. C still creates a cue. Two keys stay with the list: Escape clears a cue selection when one exists, and Command-A selects the cues that window is showing.

## New cue

`Script: tcm-new-cue.lua` creates one cue on the selected track at the edit cursor. It does not open a window. Select the track, place the edit cursor, and run the action.

Suggested shortcut: C.

## Track color

`Script: tcm-track-color.lua` sets the color of the selected track. A folder track sets the executor color. A child track sets that child's color. There is no suggested shortcut.

## Executor mode

`Script: tcm-executor-mode.lua` toggles the selected executor between status and bump. A status cue runs until the next cue. A bump cue is a short flash. A child track toggles its folder. The folder name stays. There is no suggested shortcut.

## Arrange helper

`Script: tcm-arrange.lua` is the follow loop. It follows item positions, cue lengths, and fade-in handles, and draws overlapping items one above the other. Run it once and leave it running. There is no suggested shortcut.

## Shortcuts

A shortcut belongs to the REAPER resource and is not stored in the project. The same keys apply to every project opened in that REAPER.

On an interactive install, REAPER asks for a key for New cue and a key for the cue list. The suggestions are C and Command-Shift-C. Press the suggestion, or a different key. An action that already has a shortcut is left unchanged. `TCM_SKIP_KEYS=1` skips the question.

To bind a key later, open the Actions window, find the script name, and add a shortcut in the Main section. Search for `Script: tcm-new-cue.lua` or one of the other names above.
