# Proposal

## Why

At 29.97 or 23.976 fps the cue clock rounds to 30 or 24 without drop-frame handling, so the displayed timecode drifts from real timecode and the operator gets no warning. The chosen resolution is to warn and keep rounding; drop-frame support stays out.

## What Changes

- Add a visible warning in the cue window whenever the open project's frame rate is not exactly 25 or 30: the display uses the nearest whole rate and does not support drop-frame.
- The warning clears when the rate becomes 25 or 30. Edits stay allowed while the warning shows.
- Clock math keeps the existing rounding; the settings Framerate control keeps showing the project's actual rate.
- Manually verify that the frame-rate switch reports 25/30 and leaves the time-display unit unchanged.

Out of scope: drop-frame timecode support, deck control (ADR 0010 refuses drop-frame), changing the rounding itself.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `project-frame-rate`: add the non-25/30 warning requirement.

## Impact

- Code: the cue window warning surface and the frame-rate read path.
- Tests: fake rates 29.97, 24, 25, 30.
- Manual: verify the frame rate and that the time display keeps its unit.
