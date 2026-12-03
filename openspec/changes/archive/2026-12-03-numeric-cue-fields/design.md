# Design

## Context

See proposal.md for why. `cell` in `scripts/tcm-cues.lua` writes every `InputText` change into the buffer and commits on Enter or when the cell loses focus. Fade and Delay pass that text to `apply_patch`. A multi-cue Cue edit passes it to `host.number_cues`, which calls `editor.number_cues`. That function copies the typed text when `parse_renumber` fails, including `"abc"`. `decimal_parts` accepts only a point. `tests/cue_multi_edit_test.lua` expects the copied text.

`marker_syntax.write` already refuses a cue number that is not digits or digits with a point. It stores any fade or delay that does not contain a syntax bracket. The arrange fade drag writes through `fade_text` and is outside this change.

## Goals / Non-Goals

**Goals:**

- Decide the kept text in pure functions in `src/cue_editor.lua`, so the tests do not need ImGui.
- Keep a keystroke only when the result is a legal partial, and still allow a deletion so a stored `asdf` can be cleared.
- Canonicalize a finished number at commit. Leave `number_cues` as the place that refuses a non-number for a selection.

**Non-Goals:**

- Changing marker syntax, the Name cell, Command, Time, Delta, or the arrange fade drag.
- Rewriting a stored `asdf` until the user commits a number or clears the cell.

## Decisions

### The grammar lives next to `parse_renumber`

Add `accept_edit(previous, proposed, kind)` and `canonical_number(text, places)`.

`kind` is `"cue"` (three places), `"duration"` (two places), or `"syntax"`. A partial is empty, digits, digits plus one trailing point or comma, or digits, one separator, and at most that many fraction digits. `"syntax"` also allows the prefixes of the existing numbering forms: optional spaces around `x` or `X` and a slash, a whole block, and a step that is itself a partial number of at most three places.

`accept_edit` returns `proposed` when it matches. It also returns `proposed` when `proposed` is shorter than `previous` and can be made by deleting characters from it, so backspace works on `asdf`. Otherwise it returns `previous`.

`canonical_number` returns nil for empty or unfinished text, including a lone separator. For a number it replaces a comma with a point, drops leading zeros except a single zero, drops a trailing separator and trailing fraction zeros, and omits the point on a whole number. `02` becomes `2`, `2,50` becomes `2.5`, `2.` becomes `2`.

Alternative considered: `InputTextFlags_CharsDecimal`. It cannot cap the fraction, cannot treat a comma as a separator, and cannot allow `/` and `x` only for a selection.

### The script asks, then commits the canonical text

`field_cell` takes the kind. Cue uses `"syntax"` when more than one cue is selected and the edited cue is among them, and `"cue"` otherwise. Fade and Delay use `"duration"`. On an `InputText` change, the buffer becomes `accept_edit` of the previous buffer and the new text. The value drawn on the next frame is that result.

On commit, a duration or a lone cue stores `""` when the trimmed text is empty, `canonical_number` when that returns a string, and otherwise restores the buffer to the stored field and writes nothing. A selection Cue commit still calls `number_cues` with the typed text.

### `number_cues` stops copying a non-number

Before parsing, replace commas with points and `X` with `x`. Trimmed empty still clears every selected cue number. A text that does not parse, a step below 0.01, or a number with more than three fraction digits returns each cue's existing `cue_number` instead of the typed text.

Alternative considered: filtering only in the script. A direct `number_cues("Hit")` would still plan a copy, and the existing test would keep documenting the old behavior.

## Risks / Trade-offs

- [ImGui has already shown the rejected character for one frame] → The buffer is restored before the next frame. The drawn value is the accepted text.
- [A stored `asdf` cannot gain a digit until it is deleted or replaced] → Deletion stays allowed, and a selected replacement that matches the grammar is kept.
- [The copy test in `tests/cue_multi_edit_test.lua` fails] → Rejected syntax expects the original cue numbers. Empty still expects empty numbers.

## Migration Plan

No stored data is rewritten. Rollback is reverting the commit. A fade that is already `asdf` stays until the next valid edit.
