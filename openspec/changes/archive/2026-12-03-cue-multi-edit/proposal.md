# Proposal

## Why

The cue list draws its headings beside the fields, so Zeit, Cue, Name, Befehl, Fade, and Delay do not sit on their columns. Editing is one row at a time, and Befehl is a free text field, so a selection of cues cannot be renamed or given one command, fade, or delay together.

## What Changes

- Each heading sits in the same column as its field.
- Befehl is a dropdown of the timecode commands, plus an empty choice. An empty choice clears the command.
- The user can select more than one cue. A command, fade, or delay edit applies to every selected cue and rewrites each of those markers, keeping each marker id.
- Rename applies one typed name to the selection, in time order.
- With no interval, a name that does not end in a number is copied onto every selected cue. A name that ends in a number counts up from that number, one per cue.
- An interval does nothing when the typed name has no trailing number. Six cues named Hit with interval 2 stay Hit.
- An interval of N with a trailing number starts at that number and runs N values, then repeats. Interval 2 from 1 is 1, 2, 1, 2. Interval 2 from Bump 3 is Bump 3, Bump 4, Bump 3, Bump 4.

## Capabilities

### New Capabilities

- `cue-editor`: Column alignment, the command dropdown, and multi-edit of name, command, fade, and delay. The unarchived `cue-event-editor` change introduces this capability; this change adds selection and rename.

### Modified Capabilities

## Impact

- The cue list window and the pure rename plan. Marker ids stay. The waveform window stays parked.
- A rename or a shared command, fade, or delay rewrites only the selected markers.
