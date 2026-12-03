# Proposal

## Why

The cue window draws inside REAPER's main loop, so every millisecond it spends is a millisecond the arrange view, the transport, and the other deferred scripts do not get. The recorded 1050-row profile is list p50 5.031 ms / p95 12.751 ms, side by side p50 19.495 ms / p95 21.459 ms, tabs p50 5.137 ms / p95 9.641 ms, slowest frame 29.577 ms. The main spec asks only for "no visible stall", which cannot fail, so there is no number a regression has to miss.

## What Changes

- The responsiveness requirement gains a budget: a drawn frame costs at most 10 ms p95 and 5 ms p50 with 1000 cues and 40 executors, in every layout, measured over 300 frames.
- Per-frame cost follows the visible rows and the visible executor columns. Doubling the cue count from 1000 to 2000, or quadrupling the executor count from 40 to 160, raises p50 by no more than 20 %. The side-by-side layout therefore draws only the columns that fit its content width and scrolls sideways to the rest.
- An untouched window stops redrawing: at most two redraws per second while playback is stopped and neither pointer, keyboard, nor project state changed. While playback runs, the countdown is refreshed ten to twelve times per second.
- The frame no longer copies, sorts, and indexes all cues: the index is built from the already sorted snapshot. Clash detection runs when the project changed, not on every frame. Visible rows stop allocating closures and tables that no frame reads, and clipper inclusion becomes a lookup instead of a row scan.
- The side-by-side layout draws only the columns that fit its content width and scrolls sideways to the rest.
- A profile task records p50 and p95 per layout in this change, so the numbers above are checkable and repeatable.
- Out of scope: the arrange helper's follow loop, `tcm-arrange.lua`, any change to cue data or to the marker syntax, new widgets, and moving the window to a native implementation.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cue-editor`: the requirement "The cue list stays responsive with large shows" gains a numeric frame budget and a measurement. New requirements state that cost follows the visible rows and columns, and how often an idle or playing window redraws.

## Impact

- Draw path only: `src/cue_window/table.lua`, `src/cue_window/theme.lua`, and the loop in `scripts/tcm-cues.lua`. The cue model, the host, and the marker writes are untouched.
- New and updated tests under `tests/` for the row model cache, the display-string cache, and the redraw gate.
- `scripts/check.sh` keeps passing. The frame measurement is a manual REAPER profile, recorded in the change.
- No project file, no cue, and no marker is affected. A regression shows up as a slower frame, not as different data.
