# Proposal

## Why

When a cue fade is longer than the gap to the next cue, the items overlap and their curves paint over each other. The length rules already decide that overlap. The arrange view has to show it without one item hiding the other.

## What Changes

- When the arrange helper starts, it turns on REAPER's "Offset overlapping media items vertically" if that option is off. It does not turn the option off again.
- Overlapping items are drawn one above the other, including cue items. Items that do not overlap stay on one row. The option applies to every track in REAPER.
- If the action cannot be found, the helper changes nothing.
- The helper does not change track height. A track that is too short still draws the overlap in one row.
- Cue item lengths stay the rules in the unarchived change `arrange-executor-display`: a bar runs to the next cue, it runs past that cue when the fade is longer, and a dragged right edge snaps back. This change does not replace those rules.

## Capabilities

### New Capabilities

### Modified Capabilities

- `executor-timeline`: Overlapping media items are offset vertically while the arrange helper has turned that option on.

## Impact

- `scripts/tcm-arrange.lua` enables the option at start, the same way it hides the ruler marker lane.
- The option is a REAPER toggle for the whole application. Audio items on other tracks are offset the same way.
- Finding the action needs SWS, which the helper already uses.
