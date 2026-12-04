# Tasks

## 1. Warn

- [x] 1.1 Surface the warning in the cue window when the captured rate is not exactly 25 or 30; clear it on 25/30. Verify with fake rates 29.97, 24, 25, 30 that the warning appears and clears and that edits stay allowed. `tests/project_frame_rate_test.lua` covers 29.97, 24, 25, 30, nil, 0, and -1; the status test keeps `edits_allowed` true.
- [x] 1.2 Keep clock rounding and the settings Framerate control unchanged. Verify the existing project-frame-rate tests still pass. The clock tests keep 29.97 at 30 fps and 24 at 24 fps; the existing tests pass.

## 2. Verify the presets

- [x] 2.1 In REAPER, set 25 and 30 through the settings control. Verify the project reports the chosen rate, the time display keeps the unit that was already set (no switch to measures), and edits stay allowed. Record the result here. The operator switched 25/30; the rate follows and the time display keeps its unit.

## 3. Check

- [x] 3.1 Run `sh scripts/check.sh` and report the result. `sh scripts/check.sh` exited 0.
