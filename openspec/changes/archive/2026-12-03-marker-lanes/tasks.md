# Tasks

## 1. Program item

- [x] 1.1 Add a pure Lua function that selects the program item from a list of item records, and verify `lua tests/program_item_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: a video item is chosen over an item on a track named `TC Mr24h`; a track name that begins with `TC` or contains `LTC` as a word is timecode; choosing the timecode item leaves the previous choice in place; clearing a manual choice returns to the video item; a project with no video and no manual choice yields no program item

## 2. Lanes

- [x] 2.1 Return one lane per visible track, in track-list order, plus a neutral lane last when a visible marker has no track, with the same peak columns on every lane, and verify `lua tests/session_test.lua` exits 0
- [x] 2.2 Cover the lane scenarios in that test: Snare at 2 seconds and Kick at 4 seconds sit in their own lanes with the Snare flag left of the Kick flag; hiding Kick removes the Kick lane and its flags while Kick stays listed; the 40 Mr24 markers with no tracks form one neutral lane of 40 flags

## 3. REAPER items

- [x] 3.1 Report project items and peaks for one item from the REAPER host, using each item's position and length, and verify the session draws the stub video item's peaks on every lane while a stub timecode item contributes none
- [x] 3.2 Draw one band per lane in `scripts/tcm-ui.lua`, the cue name on the flag and one playhead across the stack, with no marker table under the timeline, and verify `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `cue-workspace` before this change so the modified requirements meet a main spec.
- Archive `marker-lanes` after review.
