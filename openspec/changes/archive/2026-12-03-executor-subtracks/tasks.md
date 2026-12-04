# Tasks

## 1. Sync plan

- [x] 1.1 Add a pure module that plans marker creates, updates, and deletes from cue records, the owned marker ids, and the existing markers, copying the folder name into the executor field and ignoring the sub-track name, and verify `lua tests/executor_timeline_test.lua` exits 0
- [x] 1.2 Cover these cases in that test: a Go cue named "hit" with number 1 on "Drums" under "Main" plans `{Main} <Go> 1 hit`; a cue numbered 0.1 with fade 0 on "Other" plans `{Main} 0.1 [fade=0]`; an Off cue with empty fields plans `{Main} <Off>`; moving the cue to the other sub-track keeps the same marker id and the executor "Main"; renaming the folder to "Wash" rewrites that executor; a deleted cue deletes only its owned marker; the 40 Mr24 marker ids are not written or deleted when there are no cues
- [x] 1.3 Add that test to `scripts/check.sh` and verify `sh scripts/check.sh` exits 0

## 2. Arrange view

- [x] 2.1 Add a REAPER host path that creates one folder track, child tracks under it, and an item on a child, and verify a smoke script reports the folder name, the child names, and the item position
- [x] 2.2 Run the sync plan from that host on an explicit sync, store owned marker ids in project extstate, and verify the smoke script sees `{Main} <Go> 1 hit` on a new marker while an unrelated marker is unchanged
- [x] 2.3 Verify the cue-workspace window, `src/session.lua`, and the extstate track list are not removed by this change, and `sh scripts/check.sh` still exits 0

## 3. Decision record

- [x] 3.1 Record, with `adr new`, the rule that an executor is a REAPER folder track and a sub-track is only an overview row, naming the rejected alternative that the sub-track name is the executor, and verify the new file is under `docs/adr/`

## Workflow follow-up

- Archive `executor-subtracks` after review.
- Leave `marker-lanes` archived only when that review is asked for separately.
