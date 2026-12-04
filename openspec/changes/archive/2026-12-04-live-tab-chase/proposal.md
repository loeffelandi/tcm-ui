# Proposal

## Why

In the tab layout, live mode opens the executor tab of every cue that fires. That is the right default while calling a show, and it is the wrong one while watching one executor. A click on one cue item in the arrange view is supposed to open that cue's tab. It does not, whether live mode is on or off.

## What Changes

- The cue window gains a tab-chase switch. Opening the window starts with tab chase on. While it is on, live mode in the tab layout opens the executor tab of the marked cue, as it does today.
- Turning tab chase off leaves the open tab where the user put it. A marked cue on that same tab still scrolls into view. A marked cue on another executor does not change the tab and does not scroll it.
- Selecting one cue item in the arrange view opens that cue's executor tab and scrolls the cue into view. This holds with live mode on and with live mode off. With tab chase on, that tab holds until the marked cue changes, and then the marked cue's tab opens again. With tab chase off, a later marked cue does not change the tab the click opened.
- The switch lasts for the open window only. It does not write a marker, move the play position, or add an undo step. The list layout and side by side ignore it.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-editor`: Live mode in the tab layout can stop opening the firing cue's tab. An arrange click on one cue item opens that executor's tab with live mode on or off. While tab chase is on, that tab holds until the marked cue changes.

## Impact

- The cue window toolbar shows the switch in the tab layout.
- The tab bar follows the marked cue only while tab chase is on, and follows one selected arrange cue item in every case the list already scrolls to that item.
- Tests cover the switch, the held tab, and the arrange click. No marker, project state, or install change.

## Out of Scope

- Remembering the switch after the window closes, or storing it in the project.
- List layout and side by side live scrolling.
- Which cue is marked, the countdown, fade bars, and jump mode.
- Selecting several cue items, a non-cue item, or a cue hidden by search or by the filter.
