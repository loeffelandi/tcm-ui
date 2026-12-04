# tcm-ui

TCM-UI is a REAPER extension for Timecode Mate shows: marker tracks, fade times, and the Timecode Mate syntax, starting with grandMA2.

A new REAPER user runs `sh scripts/install.sh`. That downloads SWS 2.14.0.7 and ReaImGui 0.10.0.5 when they are missing, registers the cue list, new cue, track color, executor mode, and the arrange helper, and opens the cue list. Later launches open it again. The windows use the REAPER theme that is already loaded.

The checkout has to stay at that path. The scripts in the REAPER resource folder load it from there. If it moves, REAPER names the missing path and asks for `sh scripts/install.sh` again.

The install sets the SWS global startup action to the cue list and writes the previous action to `Scripts/TCM-UI/install-report.txt`. Restore that command id from the Actions window with SWS/S&M: Set global startup action. Clear the startup action with SWS/S&M: Clear global startup action. `TCM_SKIP_STARTUP=1 sh scripts/install.sh` registers the actions and leaves the startup action unchanged.

Checks run with `sh scripts/check.sh`. Secrets belong only in `.env`. Decisions live in `docs/adr`. Behavior lives in `openspec/`.

Two smoke tests run by hand in REAPER, on a project that already has Main, Drums, and Other. They are not part of `sh scripts/check.sh`. Run `tests/executor_smoke.lua` and `tests/marker_landing_smoke.lua` from the action list. They write `/tmp/tcm-executor-smoke.txt` and `/tmp/tcm-marker-landing-smoke.txt`.
