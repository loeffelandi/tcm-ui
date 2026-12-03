# tcm-ui

TCM-UI is a REAPER extension for Timecode Mate shows: marker tracks, fade times, and the Timecode Mate syntax, starting with grandMA2.

A new REAPER user runs `sh scripts/install.sh`. That copies the Sustain theme, registers the cue list, selects the theme, and opens the window. Later launches open it again when SWS is installed. ReaImGui has to be in UserPlugins first.

Checks run with `sh scripts/check.sh`. Secrets belong only in `.env`. Decisions live in `docs/adr`. Behavior lives in `openspec/`.
