# Design

## Context

See proposal.md for why. `editor.plan_new` in `src/cue_editor.lua` starts every field empty, and `host.create_cue_at_cursor` and `host.insert_cue_at` in `src/reaper_host.lua` write that plan. `editor.number_cues` already adds cue numbers as scaled integers and formats them with `format_scaled`, dropping trailing zeros. `view.duplicate_times` in `src/cue_list.lua` returns no times for an empty cue number, and `scripts/tcm-cues.lua` paints the warning icon only when that list is non-empty.

## Goals / Non-Goals

**Goals:**

- Plan the next number and the `Cue N` name without the host, then have both create paths pass the executor's existing cues in.
- Show one warning icon with two tooltips: the existing clock list for a repeated number, and `Cue number is missing` for an empty number that is not Off or Kill.

**Non-Goals:**

- Renumbering cues that already exist, filling a name on a cue that already has one, or assigning a number when a cue moves.
- The Timecode Mate track settings None and Static number.
- Refusing a duplicate number the user types.

## Decisions

### Plan the slot beside the other cue plans

`editor.auto_cue(time, cues)` returns the cue number text and the cue name for one new cue. `plan_new` calls it with the cues the host passes and writes both fields before `syntax.write_for`. `host.create_cue_at_cursor` and `host.insert_cue_at` pass `capture().cues` for that folder. A missing folder passes no cues and leaves the number and the name empty.

The rejected alternative is to pick the number in `scripts/tcm-cues.lua` or in the host. The numbering rules are pure, and `number_cues` is already tested without REAPER.

### Search a thousandth grid

Cue numbers are integers of thousandths, the same way `format_scaled` avoids binary fractions. A numbered cue is whole or has at most three decimal places. The previous bound is the greatest such value at the latest earlier time. The next bound is the smallest such value at the earliest later time. Every numbered value on the executor is taken.

With no later numbered cue, the result is the smallest free whole number above the earlier ones, or 1. Between two bounds, the search tries steps of 1000, 100, 10, then 1 thousandths and takes the smallest free multiple strictly inside the open interval. No multiple leaves the number and the name empty.

The rejected alternative is tenths first as a display preference on top of floats. `2.01` and `2.001` do not stay exact in binary, and the spec wants those exact spellings.

### Name only the cue being created

When the planned number is non-empty and the planned name is empty, the name is `Cue` plus one space plus the formatted number. `plan_new` still starts from empty fields, so a created cue gets that name. The formatter is the existing one: no decimal point on a whole number, trailing zeros dropped.

The rejected alternative is to fill `Cue N` on every cue that has a number and no name, including cues already in the project. The proposal limits the name to the cue being created.

### Split the warning by what is wrong

`duplicate_times` stays empty for an empty number. A new helper reports a missing number when the cue number is empty and the command is neither Off nor Kill. The Cue cell paints the same icon when either helper applies, and the tooltip follows which one applied. A repeated number keeps `duplicate_tip`.

The rejected alternative is to treat an empty string as a cue number inside `duplicate_times` and change only the sentence. That still lists other times, which the spec forbids for a missing number.

## Risks / Trade-offs

- [Numbers already out of time order leave the new cue empty] → The warning says the number is missing. The user can type one.
- [Two cues at the same instant] → The bound is the greatest number at the previous instant and the smallest at the next. A cue at the exact new time is taken, and it is not a bound.
- [A cue number with more than three decimal places] → It is ignored by the search. The user typed it, and the grid cannot represent it.
- [Existing tests expect `plan_new` to leave the number empty] → Those tests gain the executor's cues, or an empty cue list, and expect `1` and `Cue 1` on an executor.

## Migration Plan

No stored migration. Cues already in a project keep their numbers and names. The next cue created on an executor uses the rule. Rollback is restoring the empty plan in `plan_new` and the single tooltip in the Cue cell.
