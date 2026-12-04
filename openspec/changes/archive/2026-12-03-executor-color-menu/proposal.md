# Proposal

## Why

Clicking an Executor cell opens one menu and then adds a color control for every cue of that executor. A hundred cues on Main produce a hundred identical rows. The cell already shows the executor color and the child track color, and the menu can set only the executor color.

## What Changes

- Clicking an Executor cell opens one menu for that row, with one color control for the executor.
- When the cue sits on a child track, that same menu has a second color control for that track.
- A cue on the executor track has only the executor control.
- Setting the executor color still updates the folder track and the markers of cues that have no color of their own, and does not rewrite marker names.
- Setting the child track color updates that track only. Marker names and marker colors stay unchanged.
- The menu is not repeated once per cue.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: The Executor cell opens one menu that sets the executor color and, on a child track, that track's color.

## Impact

- `scripts/tcm-cues.lua` draws the menu once instead of once per row.
- `src/reaper_host.lua` gains a way to set one child track's color without touching markers.
- The track-panel button and the `tcm-track-color` action stay as they are. That action still sets the folder color when the selected track is a child.
- The unarchived change `executor-track-cell` says a click on this cell sets only the executor color. Archive that change first. This change then replaces that click rule.
