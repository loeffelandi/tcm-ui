# 11. The cue window holds a 10 ms frame at 1000 cues

Date: 2026-12-03

## Status

Accepted

Related to the frame budget [6. Per-frame cue work follows the visible rows](0006-per-frame-cue-work-follows-the-visible-rows.md)

## Context

The cue window draws inside REAPER's main loop. Its frame time is therefore taken from the arrange view, the transport, and every other script's defer, not from a separate canvas. The recorded 1050-row profile after the frame-budget change is list p50 5.031 ms / p95 12.751 ms, side by side p50 19.495 ms / p95 21.459 ms, tabs p50 5.137 ms / p95 9.641 ms, slowest frame 29.577 ms. The main spec only asks for "no visible stall", which no profile can fail, so a regression has no number to miss.

## Decision

A drawn frame of the cue window costs at most 10 ms p95 and 5 ms p50 with 1000 cues and 40 executors, in every layout, measured over 300 frames with `reaper.time_precise`. Per-frame cost follows the visible rows, not the number of cues: doubling the cue count from 1000 to 2000 raises p50 by no more than 20 %.

Rejected: cap the redraw rate at 30 Hz and keep 20 ms frames. It halves the frames per second but leaves each frame holding the main thread for 20 ms, so the arrange view still stutters and the operator loses smoothness everywhere, not just in the list. Rejected: a native rewrite. See ADR 0010 for that cost.

Cost. The draw path gains a shared row model per frame and a cache for display strings, both with an invalidation key. That is more state in a module that is currently stateless, and a stale key shows up as an outdated cell.

Detection. The 300-frame profile is the check. A p95 above 10 ms in any layout is a violation, and so is a cue-count regression beyond 20 %. The profile command and its recorded numbers live in the change and are repeated whenever the draw path changes.

Scope. The deferred draw of the cue window. The arrange helper's follow loop and `tcm-arrange.lua` are outside it. A layout that cannot reach the budget must not ship with a hidden rate drop; the change stops and the operator decides between a visible rate cut and further work.

## Consequences

REAPER keeps at least 6.7 ms of a 60 Hz frame for itself while the window is open. The idle rule from the same change means an untouched window costs almost nothing, so a show machine stays quiet between cues. The cost is a cache that must be invalidated on project change, search, sort, and theme change; a missed key shows an old value until the next change, which is why the invalidation is a task with its own tests rather than an implementation detail.
