# 6. Per-frame cue work follows the visible rows

Date: 2026-12-03

## Status

Accepted

Related to the control bridge budget [10. One resident bridge owns the network; REAPER polls it](0010-one-resident-bridge-owns-the-network-reaper-polls-it.md)

Related to the frame budget [11. The cue window holds a 10 ms frame at 1000 cues](0011-the-cue-window-holds-a-10-ms-frame-at-1000-cues.md)

## Context

The cue list built the neighbour order, the duplicate scan, and the theme colours again for every drawn row. At a few dozen cues that cost nothing. A show grows to hundreds of cues, and the frame time then grows with the visible rows times every cue. The per-row scans could stay, with a faster sort later. That leaves the next feature free to add another scan, and the stall comes back.

## Decision

Per-frame work grows with the visible rows, not with the visible rows times all cues. One capture sorts once. One frame index answers neighbours, duplicates, and folders. Drawing submits the visible rows. A theme read happens when a probe key changes or two seconds pass, not once per row.

The rejected alternative is to keep the per-row scans and optimise them later. The cost of this rule is the index and the cached theme: a frame pays for one sort of every cue even when only a few rows are visible, and a theme switch can wait until the probe key or the two-second fallback.

A violation is a frame that sorts or scans every cue once per drawn row. `tests/cue_list_frame_test.lua` builds the index once for 1000 rows. A REAPER profile of 300 frames is the check that the window stays inside one frame.

## Consequences

Adding a column that needs neighbours or duplicates reads the frame index. A new per-row scan of the whole list fails this rule. The list clipper is created once and reused; creating one per frame is rejected by REAPER. The main spec for the responsive list is updated by `openspec archive` when this change is accepted.
