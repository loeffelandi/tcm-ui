# Design

## Context

See proposal.md for why. `time_text` returns `%.3f`. `delta_text` returns `%.3f` for a gap and `-%.1fs` for a countdown. The duplicate tooltip lists `%.3f s`. The project frame rate is already 25 or 30. `timecode.format` writes `HH:MM:SS:FF` without unit letters and clamps negative times to zero.

## Goals / Non-Goals

**Goals:**

- Show every time and every gap as hours, minutes, seconds, and frames, with those letters in the field.
- Use the same clock in the duplicate-cue tooltip.
- Parse that clock back to seconds when the user edits Time or delta.

**Non-Goals:**

- Changing the stored marker time, which stays seconds.
- Drop-frame timecode.
- Replacing the colon readout used outside the cue list.

## Decisions

### Unit letters, always four parts

A time is `02:00:01:12`. Zero hours, minutes, seconds, and frames stay visible in the Time cell. Delta omits a leading `00` hour or minute and keeps seconds and frames, so five frames is `00:05` and two seconds six frames is `02:06`. A negative duration puts the minus first: `-02:06`.

### Project frame rate

The frame count uses the project rate, rounded to the nearest integer, and 30 when the rate is unset or not positive. Whole seconds land on frame 0 at 25 and at 30. Rejected: a fixed 25, because the list already has a Framerate control.

### A number is still seconds

`parse_clock` accepts the clock and a plain number. `3` is three seconds. `0h 0m 3s 0f` is the same. `-2.2s` stays unparsed, so that old countdown text does not move a cue.

## Risks / Trade-offs

- [A fractional second is a different frame at 25 and at 30] → The cell uses the project rate, so the frame matches the project.
- [Committing a countdown clock applies that negative gap] → The shown clock is a duration. The old `-2.2s` text still does not parse.

## Migration Plan

No stored data changes. The next draw uses the clock.
