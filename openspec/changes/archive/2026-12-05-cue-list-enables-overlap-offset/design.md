# Design

## Context

The installer sets the SWS global startup action to `tcm-cues.lua`, not to `tcm-arrange.lua`. The cue list already performs the arrange helper's one-shot startup work: it lands unlinked markers and hides the ruler marker lane. The overlap offset stayed in the helper and therefore only runs when someone starts the helper by hand.

## Decision

Add `host.enable_overlap_offset()` to `src/cue_items.lua`, next to the marker-lane toggle, and call it once from `scripts/tcm-cues.lua` before the first frame. It resolves `Options: Offset overlapping media items vertically` through `CF_EnumerateActions`, reads `GetToggleCommandState`, and runs the action only when the state is `0`. It runs at every cue list start, independent of the loaded project, because the option is a REAPER-wide setting and the cue list is the TCM entry point.

`tcm-arrange.lua` keeps its own copy of the same logic so the helper stays self-sufficient.

## Alternatives

- Start `tcm-arrange.lua` from the cue list. Rejected: it adds a second defer loop and duplicates the follow work the cue list already does.
- Leave the offset to a manual helper start. Rejected: that is the reported failure; the option stays off after a restart.
- Write the REAPER config variable directly. Rejected: it is not exposed through the supported API, and the named action is the mechanism the repo already uses for the marker lane.

## Consequences

The cue list changes a REAPER-wide option on every start, including projects that are not TCM shows. When the action or SWS is missing, nothing changes; there is no visible error.
