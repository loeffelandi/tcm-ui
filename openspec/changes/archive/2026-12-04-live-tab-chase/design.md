# Design

## Context

See proposal.md for why. The cue window already stores the executor of one selected arrange cue on `state.tab_name`, and it stores the firing cue's executor there while live mode is on and no arrange selection is holding. The tab bar does not select from that field. `src/cue_window/table.lua` passes the select-this-tab flag only while live mode is on, and only for the firing cue's executor. The tab that actually opens then overwrites `state.tab_name`.

With live mode off, an arrange click writes the executor and the already open tab writes it back. With live mode on, the flag forces the firing executor every frame, so the arrange click never becomes the visible tab. Scrolling to that cue already runs once the cue's table is the one on screen.

## Goals / Non-Goals

**Goals:**

- One pure decision picks the executor tab to force on this frame, or picks none.
- The tab bar selects a tab only when that decision names one.
- The Chase switch is window state, default on, and the arrange click wins over the firing cue on the frame it happens.

**Non-Goals:**

- An ADR. The rejected choices are local to this window and the spec scenarios detect a violation.
- Changing how a cue becomes marked, or how a drawn row scrolls.

## Decisions

### The window owns Chase, and the project does not

`cue_window.state.new` gains `chase_tabs = true`. Closing the window drops it because the next open builds a new state. Nothing calls project extstate.

Rejected alternative: store the switch in project extstate. Live and Jump are not stored. A stored value is a second source of truth, and a project that was saved with the switch off would surprise the next session. The cost of leaving it in the window is that the user turns Chase off again after each open.

Invariant: Chase starts on, and no marker write happens when it changes. What breaks: the first open of a show jumps tabs after the user had turned Chase off last time, or turning the switch adds an undo step. A test asserts the default on a new state, and a source check asserts the button does not call the host.

### One function names the tab to force

`forced_tab(tabs, live, chase, holding, marked_folder, follow_folder)` lives in `cue_window/state.lua`. It returns an executor name, or nil.

- Not the tab layout: nil.
- `follow_folder` is a non-empty name: that name. This is the arrange click, with live mode on or off, and with Chase on or off.
- Else the tab layout, live mode, Chase, not holding, and a non-empty marked folder: that folder.
- Else nil.

The loop passes a marked folder only when that cue is among the visible rows. A search or filter that hides it passes an empty folder, so the open tab stays. `follow_folder` is already set only when the clicked cue is in the visible rows.

The loop writes `state.tab_name` only when `forced_tab` returns a name, then keeps the existing fallback when that name is not one of the visible tabs. The layout receives the returned name and passes the select-this-tab flag only for that name. Nil passes no flag, so the tab the user opened stays, and the tab an arrange click opened stays on the following frames.

Holding is the existing yield: the frame of an arrange click records the marked cue, and later frames stay held until that marked cue changes. On the click frame `follow_folder` wins. On later held frames the function returns nil while Chase is on, so the firing tab does not take over. When the marked cue changes, the hold ends and Chase selects the new firing tab. With Chase off the marked folder is never selected, so a later firing cue leaves the clicked tab in place.

Rejected alternative: keep writing `state.tab_name` and skip the select flag. The tab bar ignores that field. That is the current failure with live mode off. The cost of the flag is that it must be passed only on a forced frame. Passing it for the current tab on every frame would swallow a click on another tab in the same frame.

Rejected alternative: pass the flag for the firing executor whenever live mode is on. That is the current failure with live mode on. An arrange click cannot open its tab.

Invariant: with Chase off, a frame does not select the firing executor unless that same name is the arrange target on this frame. What breaks: the open tab jumps to a cue on another executor while the user is watching one tab. `tests/cue_window_state_test.lua` covers the table of inputs. A source check covers that the tab bar uses `forced_tab` and does not select from live mode and the firing folder alone.

### Chase sits with Live

The toolbar draws an icon button labeled Chase, armed while the switch is on, after Live and before Jump, and only in the tab layout. The same view key that commits an open edit when Live changes includes Chase, so turning the switch does not drop a typed value. The button does not call the host.

The frame path adds one name comparison per drawn tab, which the tab bar already walks. It adds no scan of cues. The existing frame budget is unchanged: a frame stays the visible rows plus a constant, and the published 10 ms p95 / 5 ms p50 budget is not retuned.

## Risks / Trade-offs

- [A manual tab click while Chase is on lasts less than a frame] → That is the spec. The firing tab is selected again on the next frame. An arrange click is the gesture that holds.
- [The select flag and a tab click arrive on the same frame] → The flag is passed only when `forced_tab` returns a name. A nil result leaves the click to the tab bar.
- [The marked cue is hidden, but its executor still has other visible cues] → The marked folder is omitted unless the marked cue itself is visible, so the open tab stays and the search text stays.
- [The source test looks for `state.tab_name = follow_folder`] → That line moves into the decision function. The test looks for `forced_tab` instead, and the behavior sits in the state test.

## Migration Plan

No project value is stored. The next open starts with Chase on, which is today's behavior. Rollback is reverting the change. There is no data migration.

## Open Questions

None. The switch is not stored, the arrange click works with live mode on or off, and a firing cue on the open tab still scrolls.
