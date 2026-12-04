# TCM-UI

TCM-UI is a REAPER extension for Timecode Mate shows. It places the markers as events on the timeline, so a timecode show can be edited the way a multitrack session is edited. In the background it arranges and formats those markers so Timecode Mate can read them.

One open project is one song. An executor is a folder track. The cue list, docked under the arrange view, edits the cues. The arrange view is where the events sit in time.

The timeline and the cue list edit the same cue. A fade set in the list moves the item's fade-in handle, and dragging that handle stores the fade back on the cue. Saving the item notes writes the command, cue number, name, fade, and delay back into the list, and an edit in the list updates those notes. The item length follows the executor mode, so the timeline is a preview of how long the output stays on. Hovering an item shows the command, the fade, and the delay.

An executor is status or bump. Status holds until the next cue of that executor, and the last one holds to the end of the song. The item is that long. Bump is a short flash of half a second. When the fade is longer than that span, the item grows to the fade.

![Mr 24 in REAPER. The arrange view shows the executor folders, and the cue list is docked underneath.](docs/images/mr24.png)

The list shows the time, the gap to the previous or next cue, the cue number and name, the command, the fade, and the delay. In the tab layout the tab is the executor and the row names the track inside it. The list layout shows the executor in its own column.

Live follows the playhead. With Chase on, the open tab follows the executor at the playhead. Jump scrolls the arrange to a cue. The time buttons move the selected cues by one frame, ten frames, or one second.

![The cue list for Main, with the executor tabs and the time, track, cue, command, and fade columns.](docs/images/mr24-cues.png)

## Install

A new REAPER user runs `sh scripts/install.sh`. That downloads SWS 2.14.0.7 and ReaImGui 0.10.0.5 when they are missing, registers the cue list, new cue, track color, executor mode, and the arrange helper, and opens the cue list. Later launches open it again. The windows use the REAPER theme that is already loaded.

The checkout has to stay at that path. The scripts in the REAPER resource folder load it from there. If it moves, REAPER names the missing path and asks for `sh scripts/install.sh` again.

The install sets the SWS global startup action to the cue list and writes the previous action to `Scripts/TCM-UI/install-report.txt`. Restore that command id from the Actions window with SWS/S&M: Set global startup action. Clear the startup action with SWS/S&M: Clear global startup action. `TCM_SKIP_STARTUP=1 sh scripts/install.sh` registers the actions and leaves the startup action unchanged.

The install also offers two shortcuts. It suggests C for New cue and Command-Shift-C for the cue list, or Ctrl-Shift-C when the machine is not macOS. REAPER asks for each key. `TCM_SKIP_KEYS=1 sh scripts/install.sh` leaves shortcuts unchanged. What the actions are for, and how to bind one from the Actions window, is in `docs/manual.md`.

## Develop

Checks run with `sh scripts/check.sh`. Secrets belong only in `.env`. Decisions live in `docs/adr`. Behavior lives in `openspec/`.

Two smoke tests run by hand in REAPER, on a project that already has Main, Drums, and Other. They are not part of `sh scripts/check.sh`. Run `tests/executor_smoke.lua` and `tests/marker_landing_smoke.lua` from the action list. They write `/tmp/tcm-executor-smoke.txt` and `/tmp/tcm-marker-landing-smoke.txt`.

## Acknowledgements

Thanks to the projects this is built on.

* [SWS](https://www.sws-extension.org) — the extension API, including the global startup action ([reaper-oss/sws](https://github.com/reaper-oss/sws))
* [ReaImGui](https://github.com/cfillion/reaimgui) — the window toolkit for the cue list
* [Dear ImGui](https://github.com/ocornut/imgui) — the interface ReaImGui binds

## License

TCM-UI is under the MIT license. See `LICENSE`.

The installer downloads SWS and ReaImGui into the REAPER resource folder. SWS is MIT. ReaImGui is LGPL-3.0 and stays under that license. Those binaries are not part of this repository.

<a href="https://sustain-vt.de"><img src="docs/images/sustain-logo.webp" alt="Sustain – Andreas Schäfer" width="220"></a>
