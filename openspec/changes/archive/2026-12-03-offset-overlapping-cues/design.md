# Design

## Context

`scripts/tcm-arrange.lua` already resolves a REAPER action by its exact name through SWS and toggles it once at start. That is how the ruler marker lane is hidden. The action name for this option is `Options: Offset overlapping media items vertically`. Cue lengths stay in the unarchived change `arrange-executor-display`. See proposal.md for why.

## Goals / Non-Goals

**Goals:**

- Turn the option on once, at helper start, when it is off.

**Non-Goals:**

- Fixed item lanes, free item positioning, and ruler marker lanes.
- Changing track height.
- Rewriting the length rules or the fade handle.
- Watching the option on every defer frame.

## Decisions

### Resolve the action by name

The helper uses the same name lookup as the marker lane. The toggle state is read once. State off runs the action. State on does nothing. A missing action does nothing.

Rejected: a hard-coded command id. The name is what the menu shows, and the helper already depends on that lookup.

### Once at start

The call sits next to hiding the marker lane, before the defer loop. A user who turns the option off while the helper is running keeps it off until the next start. The next start turns it on again.

Rejected: repeating the check in the defer loop. That would fight a deliberate mid-session change, and the requirement is the start.

### Lengths stay where they are

The arrange loop already writes cue lengths: to the next cue, past it when the fade is longer, and back when the right edge is dragged. This change does not edit that loop. The offset is what makes that overlap readable.

Rejected: a second length watcher. Two writers for the same edge is the failure this display is meant to avoid.

## Risks / Trade-offs

- [The option offsets every track, including audio] → Accepted. The helper does not keep a private copy of the previous state.
- [A short track still draws the overlap in one row] → The helper does not grow tracks.
- [SWS is missing, so the name lookup fails] → The option stays as it was. The marker lane hide already has this limit.

## Migration Plan

No project data changes. Stopping the helper leaves the option on. The user can turn it off in the Options menu until the next start of the helper.
