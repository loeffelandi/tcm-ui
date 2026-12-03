# Design

## Context

- `src/cue_window/toolbar.lua` owns the toolbar. `toolbar_split` draws the divider between groups. The nudge group is a fixed list of six buttons in `draw`.
- `src/cue_window/menus.lua` already brackets a color edit with one undo block through `begin_color_undo` and `end_color_undo`.
- `src/executor_tracks.lua` finds a folder track by name, reads and writes `P_EXT:TCM_MODE`, and keeps the track icon in sync.
- `host.set_executor_color(name, native)` already exists and is used by the executor cell menu.

## Goals / Non-Goals

**Goals:**

- One visible place that lists every executor and sets its mode and color.
- The button sits in the toolbar flow, not pinned to the right edge.
- One undo step per change.

**Non-Goals:**

- A track-panel button, a theme patch, or a mixer control.
- Renaming, reordering, adding, or deleting an executor from the dialog.
- Sub-track colors in this dialog.

## Decisions

### The button sits after the nudge group

`ExecConfig` follows the six nudge buttons, separated by `toolbar_split`. It is not part of the right-hand group, so it does not compete with the search field and the gear for space.

Alternative: the right-hand group. Rejected by the operator: the dropdown was mispositioned there and looked wrong next to the gear.

### A modal lists every executor

`ImGui_BeginPopupModal` draws the dialog. It is submitted every frame from `draw`, so it stays open while the user works in it. Each row is: executor name, two mode choices with the current one marked, and a color edit.

Alternative: configure only the selected executor. Rejected. The operator asked for a per-executor dialog, and a list shows every executor at once.

### Each row has its own mode choice

The two choices are radio buttons, so the current one is marked by its dot and a click does not close the dialog. `ImGui_Selectable` was tried first: it closes the surrounding popup on a click unless `DontClosePopups` is available, and that flag is not exposed by this ReaImGui build. A click runs `host.set_executor_mode_at(name, value)` inside `undo.run` with `TCM Mode`.

Alternative: one toggle button. Rejected. A toggle does not show what the other state is, and the operator asked to configure, not to flip blind. Alternative: a highlighted `Selectable`. Rejected, because it closed the dialog on every click.

### The color edit reuses the existing undo bracket

`set_executor_color` runs inside `menus.begin_color_undo(ui, "exec-config")`, and the bracket closes on the first frame without a change. Dragging the picker therefore produces one undo step, not one per frame.

## Risks / Trade-offs

- [Many executors make the dialog tall] → The list is plain rows without nested widgets; a large show can scroll in a later slice.
- [A color edit can be aborted] → The bracket closes on the next frame without a change, which matches the existing cell menu.
- [The dialog is modal] → It blocks the cue list while open, which is intended for a configuration dialog the user closes with `Close`.

## Migration Plan

No project data and no theme data. Removing the change deletes the button and the dialog; modes and colors stay on the tracks.
