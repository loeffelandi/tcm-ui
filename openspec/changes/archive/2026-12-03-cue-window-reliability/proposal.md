# Proposal

## Why

A collapsed cue window leaves the ImGui frame open and stops the deferred loop, and a single transient error ends the list for the rest of the session. At the same time undo history fills with steps that changed nothing, the fade-handle drag writes without a step, and the window edits project 0 even after another project tab became active. A show operator cannot recover from any of this without restarting REAPER.

## What Changes

- Every begun ImGui frame is ended. Collapsing or clipping the window no longer breaks the deferred loop. A frame error closes the frame, shows one readable message, and re-arms the loop; three consecutive errors stop it with a message instead of looping silently.
- Undo records one step per real change. Leaving a cell unchanged adds no step. A fade-handle drag becomes one labelled step. A failed edit always closes its block.
- A typed edit is never discarded. Leaving a field, opening another field, changing layout, tab, search, filter, or live mode, and closing the window write a changed value first. An unparseable time keeps the field open with the typed text and an English reason.
- Actions that change nothing add no undo step. The four entry scripts use one undo helper instead of open-coded begin/end pairs.
- Undo names are English, as the existing cue-list requirement already demands.
- The window is bound to project 0, the project the host edits. When another project tab becomes active, the window stops editing and says which project it belongs to.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: the window survives a collapsed frame and a frame error, undo only records real changes, a typed edit is never discarded, and editing is bound to the project the window shows.

## Impact

- `scripts/tcm-cues.lua`: `loop`, `guarded`, `commit`, `cell`, `settle_edits`, `draw_rows`, and the fade-drag path.
- `src/edit_session.lua` (new): the edit-session table and the flush decision.
- `src/reaper_host.lua`: the fade write path and active-project detection.
- `scripts/tcm-new-cue.lua`, `scripts/tcm-track-color.lua`, `scripts/tcm-executor-mode.lua`, `scripts/tcm-arrange.lua`: undo helper and no-op handling.
- Tests for the undo helper, the edit session, and the no-op cell; the ImGui and project-tab paths are verified manually in REAPER.
