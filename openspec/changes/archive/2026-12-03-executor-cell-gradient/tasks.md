# Tasks

## 1. The centered band

- [x] 1.1 Add a pure `gradient_band(width)` in `src/cue_list.lua`. For a width of 100 it returns 37.5 and 62.5. The band between those edges is a quarter of the width and is centered, and each side keeps a solid run. Verify with those cases in `tests/cue_list_view_test.lua` and `sh scripts/check.sh`.

## 2. Paint the blend

- [x] 2.1 When the Executor cell has both colors, paint a solid executor run up to the first edge, a blend from the executor color to the track color between the edges, and a solid track run from the second edge. Use `ImGui_DrawList_AddRectFilledMultiColor` for the blend. A missing multi-color call keeps the hard split. A cell with one color stays one solid fill. Verify `tests/cue_list_view_test.lua` checks the script paints that blend from `gradient_band`, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `executor-track-cell` before this change.
- Archiving this change replaces that change's hard half split.
