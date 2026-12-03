# Tasks

## 1. Remaining fade

- [x] 1.1 Add the remaining-fraction function to the cue list module. It returns 1 at the cue time, the remaining share of a positive fade while the play position is inside that fade, and nothing before the cue, at the end of the fade, when live mode is off, or when the fade is empty, zero, or not a number. Delay is ignored. The module source does not contain `reaper`. Verify with `lua tests/live_fade_bar_test.lua` exiting 0, covering the full bar, the half bar, the ended fade, the cue that has not started, the empty fade, live mode off, and a delay that does not extend the bar.
- [x] 1.2 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0.

## 2. Zeit cell

- [x] 2.1 While the fraction is present and the Zeit cell is not being edited, draw a bar of that fraction in the Zeit cell in `#6CBB89`, with the cue time readable on it in `#0A0A0A`. A click on the bar opens the existing time input. A cue that is not running keeps its current Zeit input, and the countdown text is unchanged. Verify the cue list script draws that bar from the fraction and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive the change after review.
