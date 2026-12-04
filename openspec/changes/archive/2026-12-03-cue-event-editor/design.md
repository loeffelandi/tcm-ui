# Design

## Context

See proposal.md for why. Cue items already store fields and a marker id in item notes. `marker_syntax.write` already produces the canonical name. The waveform window in `scripts/tcm-ui.lua` is parked. REAPER's region/marker manager has a single name column and no cue, command, or fade columns.

## Goals / Non-Goals

**Goals:**

- One action creates the item and its marker.
- One list edits the cue fields and rewrites only that marker.

**Non-Goals:**

- Binding a particular keyboard key. The user assigns the action in REAPER.
- Changing the built-in region/marker manager, the waveform window, or marker landing.
- Using the item length as the fade.

## Decisions

### The action is a headless script

`scripts/tcm-new-cue.lua` reads the selected track and the edit cursor. No selected track returns without creating anything. A track inside an executor folder, including the folder track itself, uses that folder name as the executor. Other fields are empty. The script adds a 0.5 second item, adds one marker with `marker_syntax.write`, and stores that marker id in the item notes. The take name is empty.

Alternative: extend `scripts/tcm-ui.lua`. Rejected. That window stays parked.

### The cue list is its own window

`scripts/tcm-cues.lua` opens an ImGui window and lists cue items inside executor folders. Columns are time, executor, cue number, cue name, command, fade, and delay. Headers stay German: Zeit, Executor, Cue, Name, Befehl, Fade, Delay. The executor column is the folder name and is not edited here. Editing another field calls `marker_syntax.write` and sets that marker's name, keeping the id and the color. A failed write leaves the name. Editing the time sets the item position and the marker position, and leaves the name.

Alternative: add columns to the built-in region/marker manager. Rejected. That window does not take these columns.

### A pure module decides the name

`src/cue_editor.lua` plans the new cue from a track record and a cursor time, and plans the marker name after a field edit. It does not reference the host. The host applies the plan.

## Risks / Trade-offs

- [An edit rewrites a landed Mr24 name] → The rewrite happens only when the user changes a field in the list. Landing still does not rewrite names.
- [The user expects a fixed key] → The action is what REAPER binds. The spec does not reserve a key.

## Migration Plan

The two scripts are started from REAPER's action list. Existing items and markers stay until the user runs the action or edits a row. Removing the scripts leaves items and markers in the project.

## Open Questions

None. The shortcut key is chosen in REAPER, not in this change.
