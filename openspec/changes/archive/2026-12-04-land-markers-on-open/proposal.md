# Proposal

## Why

A project that already has Timecode Mate markers opens with those markers on the ruler and an empty cue list. Landing and hiding the ruler marker lane exist, but only when the arrange helper is started by hand. The cue list is the startup action, so the show never appears until that second action runs.

## What Changes

- When the cue list opens on the project it shows, hide the ruler marker lane and land every project marker that is not already linked to a cue item. Landing keeps the existing rules: a matching executor folder receives its markers, and a project with no executor gets one plain track named "Main". Marker ids and stored names stay. A video track receives none of those items.
- The settings menu gains a Land markers control that runs that same pass again on the project the window shows.
- A pass that creates items is one undo step. A pass that creates nothing adds no undo step. The lane is still hidden.
- While another project tab is active, neither the open nor the control changes either project.

Out of scope: editing a project tab the window does not show, the arrange helper's follow loop, overlap offset, and cue hover, rewriting marker names on landing, and which action is the startup action.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `executor-timeline`: opening the cue list lands unlinked markers and hides the ruler marker lane.
- `cue-editor`: the settings menu can run that landing again.

## Impact

- `scripts/tcm-cues.lua` runs one landing pass when the list opens and hides the marker lane.
- `src/cue_window/toolbar.lua` adds the settings control.
- Tests cover the open-time pass, the empty pass, the other-tab refusal, and the settings control.
