# Tasks

## 1. Time display

- [x] 1.1 Add a Lua module with no `reaper` dependency that formats seconds as hours:minutes:seconds:frames, and verify `lua tests/timecode_test.lua` exits 0
- [x] 1.2 Cover 1 second at 30 fps, 1 second at 25 fps, the 30 fps fallback when the frame rate is unset, and a position of exactly 1 hour as `01:00:00:00`

## 2. Workspace window

- [x] 2.1 Open a dockable ReaImGui window from REAPER with a dark background, light text, and the track list, timeline, marker table, and timecode readout, and verify an empty fixture shows all four with no rows and no flags while the arrange view stays open
- [x] 2.2 Feed the window a fixture with red "Snare" assigned to "Drums" and "Kick" with no executor, and verify the row titles, swatches, chips, and the secondary text "Drums" only on Snare

## 3. Timeline and table

- [x] 3.1 Draw one shared time axis, flags for a Snare marker at 2 seconds and a Kick marker at 4 seconds in their track colors, and no second waveform, and verify both flags sit on that axis
- [x] 3.2 Follow REAPER playback with the playhead and the readout, keep the playhead visible while playing, and follow the edit cursor while stopped, including a cursor at 1 hour
- [x] 3.3 Fill the marker table with columns TIME, TRACK, LABEL, and FADE, and verify the Snare marker at 2 seconds with label "hit" and fade 1.5 appears in that form
- [x] 3.4 Hide Kick from its chip, and verify its flag and table row disappear while the Kick row stays in the list as hidden
- [x] 3.5 Activating the flag at 2 seconds selects its table row and moves the edit cursor there, and activating that row does the same
- [x] 3.6 Draw the 40 Mr24 markers with no tracks as 40 neutral flags and 40 table rows with an empty track cell

## 4. Guide audio

- [x] 4.1 Set the guide from the media item selected in the arrange view, cache its peaks, and draw them behind the flags, and verify clearing the guide removes the peaks and leaves the ruler and flags
