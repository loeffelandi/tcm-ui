# Design

## Context

See proposal.md for why. The side-by-side branch divides the content width by the executor count on every frame and puts each executor in a child of that width. The cue tables inside those children already let the user drag field columns. Those field widths are a different control. An earlier layout decision rejected a horizontal scroller, because it hid executors. This change keeps every executor on screen and only changes how the row is shared.

## Goals / Non-Goals

**Goals:**

- Pixel widths come from a pure function of the visible names, their weights, the row width, a 6 pixel gap, and a 96 pixel minimum.
- The drag updates two weights and leaves the others.

**Non-Goals:**

- An ADR. The persistence choice is local: the weights die with the window, and the spec scenarios detect a project write.
- A scrollbar, or persisting weights in the project.

## Decisions

### Weights are shares, and the row stays full

`column_shares(names, weights, total, minimum, gap)` lives in `cue_list.lua`. A missing weight is 1. The usable width is `total` minus one gap of 6 pixels between each pair. Each visible name gets `weight / sum * usable`. The last column receives the rounding remainder so the children and the gaps fill the row.

When `usable` is at least `count * 96`, a column below 96 is raised to 96 and the extra pixels come from the columns that are still above 96, in proportion. When `usable` is below that, the minimum yields and the columns share `usable` equally. A single name gets the whole `total` and no gap. An empty name list returns no widths.

`drag_shares(names, weights, left, pixels, total, minimum, gap)` returns a new weight table. It moves `pixels` from the right name to the left name, then clamps through `column_shares` so neither side passes the minimum. Names that are not visible keep their stored weights.

Rejected alternative: a horizontal scrollbar and a fixed minimum that can exceed the row. That hides executors. The cost of staying inside the row is that a very narrow window ignores the 96 pixel floor.

Rejected alternative: store the weights in project extstate. That marks the project dirty, and undo does not cover it. The cost of keeping them on the window is that closing the window returns the columns to equal shares.

Invariant: the returned widths plus the gaps equal the row width, every width is non-negative, and a drag does not change a weight that belongs to neither dragged name. What breaks: a column disappears, or Spot changes width when the user drags Main and Wash. `tests/cue_list_view_test.lua` covers the shares, the clamp, the narrow row, and the untouched weight.

The layout walks the executors it already walks. The function is one pass over those names, not over cues. The frame budget stays the visible rows plus a constant. The 10 ms p95 and 5 ms p50 are not retuned. A drag is ImGui input. It does not scan cues.

The weights live on the window state created by `cue_window.state.new`, as a name-to-number map. The side-by-side branch reads them, draws a 6 pixel splitter between children, and writes the two new weights when the splitter moves. List and tabs do not read the map. Renaming a folder outside the window leaves the old key unused. The new name has no weight and starts at 1.

## Risks / Trade-offs

- [The gap and the minimum consume a narrow row] → Below `count * 96` plus gaps, the columns share what is left and the splitter stops changing widths.
- [Two shows use one window without closing it] → The weights stay on the window, keyed by name. The same name keeps its share. No marker is written.
- [The redraw gate skips a frame without input] → A splitter drag is input, so the gate opens. No extra timer.

## Migration Plan

No stored value. The next open starts from equal shares. Rollback is reverting the change.
