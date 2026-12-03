# Proposal

## Why

Time and the previous-cue gap are shown as decimal seconds, and the unit sits only in the column heading. The operator needs every time as hours, minutes, seconds, and frames, in the cell and in the duplicate-cue tooltip.

## What Changes

- The Time cell and the delta cell MUST show `0h 0m 0s 0f`, including zero units. A countdown MUST keep the minus in front of that clock.
- The frame count MUST use the project frame rate. An unset rate MUST use 30.
- The Time heading MUST read Time. The delta heading tooltip MUST say time, not seconds.
- A typed clock MUST move the cue. A plain number of seconds MUST still move it.
- The duplicate-cue tooltip MUST use the same clock for each other time.

## Capabilities

### Modified Capabilities

- `cue-editor`: Time and delta display a clock of hours, minutes, seconds, and frames. The duplicate-cue tooltip uses that clock.

## Impact

- `src/cue_list.lua` formats and parses the clock
- `scripts/tcm-cues.lua` passes the project frame rate into the time cell, the delta cell, and the tooltip
- Tests that expected decimal seconds or `-2.2s`
