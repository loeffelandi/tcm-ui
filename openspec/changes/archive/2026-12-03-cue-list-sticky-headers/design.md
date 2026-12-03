# Design

## Context

See proposal.md for why. `scripts/tcm-cues.lua` already builds each cue table with `ImGui_TableFlags_ScrollY` and a fixed remaining height in `draw_rows`. The header is drawn as the first row with `TableRowFlags_Headers` and custom `TableHeader` cells so the delta heading can toggle. List, Side by side, and Tabs all call `draw_rows`.

## Goals / Non-Goals

**Goals:**

- Freeze the first table row so column headings stay in view while rows scroll.
- Keep the existing custom header path (delta click) unchanged.

**Non-Goals:**

- Freezing any column horizontally.
- Making the toolbar or the executor heading above the table sticky.
- Replacing the custom header with `TableHeadersRow`.

## Decisions

### Freeze one row with `TableSetupScrollFreeze`

Call `ImGui_TableSetupScrollFreeze(ctx, 0, 1)` after `TableSetupColumn` and before the header `TableNextRow`. Zero columns, one row. ImGui only honors the freeze when the table already has `ScrollY`, which it does.

The rejected alternative is drawing a separate non-scrolling header outside the table. That splits column widths from the body and breaks reorder/resize that already live on the table.

### Guard the API

Call only when `reaper.ImGui_TableSetupScrollFreeze` exists, matching the other optional ImGui bindings in this script.

## Risks / Trade-offs

- [An older ReaImGui build lacks `TableSetupScrollFreeze`] → Skip the call; headers scroll as today.
- [Freezing interacts oddly with a custom header row] → Keep `TableRowFlags_Headers` and the current heading cells; do not switch to `TableHeadersRow`.
