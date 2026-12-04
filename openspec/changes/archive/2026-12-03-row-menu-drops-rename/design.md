# Design

## Context

See proposal.md for why. The row menu draws a text field when it targets more than one cue. The Name cell already renames that selection on Enter or when the edit ends. The character filter on cue, fade, and delay does not apply to the Name cell. The menu field was added when the rename modal became one suffix field in the menu.

## Goals / Non-Goals

**Goals:**

- The row menu never renames. Opening it does not write a name.
- The Name cell keeps the rename it already commits.

**Non-Goals:**

- Changing the rename syntax, the Cue cell filter, Help, or the toolbar.

## Decisions

### Drop the menu field

Remove the text field and the separator that exists only while that field is shown. Keep the separator between adding a cue and Delete, and the separator between Delete and the color controls. The Name cell is the only commit.

The invariant is that a right-click does not change a cue name. If it does, a menu can rename without a Name-cell edit.

The rejected alternative is to keep the field and replace the hint `test 1x2` with a label. The cost is two places that rename, and a text field that still sits in the menu.

The character filter was not the reason for the field. The Name cell never uses it.

A violation is a text field or a rename commit in the row menu. `tests/cue_list_view_test.lua` fails if the menu still contains that field, and fails if the Name cell no longer renames the selection.

The open menu draws one fewer text field. The row loop gains no work. The frame budget is unchanged.

No ADR. Which control renames is behavior, and the spec states it.

## Risks / Trade-offs

- [Someone used the menu field as the only way they knew] → The Name cell already accepts the same text. Help still explains `test 1` and `test 1x2`.

## Migration Plan

No stored names change. Rollback is restoring the menu field. Existing cue names stay as they were.
