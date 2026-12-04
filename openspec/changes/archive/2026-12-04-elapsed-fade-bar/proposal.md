# Proposal

## Why

The live fade bar starts empty at the cue time and fills with the elapsed fade. The main `cue-editor` spec still says the opposite: full at the cue time, then the remaining fraction. The code and `tests/live_fade_bar_test.lua` intentionally implement the elapsed direction, so the spec must be corrected rather than the code.

## What Changes

- Modify the `cue-editor` requirement "Live mode shows a running fade in Zeit": the bar starts empty and fills with the elapsed fraction.
- Copy all seven existing scenarios, changing only the direction wording and the just-started expectation. The half-way, ended, not-started, executor-color, and theme-color scenarios stay.
- No code or test changes; both already pin the elapsed direction.

Out of scope: the Delta countdown bar, the fade color rules, the redraw budget, and any change to the executor or theme behavior.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cue-editor`: the live fade bar direction in the Zeit cell.

## Impact

- `openspec/specs/cue-editor/spec.md` after archive.
- No production code or tests change.
- The main spec is currently being edited for the track-column work; archive only after that work is committed.
