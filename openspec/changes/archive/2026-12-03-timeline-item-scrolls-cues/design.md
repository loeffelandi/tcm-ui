# Design

## Context

The cue window and the arrange helper are separate scripts. Selection, scroll, layout, search, and the filter live in the cue window. Live mode scrolls with `SetScrollHereY` when the marked cue changes, and remembers that mark so it does not scroll again. A cue item carries its marker id. The list rows use that same id. See proposal.md for why.

## Goals / Non-Goals

**Goals:**

- One selected cue item produces one scroll and one list selection.
- The window reads the arrange selection itself.

**Non-Goals:**

- Moving the edit cursor or the play position.
- Following a selection of several items.
- Clearing search or the filter to reveal a hidden cue.

## Decisions

### The cue window reads the selection

Each frame, the cue window asks which selected arrange items are cues. The arrange helper does not write that fact anywhere. The selection is already in the project, and the list state that must move is in the window.

Rejected: the arrange loop stores the clicked marker id for the window to pick up. That adds a second writer for a value REAPER already exposes.

### Follow only a selection of one cue

A pure function takes the marker ids of the selected cue items and the count of selected arrange items. It returns that marker id when both counts are 1. Any other count returns nothing. A video item selected together with a cue is not followed. The host reads the selected items and keeps items that are cues.

Rejected: always following `GetSelectedMediaItem` at index 0. That index is the first selected item, not a promise that the selection is one cue.

### Scroll once per selection

The window remembers the marker id it last followed. While that item stays the single selected cue, it does not scroll again, so a later scroll in the list stays put. Selecting a different single cue item scrolls again. The list selection becomes that cue alone, and no cell starts editing.

A cue hidden by search or by the filter is not in the displayed rows. The window then does not scroll and does not change the selection. Tabs switches to that cue's executor before the scroll, so the row exists in the shown table. Side by side scrolls only the column that contains the cue.

### Live mode yields until the mark changes

The follow scroll uses the same `SetScrollHereY` path as live mode, aimed at the followed cue. After that scroll, the remembered live mark is set to the current playhead mark. Live mode does not scroll back on the next frames. When the marked cue changes, the existing live scroll runs again.

Rejected: leaving live mode on and letting it win in the same frame. The click would flash and disappear.

## Risks / Trade-offs

- [REAPER may move the edit cursor when an item is clicked] → This change does not call a seek or a cursor move. Playback stays where it is.
- [A click during playback is replaced when the next cue becomes marked] → That is the live-mode rule. The click holds only until the mark changes.
- [The first selected item is not the clicked item when several items are selected] → Several selected items do not move the list, so the order does not matter.

## Migration Plan

No stored data changes. Stopping the cue window removes the follow. The arrange view is unchanged.
