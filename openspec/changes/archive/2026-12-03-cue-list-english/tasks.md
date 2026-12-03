# Tasks

## 1. Delta direction

- [x] 1.1 Add a next gap and a next time edit in `src/cue_list.lua`, defaulting an omitted mode to prev, and verify the delta test covers a following cue at 10 seconds with delta 3 landing at 7 seconds, an empty latest cue in next mode, and `sh scripts/check.sh` exits 0.
- [x] 1.2 Draw the shared delta heading as `Δ prev` or `Δ next`, with the tooltips `Seconds after the previous cue` and `Seconds before the next cue`, switch the mode when the heading is activated without moving a cue, and verify the cue list script contains both sentences and `sh scripts/check.sh` exits 0.

## 2. English cue list

- [x] 2.1 Replace the cue list's visible German labels, headings, tooltips, and undo names with Time (s), Command, Search, Selected executor, List, Side by side, Tabs, Select all, Clear selection, Rename, Interval, Match executor, TCM Color, TCM Time, and TCM Rename, and verify the script contains those strings and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-list-units-icons` before this change, then archive `cue-settings-menu` and this change. The settings menu and this change share the English toolbar names.
