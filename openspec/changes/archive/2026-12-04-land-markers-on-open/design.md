# Design

## Context

See proposal.md for why. Landing already places unlinked markers and the arrange helper already hides the ruler with the action `Ruler: Show/hide all project markers`. The cue list is the startup action. It binds one project, refuses writes while another tab is active, and never calls landing. The settings menu holds Framerate and Syntax. `Undo_EndBlock` records a step only when the project state changed inside the block.

## Goals / Non-Goals

**Goals:**

- One landing pass for the project the cue list shows, the first time that project is the active one.
- The same pass from Land markers in the settings menu.
- No landing work on a later frame.

**Non-Goals:**

- Starting the arrange helper, or moving its follow loop, overlap offset, or hover.
- Landing a project tab the window does not show.
- An ADR. The behavior lives in the delta specs. The rejected alternatives below are not a new architecture rule.

## Decisions

1. One pass, shared by open and the button. It lands only when the window's project is active and at least one marker is unlinked, inside one undo block named `TCM Show markers`. It then hides the lane only when that project is active and the lane action is currently on. A missing action leaves the lane as it is and shows no error.

   Invariant: the pass writes only the project the window shows, and only while that project is active. A violation puts items on the other tab or toggles the lane while that tab is active. The other-tab test detects it.

   Rejected: running `tcm-arrange.lua` from the cue list. That starts a second defer loop and turns on overlap offset, which this change does not own. Rejected: landing on every frame while an unlinked marker exists. That writes on the frame path, and deleting an item would recreate it on the next frame. The cost of the once-plus-button rule is that a marker added later waits for the button or the next open.

2. The open pass runs on the first frame where the shown project is active, then sets a flag. Frames after that do not call landing. The button ignores the flag and runs the pass again.

   The redraw gate is untouched. Budget: after the flag is set, a steady frame does no landing and no marker scan for this pass. A test that opens the list, runs two frames, and counts one landing detects a violation.

   Rejected: landing at script load before the first frame. The bound project can be inactive at load, and the spec forbids writing then. Waiting for the active frame covers that without writing the other tab.

3. Hide the lane after the undo block, and only when the named action's toggle is on. An empty pass therefore opens no undo block. The fake records a block only when state changes, so an empty pass adds no step.

   Rejected: hiding inside the undo block. A lane toggle would make an empty pass record a step whenever it changed view state.

4. The settings control is a button in the existing settings popup, labeled `Land markers`. It calls the same pass. No new module is required if the pass sits next to the cue-list startup and the toolbar receives it as a callback. The host's existing landing stays the placement rule, including a plain track named Main and skipping a marker id that is already stored on an item.

## Risks / Trade-offs

- [The ruler action records its own undo point in real REAPER] → Call it only when its toggle is on, and outside `TCM Show markers`. The empty-pass test asserts that no block named `TCM Show markers` appears and that the fake's undo list does not grow. If the real action still pushes a point, stop and report it instead of nesting a second block.
- [Opening recreates an item the user deleted while leaving the marker] → That is the spec: an unlinked marker lands again. The button is the same rule. Deleting the marker removes it from the next pass.
- [A project with only a video track gains Main on open] → The video track is not an executor, so the existing landing rule creates Main. Undo removes that step.

## Migration Plan

No project conversion and no installer change. The next time the cue list opens on a project that still has ruler markers, those markers land. Rollback is reverting the change. A pass that already ran is removed with the undo step `TCM Show markers`. Projects whose markers are already linked gain no items.

## Open Questions

None.
