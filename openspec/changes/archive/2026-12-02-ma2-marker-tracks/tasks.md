# Tasks

## 1. Marker syntax

- [x] 1.1 Add a Lua module with no `reaper` dependency that parses and writes marker names, and verify `lua tests/marker_syntax_test.lua` exits 0
- [x] 1.2 Cover the marker-syntax scenarios in that test: any field order, `smoke [Top Executor smoke]`, cue number `3.5` against marker number 5, `[delay = 1.5]`, empty name, `2 bump 1` on marker 3, `bump 1` on marker 8, `50.5 wushh` on marker 13, canonical `{blinders} <Go> 1`, `[fade=0]` without spaces, `<Off>` with marker number 13, unknown command "Flash" left unchanged, cue number edit keeping marker number 5, marker 1 named `Hero` keeping an empty cue number and writing no `1`, `{Drums}` written from the track, braces omitted when the track has no executor, a quotation mark rejected, and a second fade clause left unparsed
- [x] 1.3 Cover the Mr24 marker list in that same test: all 40 names, the six leading cue numbers, the six empty names, and no executor, fade, delay, or timecode command on any of them

## 2. Marker tracks

- [x] 2.1 Add a Lua module for tracks and marker membership, with no `reaper` dependency, and verify `lua tests/marker_tracks_test.lua` exits 0
- [x] 2.2 Cover the marker-tracks scenarios in that test: "Snare" and "Kick" sharing executor "Drums" while keeping their own names and colors, a track with no executor, replacing "Drums" with "Perc", a duplicate or empty name rejected, a marker listed on one track, a move from "Snare" to "Kick", the 40 Mr24 markers staying unassigned, marker 1 keeping color 8 and the other 39 keeping color 0 while unassigned, color copied onto a marker that has a track, recoloring the track, deletion refused while markers remain, and deletion of an empty track

## 3. REAPER project

- [x] 3.1 Persist the track list and the marker-number link in project extstate, and verify that saving and reopening a project restores both tracks and which marker is on which track
- [x] 3.2 On save, write the canonical marker name and the track color through the REAPER marker API without changing the marker number, and verify marker 5 with cue number 3.5 is still marker 5 and its name contains `3.5`

## 4. Panel

- [x] 4.1 Add a ReaImGui panel that creates and edits tracks, assigns an executor, and moves a marker between tracks, and verify two tracks can show the same executor while keeping different colors
- [x] 4.2 Edit cue fields in the panel and save them through the syntax module, and verify a rejected command or quotation mark leaves the previous marker name in place
- [x] 4.3 Add a marker on the selected track at the play cursor while playing and at the edit cursor while stopped, and verify the new marker uses that track's color

## 5. Manual examples

- [x] 5.1 Walk the TimecodeMAte v2.1 examples through the panel and verify the Region/Marker Manager shows `{blinders} <Go> 1`, `{Wash pos} 0.1 [fade=0]`, and `<Off>` on their tracks
