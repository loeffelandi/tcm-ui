# Proposal

## Why

The show is edited once and then read by either TimecodeMAte for grandMA2 or TimecodeMate 3 for grandMA3. Those plugins do not read the same marker name. Switching today means rewriting every marker by hand.

## What Changes

- The cue list has a Syntax setting with grandMA2 and grandMA3. The choice is stored with the project. A project with no choice is grandMA2.
- grandMA2 names stay the names already written: `{executor}`, `<command>`, cue number, cue name, `[cue command]`, `[fade=X]`, `[delay=Y]`.
- grandMA3 names follow the TimecodeMate 3 manual: cue number, cue name, `{track}`, `[cue command]`, and a trailing `fade/delay`.
- Choosing the other syntax rewrites each cue marker into that syntax. Marker ids, times, and colors stay. Cue fields stay. A marker that is not a cue is left as it is.
- The timecode command is not part of a grandMA3 marker name. It stays on the cue and is written again when the project returns to grandMA2.
- Opening the list does not rewrite markers.

## Capabilities

### New Capabilities

### Modified Capabilities

- `marker-syntax`: A project chooses grandMA2 or grandMA3, and switching rewrites cue marker names without losing the cue fields.

## Impact

- Marker names of cues change when the user switches. The cue list fields do not. TimecodeMate 3 reads the track, cue, command, fade, and delay from the rewritten name. The timecode command is visible to TimecodeMAte v2.1 and stays stored for the return trip.
