# Tasks

## 1. Turn the offset on at start

- [x] 1.1 In `scripts/tcm-arrange.lua`, at start, look up `Options: Offset overlapping media items vertically` by name. When the toggle is off, run the action. When it is on, or the action is missing, do nothing. Do not change track height and do not edit the cue length loop. Verify a test checks the script names that action, runs it only when the toggle is off, and does not set track height, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after review. Do not archive it in the same step as the implementation.
- The length rules stay in `arrange-executor-display`. Archive that change on its own.
