# Design

## Context

See proposal.md for why unlinked markers land on the folder track. `marker_landing.plan` currently returns a child name `Marker` for every folder, and `host.land_markers` inserts that child and places the items there. A marker id that already belongs to a cue item is skipped. Item length and name rewriting are already out of this path.

## Goals / Non-Goals

**Goals:**

- Plan unlinked markers onto the folder track that is their executor.
- Create only the folder "Main" when the project has no executor folder, and put the items on that track.
- Leave the position follow, the marker id, and the stored marker name as they are.

**Non-Goals:**

- Creating overview sub-tracks. The user does that in REAPER.
- Moving items that are already linked, including items that an earlier landing put on a child named "Marker".
- Deleting that child.
- Editing `scripts/tcm-ui.lua` or the cue list.

## Decisions

### The folder track is the landing track

`plan` stops returning a marker-child name. Each planned item's track is the folder name. The host resolves that name to the folder track index and calls the existing cue-item insert with the marker id and the stored name.

The rejected alternative is a child named "Marker" as the inbox. That is the behavior this change replaces.

### Creating Main does not add a child

When `plan` says the folder must be created, the host inserts one track at the end of the track list, names it "Main", and sets folder depth 1. Nothing follows it, so the folder does not take in existing tracks. No second track is inserted.

The rejected alternative is a folder of depth 0. The user asked for a track like the existing Main folder, which can receive children they add in REAPER.

### Already linked items stay

`plan` still skips marker ids that already have a cue item. The host does not search for a child named "Marker" and does not move those items.

## Risks / Trade-offs

- [An earlier landing left items on a "Marker" child] → They stay there. The user drags them onto Main or onto a sub-track. This change does not rewrite that project.
- [Main is inserted with depth 1 in the middle of the list] → Insert at the end, so no later track becomes a child.
- [Archive order] → `marker-track-landing` is not in the main spec yet. Archive that change before this one, so the removed "Marker" requirements are removed from the spec this change would otherwise leave behind.

## Migration Plan

Update the landing plan and the host insert. Update the landing tests that expect a "Marker" child. Do not run a project rewrite. Rollback is the previous plan, which inserts the child again.

## Open Questions

None.
