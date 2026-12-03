# Tasks

## 1. Rate mapping

- [x] 1.1 Add a pure module that returns base 25, preset 2, and drop 0 for 25, and base 30, preset 5, and drop 0 for 30, and returns nothing for any other number. A missing or non-positive rate resolves to 30 for display. The module source does not contain `reaper`. Verify with `lua tests/project_frame_rate_test.lua` exiting 0.
- [x] 1.2 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0.

## 2. Project write

- [x] 2.1 Add a host setter that writes `projfrbase`, `projtimemode2`, and `projfrdrop` from the module, then updates the timeline. It returns false for a number the module rejects and when SWS is missing. The cue list calls it inside an undo block named `TCM Framerate`. Verify the setter is the only new writer and that `GetSetProjectInfo` is not used to set the rate.

## 3. Cue list control

- [x] 3.1 Add a Framerate combo on the cue list toolbar. Its closed label is the project rate, including a rate that is neither 25 nor 30. The menu offers 25 and 30. Choosing one calls the setter once. A missing or non-positive rate sets 30 once when the list reads it, and a later frame does not set it again. Verify the script contains the label Framerate and the undo name `TCM Framerate`.

## 4. Round trip

- [x] 4.1 On the open project, record the frame rate, one cue time, and one marker name, set 25, confirm the rate is 25 and not drop frame and that the cue time and marker name are unchanged, set 30, then restore the recorded rate. Confirm `projfrbase` and `projtimemode2` in `reaper.ini` match the values from before the round trip. Do not save the project.

## Workflow follow-up

- Archive the change after review.
