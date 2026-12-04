# Design

## Context

See proposal.md for why. `settings_menu` in `src/cue_window/toolbar.lua` opens a popup and draws `frame_control`, `syntax_control`, then a `Land markers` button that calls `place_unlinked_markers`. `syntax_control` is the only caller of `host.set_syntax` from the window. The choice stays on the project as extstate `syntax`, and a missing value is already grandMA2. The row menu already splits groups with `ImGui_Separator` and uses `ImGui_MenuItem` for an action that closes the popup. The popup body runs only while the menu is open. A steady frame with the menu closed does not draw those controls.

## Goals / Non-Goals

**Goals:**

- The open settings menu draws Framerate, a separator, and a Land markers row, and does not draw Syntax.
- Activating Land markers still runs the existing pass and closes the menu.
- Opening or closing the menu does not call `set_syntax`.

**Non-Goals:**

- Deleting `set_syntax`, the extstate, or the rewrite that runs when the stored choice changes.
- An ADR. The behavior lives in the delta specs. The rejected alternatives below are a layout choice, not a new architecture rule.

## Decisions

1. Remove `syntax_control` and its call. Leave `host.set_syntax` and the marker rewrite in place. The menu has no path that writes the choice.

   Invariant: `settings_menu` does not call `syntax_control` or `set_syntax`. A violation puts grandMA2 and grandMA3 back in the menu, or writes the choice when the menu opens. `tests/cue_list_view_test.lua` slices `settings_menu` and fails if those calls return. `tests/syntax_switch_test.lua` keeps the host tests and stops requiring the combo strings in `toolbar.lua`.

   Rejected: leave `syntax_control` defined and skip the call. The function is then dead, and the combo strings stay one call away from the menu. The cost of deleting it is that bringing the switch back is a new change, which matches "for now".

2. Draw `frame_control`, then `ImGui_Separator` when that call exists, then `ImGui_MenuItem` labeled `Land markers`. On activation, call `place_unlinked_markers` and close the popup the same way the row menu closes: `MenuItem` inside this popup closes it. If this ReaImGui build does not close on `MenuItem`, call `ImGui_CloseCurrentPopup` after the pass.

   Invariant: the Land markers row is below a separator and the Framerate combo is above it. A violation stacks the action in the Framerate group. The settings-menu slice must contain `frame_control(ui)`, `ImGui_Separator`, `Land markers`, and `place_unlinked_markers`, in that order.

   Rejected: keep the button and only insert a separator. The button stays a form control and does not close the popup, so the setting and the action still read as one form. Rejected: a toolbar icon for Land markers. That widens the right cluster and moves the action out of Settings, which the spec does not ask for.

3. No work on the closed-menu frame. The new separator and menu item are inside the existing `BeginPopup` branch.

   Budget: a steady frame with the menu closed does no extra draw and no syntax or landing call. The open menu draws one fewer combo than today. A test that the closed-menu path in `right_tools` still only calls `settings_menu(ui)` detects a control leaking back onto the toolbar.

## Risks / Trade-offs

- [A project already stored as grandMA3 can no longer be switched from the window] → The extstate stays, and writes keep using it. Rollback is restoring `syntax_control` in the popup. No marker rewrite runs as part of this change.
- [`MenuItem` does not close the popup in this ReaImGui build] → Call `ImGui_CloseCurrentPopup` after the pass. The view test requires the menu to close, by `MenuItem` or by that call.
- [The whole-script needle `Syntax` in `cue_list_view_test.lua` fails once the combo is gone] → Drop that needle. The settings slice asserts the absence instead.

## Migration Plan

No project data moves. Extstate `syntax` is left as stored. A project with no value stays grandMA2 through the existing default. Rollback is putting `syntax_control(ui)` back between `frame_control` and Land markers and restoring the button. Markers are not rewritten on the way in or the way out.
