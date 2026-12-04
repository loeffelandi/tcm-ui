# Design

## Context

See proposal.md for why. `paint_executor_fill` draws the split as two rectangles that meet at the midpoint. ReaImGui can fill one rectangle with a different color on each side. A single color, and no color, already have their own branches.

## Goals / Non-Goals

**Goals:**

- The blend is a centered band. The left edge and the right edge stay solid.

**Non-Goals:**

- A gradient across the whole cell.
- Changing the menu, the label, or a cell that has only one color.

## Decisions

### The band is a quarter of the cell

The blend width is a quarter of the cell width, centered. On a cell 100 units wide the solids run to 37.5 and from 62.5, and the blend is the 25 units between them. The rejected alternative is a gradient from edge to edge. That mixes the two colors across the whole label. A fixed pixel band was rejected too: a narrow column would lose both solid runs.

### One multi-color rectangle between two solids

The left solid and the right solid stay `AddRectFilled`. The band uses `ImGui_DrawList_AddRectFilledMultiColor`, with the executor color on both left corners and the track color on both right corners. The rejected alternative is many thin rectangles. The multi-color fill is one call and stays smooth. If that call is missing, the cell keeps the hard split.

### The band edges are a pure function

`gradient_band(width)` returns where the left solid ends and where the right solid starts. The paint uses those edges. The test locks the quarter-width band without drawing.

## Risks / Trade-offs

- [The label sits on the blend] → The solids stay wide enough that each color is still readable beside the text.
- [`executor-track-cell` still requires a hard half split] → Archive that change first. This change replaces the hard edge.
