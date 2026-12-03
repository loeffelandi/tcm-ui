# Tasks

## 1. grandMA3 names

- [x] 1.1 Add a grandMA3 reader and writer beside the existing grandMA2 syntax. The writer emits cue number, cue name, `{track}`, `[cue command]`, and `fade/delay`, omits empty parts, writes a missing side of a present pair as 0, and does not emit the timecode command. Verify with `lua tests/syntax_switch_test.lua` exiting 0, including `5 Chorus {Lights} 2/0.5`, `[Top]` without a slash pair, and a fade of 2 ending in `2/0`.
- [x] 1.2 Cover the switch in that test: `{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]` becomes `5 Chorus {Lights} 2/0.5` and keeps Go on the cue, the return writes `{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]`, and a non-cue named Hero is not in the rewrite set. The module source does not contain `reaper`. Add the test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0.

## 2. Project setting

- [x] 2.1 Store the choice on the project as `ma2` or `ma3`, treat a missing value as grandMA2, and add a Syntax combo on the cue list with grandMA2 and grandMA3. Changing it rewrites cue markers inside an undo block named `TCM Syntax`, keeps each marker id, time, and color, and does not rename a marker that is not a cue. Opening the list does not rewrite. Verify the script contains Syntax, grandMA2, grandMA3, and `TCM Syntax`.

## Workflow follow-up

- Archive the change after review.
