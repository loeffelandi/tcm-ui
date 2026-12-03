# Design

## Context

See proposal.md for why. `scripts/tcm-cues.lua` draws headings with `SameLine` and then draws fields at fixed widths, so the headings do not share columns with the fields. Befehl is an `InputText`. `marker_syntax.write` already accepts Go, Goto, Top, On, Off, and Kill.

## Goals / Non-Goals

**Goals:**

- One column per field, including the heading.
- One rename plan for a selection, plus one shared command, fade, or delay.

**Non-Goals:**

- Changing the executor from the list. The folder name stays the executor.
- Numbering cues that were not selected.
- A keyboard shortcut for the rename. The existing new-cue action stays as it is.

## Decisions

### The list is a table

The cue list uses one ImGui table. Each heading is a column, and the field for that heading is the cell under it. Executor remains text. Befehl is a combo whose first entry is empty and whose other entries are the six timecode commands.

Alternative: keep `SameLine` and pad the headings to the field widths. Rejected. The padding drifts as soon as a value is wider than the heading.

### Selection is explicit

A checkbox on the row selects it. Shift-click extends the selection through the rows in between, in the order shown, which is time order. The rename, command, fade, and delay controls above the table apply to the checked rows. Editing one cell still edits that row when it is the only target; when several rows are checked, command, fade, and delay apply to all of them.

### Rename is a pure function

`names(text, count, interval)` returns the cue names. No trailing whole number copies `text`, whether or not an interval is set. No interval and a trailing whole number counts up from that number without repeating. An interval of N and a trailing number S repeats S, S+1, ... S+N-1. The host sorts the selected cues by time before it applies the names, and rewrites each marker id with the new cue name only.

Alternative: an interval always suffixes 1..N even when the typed name has no number. Rejected. Interval 2 on "Hit" leaves every cue named Hit.

## Risks / Trade-offs

- [A rename rewrites stored Mr24 names] → Only the selected cues change, and each marker id stays.
- [An interval of 1 with "Bump 3" names every cue "Bump 3"] → The cycle has one value, the typed number.

## Migration Plan

Opening the cue list shows the table. Existing marker ids stay until the user renames or edits a selection. The waveform window is not edited.

## Open Questions

None. An empty interval means no interval. A set interval starts at the typed number.
