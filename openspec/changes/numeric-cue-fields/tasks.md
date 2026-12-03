# Tasks

## 1. Accept or keep the edit

- [x] 1.1 Add `accept_edit(previous, proposed, kind)` and `canonical_number(text, places)` to `src/cue_editor.lua` and export both. `kind` is `"cue"` (three places), `"duration"` (two), or `"syntax"`. Return `proposed` when it is a legal partial, and also when it is a shorter text made by deleting characters from `previous`. Otherwise return `previous`. `canonical_number` returns nil for empty or unfinished text, and otherwise the point form with no leading zeros, no trailing separator, and no trailing zeros. In `tests/cue_multi_edit_test.lua`, cover a letter, a fourth cue digit, a third fade digit, a trailing separator, a comma, a slash rejected for `"cue"` and accepted for `"syntax"`, backspace from `asdf` to empty, and the canonical forms `2,50` → `2.5`, `2.` → `2`, and `02` → `2`. Verify `lua tests/cue_multi_edit_test.lua` prints ok.

## 2. Stop copying a non-number

- [x] 2.1 In `number_cues`, replace commas with points and `X` with `x` before parsing. Trimmed empty still clears every cue number. When the text does not parse, the step is below 0.01, or a number has more than three fraction digits, return each cue's existing `cue_number`. In `tests/cue_multi_edit_test.lua`, expect the original numbers for `abc`, `1/0`, `1/-1`, and `1/0.009`. Add `1/0,5` and `5.2X2` beside the existing point and `x` cases. Verify `lua tests/cue_multi_edit_test.lua` prints ok.

## 3. Filter the cells

- [x] 3.1 In `scripts/tcm-cues.lua`, pass the kind into `field_cell`. Cue uses `"syntax"` when more than one cue is selected and the edited cue is among them, and `"cue"` otherwise. Fade and Delay use `"duration"`. On an `InputText` change, store `accept_edit` of the previous buffer and the new text. On commit, a lone cue, fade, or delay stores `""` when the trimmed text is empty, stores `canonical_number` when that returns a string, and otherwise restores the buffer to the stored field and writes nothing. A selection Cue commit still calls `number_cues` with the typed text. Extend `tests/cue_list_view_test.lua` so the script must call `accept_edit` for those fields and `canonical_number` on the lone cue, fade, and delay commits. Verify `lua tests/cue_list_view_test.lua` prints ok and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after review. Do not archive it in the same step as the implementation.
