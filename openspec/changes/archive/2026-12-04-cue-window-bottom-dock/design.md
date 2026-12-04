# Design

## Context

See proposal.md for why. `scripts/tcm-cues.lua` calls `SetNextWindowDockID` with dock id 0 and `Cond_Once`, then sets a fixed position and size with the same condition. `Cond_Once` applies on every new script run, so the window is forced floating and the saved placement does not survive the next open. ReaImGui dock ids `-1` through `-16` are REAPER docker indexes `0` through `15`: the id is the bitwise complement of the index. `DockGetPosition` reports `0` for the bottom, `1` left, `2` top, `3` right, and a negative value when the position is unknown. A floating docker is not `0`. A newly docked window is activated by ReaImGui when it is created, and `SetNextWindowFocus` before `Begin` selects its tab.

## Goals / Non-Goals

**Goals:**

- Each open docks in the bottom docker, computed from reported positions, including when an earlier open saved another placement.
- A later frame of that open does not move the window.
- Focus is requested on the first frame of an open and not again.

**Non-Goals:**

- A new module. The docker choice is a pure function on the existing window-state module, which already must not touch REAPER.

## Decisions

### Once per open, on the first drawn frame

The first drawn frame calls `SetNextWindowDockID` with `Cond_Always` and the bottom docker id, then sets `dock_latched`. Later frames of that open do not call it, so a move or an undock during the open stays until the script starts again. The next open forces the bottom docker again. There is no saved position or size call.

Invariant: every open starts in the bottom docker, and a later frame of that open does not pull the window back. What breaks: the window stays in a side docker or floating after the user opens it again, or the user cannot undock during the open.

Rejected: the first-use condition. A saved floating or side placement then kept the window out of the bottom docker on the next open.

Rejected: applying it on every frame. The cost is that the user cannot undock during the session.

Detected by `tests/cue_list_view_test.lua`: the dock call uses `Cond_Always` and `bottom_dock_id`, is gated by `dock_latched`, and the script does not use the first-use condition, the once condition, or `SetNextWindowPos`.

### The bottom docker is the lowest index whose position is 0

`bottom_dock_id` takes the position query. It returns the bitwise complement of the lowest index in `0..15` whose result is exactly `0`. A missing query, a non-function, or no `0` returns `-1`, which is the first docker. Any other number, including a negative unknown, is skipped.

Invariant: index `0` maps to id `-1`, and a later bottom index maps to that index's complement. What breaks: the window docks on the left or the right when the bottom docker is not index `0`.

Rejected: hard-coding `-1`. The cost is the wrong edge on a layout whose bottom docker has a higher index.

Detected by `tests/cue_window_state_test.lua`: index `2` returning `0` yields the complement of `2`; no `0` and a missing query yield `-1`; a negative position is skipped when another index is `0`. The state module still does not reference REAPER.

### Focus is one request before the first Begin

A flag on the script, not on the window state, remembers that this open already requested focus. The request runs before the first `Begin` and the flag is set even when the focus call is missing, so a later frame does not ask again. The window does not set the flag that suppresses focus on appearing.

Invariant: one open produces one focus request. What breaks: the arrange view loses the keyboard on every frame, or the cue window never becomes the selected docker tab.

Rejected: requesting focus after `Begin` on every visible frame. The cost is that a click in the arrange view is undone by the next frame.

Detected by `tests/cue_list_view_test.lua`: the focus request sits before `Begin`, is gated by a flag that is set on that same path, and is absent from the rest of the loop.

The position query is at most 16 reads on the frame that opens the window. It does not grow with the cue count and stays inside the existing frame budget.

## Risks / Trade-offs

- [A saved floating block is still on disk] → `Cond_Always` on the next open overrides it. The one-time removal of that window block keeps the old floating coordinates from being the saved size. Table layout blocks stay.
- [A host whose position codes differ from `0` = bottom docks in the first docker] → The fallback is the first docker, which is the bottom docker on the default layout. The user sees the window and no message.
- [Focus on open pulls the keyboard out of the arrange view] → That is the requested open. Later frames do not repeat it.

## Migration Plan

Remove the saved `[Window][TCM Cues]` block from the local ReaImGui settings for this context so the next open has no placement. Leave every other block. Rollback is reverting the three placement calls and the focus request; the user can then undock or dock by hand. No project data is migrated.
