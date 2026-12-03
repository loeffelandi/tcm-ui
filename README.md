# tcm-ui

TCM-UI is a REAPER extension for Timecode Mate shows: marker tracks, fade times, and the Timecode Mate syntax, starting with grandMA2.

A new REAPER user runs `sh scripts/install.sh`. That downloads SWS 2.14.0.7 and ReaImGui 0.10.0.5 when they are missing, registers the cue list, and opens it. Later launches open it again. The windows use the REAPER theme that is already loaded.

Checks run with `sh scripts/check.sh`. Secrets belong only in `.env`. Decisions live in `docs/adr`. Behavior lives in `openspec/`.
