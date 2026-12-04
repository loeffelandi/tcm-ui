# Tasks

## 1. Shares

- [x] 1.1 Add `column_shares(names, weights, total, minimum, gap)` and `drag_shares(names, weights, left, pixels, total, minimum, gap)` to `src/cue_list.lua` and export them. A missing weight is 1. Widths plus the gaps fill `total`. The last width absorbs rounding. A column stays at least `minimum` unless `total` cannot fit that for every name, in which case the names share the usable width. One name gets `total` and no gap. An empty list returns no widths. `drag_shares` moves `pixels` from the right neighbor to `left` and does not change any other name. Verify `tests/cue_list_view_test.lua` for two equal names, a 40 pixel drag, a third name that stays, the 96 pixel clamp, a 100 pixel row shared by two names, one name, and an empty list. `lua tests/cue_list_view_test.lua` exits 0.

## 2. Splitter

- [x] 2.1 Keep the weights on the state from `cue_window.state.new`. In the side-by-side branch of `src/cue_window/table.lua`, size each child from `column_shares` with a 96 pixel minimum and a 6 pixel gap, and draw a splitter in that gap that calls `drag_shares`. Do not divide the row by the executor count on every frame. List and tabs do not draw the splitter. Verify `tests/cue_list_view_test.lua` finds `column_shares` in the side-by-side branch and does not find `width / count` there. `lua tests/cue_list_view_test.lua` exits 0.

## 3. Check

- [x] 3.1 Run `sh scripts/check.sh` and confirm it exits 0.
