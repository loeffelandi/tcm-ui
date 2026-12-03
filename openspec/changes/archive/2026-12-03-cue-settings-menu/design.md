# Design

## Context

See proposal.md for why the toolbar changes. `frame_control` and `syntax_control` in `scripts/tcm-cues.lua` are combos labeled Framerate and Syntax, drawn on the toolbar after Live. `icon_button` already draws an icon-only button and a hover name when asked. Select all and Clear selection call it with the English label as the caption. The gear does not exist yet. ReaImGui 0.10.0.5 has popups and `SetItemTooltip`.

`cue-list-units-icons` no longer carries the icon requirement. This change owns the toolbar icons, including the search and layout buttons that are already icon-only.

## Goals / Non-Goals

**Goals:**

- One gear button, one popup, the two existing combos moved into it unchanged.
- Select all and clear selection use the icon-only path that the layout buttons already use.

**Non-Goals:**

- A blocking modal.
- Moving Live, Selected executor, Rename, or the search field.
- Changing which frame rates exist, or how a syntax switch rewrites markers.
- Redrawing the theme.

## Decisions

### The gear opens a popup, not a modal

A settings icon sits on the toolbar. Hovering it shows Settings. Clicking it opens a popup. The popup calls `frame_control` and `syntax_control` and no other toolbar control. Clicking outside closes the popup and does not write a rate or a syntax.

A modal was the other option in the request. The popup keeps the list visible and uses the menu the request named first.

### Select all and clear selection drop the caption

Both buttons pass the icon-only flag. The captions stay off the button. Hover text stays Select all and Clear selection. The check and the clear stroke stay. Idle `#F5F5F0`.

Leaving the long labels was rejected. They are the remaining wide controls on the toolbar.

### The frame-rate value still applies on open

Opening the list still sets a missing rate to 30 and still leaves a positive rate alone. The combo is not drawn until the popup is open. The tests that read the script keep finding the label Framerate inside the popup path.

## Risks / Trade-offs

- [The rate and the syntax are one click further away] → The gear is on the same toolbar, and the popup shows only those two controls.
- [A missing rate no longer has a visible 30 until the menu opens] → The project rate is still set on open. The menu shows 30 after that.

## Migration Plan

No stored data changes. Rollback draws the two combos on the toolbar again and restores the two button captions.

## Open Questions

None.
