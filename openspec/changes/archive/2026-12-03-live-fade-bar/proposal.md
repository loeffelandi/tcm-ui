# Proposal

## Why

Live mode already shows how long until each upcoming cue. Once a cue has started, the list gives no sign that its fade is still running. The fade stored on that cue is the duration to show.

## What Changes

- While live mode is on, a cue whose fade is still running shows a bar in its Zeit cell.
- The bar lasts the cue's fade, starting at the cue time. It is full when the fade starts and shrinks until the fade ends.
- The countdown for a cue that has not started stays as it is. The marked cue still shows its cue time.
- A cue with no positive fade shows no bar. Delay does not move or lengthen the bar.
- Live mode off shows no bar. The bar does not move cues or rewrite markers.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Live mode draws the running fade in the Zeit cell. The countdown requirement stays.

## Impact

- The cue list's Zeit cell gains a bar during a running fade, in every layout that shows that cell.
- The fade value already stored on the cue is the duration. No new field.
