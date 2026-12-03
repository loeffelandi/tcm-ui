# Design

## Context

The cue list runs one `reaper.defer` loop. `loop` calls `ImGui_Begin`, draws inside `if visible`, and calls `ImGui_End` only in that branch. `guarded` wraps the loop in `xpcall` and stops deferring after an error. `commit` is the only undo wrapper in the cue window; four other scripts open and close undo blocks by hand. `cell` reports a change when an edit loses focus, whatever the text. The arrange loop writes the fade field from `follow_cue_items` without an undo block. `reaper_host` uses project 0 for every call.

## Goals / Non-Goals

**Goals:**

- A collapsed window, a clipped frame, and a transient error all leave the list usable.
- Undo contains one step per real user change and no empty steps.
- Every entry script closes its undo block on any path.
- Editing cannot touch a project the window does not show.

**Non-Goals:**

- Following the active project tab. The window stays bound to one project; switching is refused, not supported.
- Multi-project snapshots or per-tab caches.
- Changing how the list draws or filters.

## Decisions

**1. End every begun frame outside `visible`.**
`Begin` is always followed by `End`, and `window_open` records that a frame was begun so the error path can still close it. The draw body stays inside `if visible`.
Alternative rejected: wrapping `Begin`/`End` in `pcall` hides a pairing bug instead of preventing it.

**2. One error is shown, three stop the loop.**
`guarded` closes the frame, writes `tcm-cues-err.txt`, keeps the message in `last_error`, and re-defers with an error streak. A successful frame resets the streak. At three consecutive errors it stops and shows one message box. The window shows `last_error` in a status line while the loop continues.
Alternative rejected: a message box per error. It blocks the defer loop and produces a wall of dialogs.

**3. One undo helper with an injected host.**
`src/undo.lua` exposes `run(api, label, fn)`: begin, `pcall(fn)`, end in every case, return `ok, result`. `commit` and the four entry scripts use it. It takes the REAPER table as a parameter so a fake table can assert begin/end pairing, the label, and the error path.
Alternative rejected: repairing the five open-coded sites one by one. The next action would copy the broken shape again.

**4. A cell compares its text with the value it opened with.**
`cell` stores the incoming text when editing starts and returns a change only when the final text differs. This keeps the marker and item untouched for a click in and out, and keeps the undo history clean.
Alternative rejected: re-reading the field after the edit. It needs another API round trip and cannot tell an unchanged text from a rewrite.

**5. A fade drag is one undo block.**
The first fade text change starts a labelled block. Further changes join it. The block ends on the next frame where the fade stops changing, or after 500 ms without a change, measured with `reaper.time_precise` when present and a frame counter otherwise.
Alternative rejected: one block per frame. A drag would fill the undo list and make one motion hard to revert.

**6. The window is bound to project 0.**
`reaper_host` sends every call to project 0, so the window records the handle of project 0 with `reaper.EnumProjects(0, "")` at startup. Every frame it compares the active project (`EnumProjects(-1)`) with that handle. While they differ, row menus, cell edits, delete, and keyboard chords are disabled and the toolbar states that the window edits project 0. `host` also exposes a bound-project check so a write cannot slip through another path.
Alternative rejected: following the active tab. Every host call hardcodes project 0; following would require threading a project handle through the whole adapter, which is a separate change.

**7. Undo names are English.**
The remaining German labels (`TCM Event anlegen`, `TCM Modus`, `TCM Marker zeigen`, and any other) become English. The existing requirement already demands it.

**8. An edit session owns its write.**
`edit_session[token]` stores `{ original = value, apply = fn }`. The cell registers `apply` for its field: cue number, cue name, command, fade, delay, time, and delta. `flush_edits` calls `apply(buffers[token])` only when the text differs from `original`, then clears the session. It runs on blur, before a new field opens, before a view change (layout, tab, search, filter, live), and before the window closes. `settle_edits` flushes the old session and then focuses the newly opened one; the current `still` gate is removed. `clear_edits` is deleted. For Time and Delta, a rejected parse makes `apply` return `nil, message`; the session stays open, the text stays, and `ui.notice` shows the English message. The numeric fields keep their existing input filter, which already refuses characters the field does not accept.
Alternative rejected: keeping the per-call commit on blur only. It cannot see a cell that stopped being drawn, which is how a view change drops the value today.
Alternative rejected: keeping buffers forever. A cell that is never drawn again would hold a value the project never sees.

The view change is detected with one key: layout, tab, search text, filter flags, and live. When the key differs from the previous frame, the pending session flushes before the new layout draws. This covers the toolbar, the tab bar, the search field, and live mode with one rule.

## Risks / Trade-offs

- Re-deferring after an error can repeat a crash → the streak stops after three frames and reports once.
- A paused fade drag can split into two undo steps → 500 ms is longer than a normal pause and shorter than a deliberate second edit; acceptable.
- Disabling edits on a tab switch can surprise a user who expected the window to follow → the notice names the project and the action to return.
- `reaper.EnumProjects` may be missing in old builds → feature-detect and treat the window as bound.
- Flushing on every view change can add an undo step the user did not expect → only a changed text flushes, and the notice says what was written.
- A session whose `apply` fails must not be cleared → keep the session open and show the reason; the next attempt repeats the same apply.

## Migration Plan

No data migration. The changes are runtime behaviour; a rollback is a revert of the change.

## Open Questions

None.
