# Design

## Context

See proposal.md for why the two plugins need different marker names. `src/marker_syntax.lua` already parses and writes the grandMA2 form from the TimecodeMAte v2.1 manual. Cue fields also live in the item notes, which is why a field can survive a name that cannot express it.

The TimecodeMate 3 manual reads a marker name as a leading cue number, the remaining words as the cue name, `{track}`, `[cue command]`, and a trailing `fade/delay` such as `2/0.5`. The worked example is `5 Chorus {Lights} 2/0.5`. The manual does not put the timecode token in that name. The token belongs to the track in the grandMA3 plugin.

## Goals / Non-Goals

**Goals:**

- One pure writer and reader for the grandMA3 name, and a switch that rewrites cue markers from the stored fields.
- The choice stored on the project, defaulting to grandMA2.

**Non-Goals:**

- Inventing a token spelling the TimecodeMate 3 manual does not define.
- Rewriting markers that are not cues.
- Changing `use_marker_color_as_track_id`.
- An ADR.

## Decisions

### grandMA3 write order follows the manual example

The writer emits cue number, cue name, `{track}`, `[cue command]`, then `fade/delay`. A missing side of a present pair is `0`, so a fade of 2 with no delay is `2/0` and cannot be read as a second cue number. No fade and no delay omits the pair. The timecode command is not emitted.

The rejected alternative is to keep `<Go>` in the grandMA3 name. The manual's reader would treat that as cue-name text.

### The cue record is the source for a switch

Switching reads the cue item fields, writes the target name, and sets that marker. It does not re-parse the old name as the only source, so a command that was omitted from a grandMA3 name is still there for the return to grandMA2. Marker id, position, and color are copied through. The undo block is `TCM Syntax`.

### The control sits with the other project settings

A combo labeled Syntax offers grandMA2 and grandMA3. The value is project extstate `syntax`, `ma2` or `ma3`. Missing means `ma2`. The list applies the rewrite only when the user changes the combo.

## Risks / Trade-offs

- [TimecodeMate 3 does not read the token from the marker] → The cue list still shows Befehl, and the return to grandMA2 writes it back. The grandMA3 track token remains that plugin's own setting.
- [A trailing pair with a zero side is our reading of an incomplete pair] → The manual only shows both sides. `2/0` keeps a lone fade distinct from a cue number.
- [Notes and the marker name can disagree before the first switch] → The switch trusts the notes, which are what the list edits.

## Migration Plan

Existing projects stay grandMA2 until the user picks grandMA3. No names change on open. Switching back restores the grandMA2 name from the stored fields.
