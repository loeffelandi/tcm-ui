# Tasks

## 1. Warn

- [ ] 1.1 Surface the warning in the cue window when the captured rate is not exactly 25 or 30; clear it on 25/30. Verify with fake rates 29.97, 24, 25, 30 that the warning appears and clears and that edits stay allowed.
- [ ] 1.2 Keep clock rounding and the settings Framerate control unchanged. Verify the existing project-frame-rate tests still pass.

## 2. Verify the presets

- [ ] 2.1 In REAPER, set 25 and 30 through the settings control. Verify ruler and transport show H:M:S:F (the `projtimemode2` presets 2 and 5). Record the result here.

## 3. Check

- [ ] 3.1 Run `sh scripts/check.sh` and report the result.
