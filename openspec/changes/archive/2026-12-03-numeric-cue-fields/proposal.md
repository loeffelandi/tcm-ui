# Proposal

## Why

Fade and Delay accept any text, so a fade can be stored as `asdf` and is not a time. The Cue cell also accepts letters. A cue number, a fade, and a delay are numbers, and the numbering rules already treat a cue number as a whole number or a decimal with at most three digits.

## What Changes

- While one cue is edited, the Cue cell accepts only an empty value or a non-negative number with at most three digits after the decimal separator. Letters, a minus, a slash, and `x` do not appear.
- Fade and Delay accept only an empty value or a non-negative number with at most two digits after the decimal separator, including when several cues are selected.
- A comma is a decimal separator. The stored value uses a point, drops a trailing separator, and drops trailing zeros. A whole number has no decimal point.
- A commit that is not empty and not such a number leaves the stored value unchanged. The cell then shows that stored value again. A value that is already stored, including `asdf`, stays visible until a valid commit replaces it or clears it.
- **BREAKING** When several cues are selected, a Cue edit that is not a number no longer copies that text. Letters do not enter the cell, and the selected cue numbers stay as they are. An empty Cue edit still clears them.
- With several cues selected, the Cue cell still accepts the numbering syntax (`1`, `1/0.5`, `5.2x2`, `11.2 x4/0.2`). Each number in that syntax has at most three decimal digits, and a comma counts as a point. A step below 0.01 still changes nothing.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Cue, Fade, and Delay accept only numbers, with three decimal places for a cue number and two for fade and delay. A comma is stored as a point. A non-number no longer copies across a selection. Numbering syntax stays available when several cues are selected.

## Impact

- `scripts/tcm-cues.lua` keeps a Cue, Fade, or Delay keystroke only when the text is still a legal partial, and normalizes a commit before it writes.
- `src/cue_editor.lua` treats a comma as a point in numbering syntax and no longer copies a non-number onto the selection.
- Name, Command, Time, and Delta stay as they are. Dragging a fade in the arrange view is unchanged. Marker syntax still round-trips a fade or delay that is already stored.
