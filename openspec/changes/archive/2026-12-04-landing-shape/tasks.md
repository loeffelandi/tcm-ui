# Tasks

## 1. Pin the shape

- [x] 1.1 Add a landing test: the childless "Main" has `I_FOLDERDEPTH` 0, and "Main" with a child is a folder. Verify the test fails when the depth reset is removed. The test asserts the reset result directly; removing the reset leaves depth 1 and fails the assertion.
- [x] 1.2 Add a scan test: a plain track carrying cue items is reported as an executor. Verify the test fails when the scan only accepts folders. The new `Main` block fails with no cue and no folder when the promotion at `project_scan` is removed.

## 2. Check

- [x] 2.1 Run `sh scripts/check.sh` and report the result. `sh scripts/check.sh` exited 0.
