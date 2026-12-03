# Design

## Context

See proposal.md for why. `scripts/tcm-cues.lua` already calls `SetNextFrameWantCaptureKeyboard` with the previous frame's `hold_keys`, and it sets `ConfigVar_NavCaptureKeyboard` to 0. `hold_keys` is true when any item is active, when a popup called `mark_popup`, or when the row menu is open. ReaImGui still enables keyboard navigation from its own preference (`navenable=1` on this machine). While that flag is on, space, Enter, and the arrow keys activate the focused widget even when the window is not reporting itself as a text field. Activating the search field then keeps the keyboard.

REAPER asks the focused window whether it is a text field. ReaImGui answers yes while `WantCaptureKeyboard` is true, and main shortcuts stop. The Region/Marker Manager answers no until a name is being typed.

## Goals / Non-Goals

**Goals:**

- Idle focus leaves main shortcuts with REAPER.
- A text field and an open menu keep their keys.
- Command-Backspace still reaches the existing delete confirmation.

**Non-Goals:**

- Changing when the second plain click opens a cell.
- Giving the cue list its own arrow-key selection.
- Forwarding one named action, such as only play/stop.

## Decisions

### Main shortcuts are sent while the window is idle

`WantCaptureKeyboard` false does not run the Main shortcut section. ReaImGui's accelerator hook passes the key to its own view, and space for play/stop lives in Main, not in Global. While the cue window is focused and idle, the next frame keeps capture on so REAPER does not also see the key, and each key press is handed to the Main section with `CF_SendActionShortcut`. A text field or an open menu does not forward.

The rejected alternative is `JS_Window_SetFocus` on the main window. On macOS that raises the main window and covers a floating cue list.

### Capture stays on while the window is focused

`hold_keys` is true when `IsAnyItemActive` is true or when `block_shortcuts` or the row menu is open. While the window is focused and idle, `steal_keys` is true. The next frame calls `SetNextFrameWantCaptureKeyboard` when either is true, so a forwarded key is not also run by REAPER. The frame that leaves a text field or a menu does not forward; the next shortcut does.

The rejected alternative is to call `Main_OnCommand` for space only. The user asked to keep driving REAPER, not to special-case one key.

The rejected alternative is to move focus back to the arrange view after every click. The cue window would then miss Command-Backspace and typed edits.

### Turn keyboard navigation off unless a menu is open

At the start of each frame, set `ConfigFlags_NavEnableKeyboard` only when a menu is open. The cue window also uses `WindowFlags_NoNavInputs`, so the list itself does not take space, Enter, or arrows. A menu is a separate popup, and the keys stay out of REAPER because capture is on.

The rejected alternative is to leave navigation on and rely on `NavCaptureKeyboard` being 0. That preference is already 0 here, and space still activates the focused widget.

### Command-Backspace stays on the existing path

`delete_chord` still runs only when the window is focused, no item is active, and no menu is open. It still calls `confirm_delete`. The same frame sets `hold_keys` so the key release is not left stuck. The chord is not given its own shortcut table.

## Risks / Trade-offs

- [Capture applies on the next frame] → One key can still land in REAPER in the frame a field becomes active, and one key can still be captured in the frame it closes. That is the ReaImGui frame boundary. Escape then space is the specified recovery.
- [A held button counts as an active item for that press] → Shortcuts pause only while the mouse button is down. Releasing it returns them.
- [Command-Backspace can also match a REAPER shortcut] → The script still opens the delete confirmation and does not forward that chord. This change does not reserve the chord inside REAPER.
- [Forwarding depends on SWS] → `CF_SendActionShortcut` is the Main-section lookup. Without SWS the key stays in the window.

## Migration Plan

No project data changes. Rollback restores the previous capture flag and leaves navigation at the ReaImGui preference.

## Open Questions

None.
