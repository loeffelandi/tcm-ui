# Tasks

## 1. Rename plan

- [x] 1.1 Add a pure rename that, with no interval, copies a name without a trailing number and counts up from a trailing whole number, and verify `lua tests/cue_multi_edit_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: six cues renamed "Bump" are all "Bump"; six cues renamed "Bump 1" are "Bump 1" through "Bump 6"; a cue at 2 seconds comes before a cue at 10 seconds; six cues renamed "Hit" with interval 2 are all "Hit"; six cues renamed "Bump 1" with interval 2 are "Bump 1", "Bump 2", repeating; six cues renamed "Bump 3" with interval 2 are "Bump 3", "Bump 4", repeating
- [x] 1.3 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. Cue list

- [x] 2.1 Draw the cue list as a table whose headings Zeit, Executor, Cue, Name, Befehl, Fade, and Delay are the columns of those fields, and make Befehl a dropdown of empty, Go, Goto, Top, On, Off, and Kill
- [x] 2.2 Apply a command, fade, or delay to every selected cue, and apply the rename plan to the selected cues in time order, keeping each marker id, and verify a smoke script reports both selected markers containing `[fade=2]`, a Go choice writing `{Main} <Go>`, and the Bump 3 interval cycle "Bump 3", "Bump 4", repeating
- [x] 2.3 Verify `scripts/tcm-ui.lua` is unchanged and `sh scripts/check.sh` exits 0

## Workflow follow-up

- Archive `cue-multi-edit` after review.
- Leave `cue-event-editor` and the earlier changes archived only when that review is asked for separately.
