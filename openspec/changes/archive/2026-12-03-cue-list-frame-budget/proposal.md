# Proposal

## Why

The cue list prepares data per row and per frame. The delta and countdown columns copy and sort every cue for every visible row, `list_cue_rows` sorts the cached snapshot every frame, every row is copied in full, duplicate detection walks all cues per row, and the theme is rebuilt from the API each frame. At 40 cues this is invisible; at 200 to 1000 cues it drops frames. A show file is expected to grow.

## What Changes

- Build one ordered cue list and one neighbour index per capture or frame. Delta, gap, countdown, and duplicate lookup read that index instead of sorting or scanning.
- Sort once when the snapshot is built and return the snapshot read-only. Drawing never sorts.
- Draw only the visible rows with `ImGui_ListClipper` when it is available.
- Pass the original rows through when search and filters are off instead of copying every row.
- Compute the folder list, rows per folder, and the duplicate map once per frame.
- Hoist the frame rate, theme colors, packed colours, track pointers, marker lookup, and program end out of the row loop.
- Land markers in two phases: create the items, then plan lengths once.
- Keep write loops inside one batch and one undo block.
- Cache per-row token strings and only open the row popup the user opened.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: the cue list stays responsive with large shows; scrolling, live follow, and row edits do not slow down as the number of cues outside the viewport grows.

## Impact

- `src/cue_list.lua`: a frame index, neighbour lookup, duplicate map, folder grouping, and a copy-free filter path.
- `src/reaper_host.lua`: a sorted snapshot, `marker_by_id`, cached program end, track handles, two-phase landing, batched colour writes.
- `scripts/tcm-cues.lua`: `draw_rows`, the row loop, theme and colour caches, popup and token handling.
- Tests for the index and duplicate map; a manual profile with 1000 cues in REAPER.
