# Proposal

## Why

Only `tcm-arrange.lua` enables "Offset overlapping media items vertically", and the installer registers that script without starting it. REAPER starts the cue list alone, so after a restart with the option off, overlapping cue items paint over each other until someone runs the arrange helper by hand.

## What Changes

- The cue list turns "Offset overlapping media items vertically" on at start when the option is off. It leaves the option unchanged when it is already on or when the action cannot be found, and it never turns the option off.
- The arrange helper keeps its current behavior.
- Out of scope: starting `tcm-arrange.lua` from the cue list, track heights, and cue item lengths.

## Capabilities

### New Capabilities

### Modified Capabilities

- `executor-timeline`: The cue list enables the overlap offset at start, not only the arrange helper.

## Impact

- `src/cue_items.lua` resolves the named action and toggles it; `scripts/tcm-cues.lua` calls it once before the first frame.
- The option is a REAPER-wide toggle. Enabling it at cue list start affects every project and every track.
- Finding the action needs SWS, as the existing marker-lane toggle already does.
