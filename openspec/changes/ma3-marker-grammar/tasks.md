# Tasks

## 1. Read the pair only at the end

- [ ] 1.1 In `src/marker_syntax.lua`, strip an optional trailing `number/number` token before the grandMA3 token walk and remove `pair_sides` from the per-word branch. Reuse one helper for the shape check. Extend `tests/marker_syntax_test.lua` with `Hit 1/2`, `5 Hit 1/2 2/0`, `5 Chorus {Lights} 2/0.5`, and a decimal pair. Run the test and `sh scripts/check.sh`.
- [ ] 1.2 Make `write_ma3` append `0/0` when both sides are empty and the cue name's last token is a pair. Extend the same test with a write-read round trip for `Hit 1/2`, for `Hit 1/2 now` with fade 2, and for a cue with fade 0 and delay 0 that keeps both explicit sides. Run the test and `sh scripts/check.sh`.

## 2. Use the selected syntax in landing and sync

- [ ] 2.1 Add `syntax.parse_for(name, id, dialect)` and give `marker_landing.plan` and `executor_timeline.plan` a dialect parameter that defaults to grandMA2. Pass `host.syntax()` from `land_markers` and `sync_executors`. Extend `tests/executor_timeline_test.lua` with a grandMA3 landing that keeps fade and delay and a grandMA3 sync that writes `5 Chorus {Lights} 2/0.5`. Run `sh scripts/check.sh`.
- [ ] 2.2 Verify in REAPER with the Mr24 project: set Syntax to grandMA3, land unlinked markers, and confirm fade and delay survive on the created items; sync one cue and confirm the marker name is grandMA3.

## 3. Check

- [ ] 3.1 Run `sh scripts/check.sh` and record the result. The main `marker-syntax` and `executor-timeline` specs are updated by `openspec archive` after verification.
