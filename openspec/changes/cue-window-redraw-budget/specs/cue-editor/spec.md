# Spec Delta

## MODIFIED Requirements

### Requirement: The cue list stays responsive with large shows
With 1000 cues and 40 executors, the cue list MUST stay interactive. Scrolling, live follow, and a row edit MUST NOT become slower as cues outside the viewport grow. A frame MUST do the same order of work as a frame in a 40-cue project, plus the visible rows. A drawn frame MUST cost at most 10 ms p95 and 5 ms p50 in every layout, measured over 300 frames.

#### Scenario: Scrolling a large show
- **WHEN** the project has 1000 cues and 40 executors and the user scrolls the list
- **THEN** rows follow without a visible stall and the sticky header stays in place

#### Scenario: Live follow in a large show
- **WHEN** live mode is on and the marked cue changes
- **THEN** the list scrolls that cue into view on that frame

#### Scenario: Editing a row in a large show
- **WHEN** the user edits a cue field with 1000 cues loaded
- **THEN** the row shows the new value on the next frame without a whole-list pause

#### Scenario: A repeated cue number
- **WHEN** the list draws the Cue column for many rows
- **THEN** the warning for a repeated number appears with the row and does not lag behind the list

#### Scenario: The frame budget is measured
- **WHEN** 300 frames are profiled with 1000 cues and 40 executors in each layout
- **THEN** p50 is at most 5 ms and p95 is at most 10 ms in all three layouts

#### Scenario: Twice the cues
- **WHEN** the same profile runs with 2000 cues instead of 1000
- **THEN** p50 rises by no more than 20 %

### Requirement: The last played cue is marked
While playback runs or live mode is on, the cue list MUST mark the cue with the latest time at or before the play position. A cue after the play position MUST NOT be marked. When every cue is after the play position, no cue is marked. While playback is stopped and live mode is off, the list MUST NOT read the play position and no cue is marked. The mark MUST stay separate from the checkbox selection.

#### Scenario: The play position is between two cues
- **WHEN** one cue is at 2 seconds, another cue is at 10 seconds, and the play position is 5 seconds
- **THEN** the cue at 2 seconds is marked and the cue at 10 seconds is not

#### Scenario: Playback has not reached a cue
- **WHEN** every cue is after the play position
- **THEN** no cue is marked

#### Scenario: Stopped with live off
- **WHEN** playback is stopped, live mode is off, and a cue sits before the last play position
- **THEN** no cue is marked and the play position is not read

## ADDED Requirements

### Requirement: Cost follows the visible rows
The cue window MUST draw only the rows that are visible in its content area. Side by side MUST show every executor column at once, and each column MUST take an equal share of the width. The number of cues outside the viewport MUST NOT raise the per-frame cost.

#### Scenario: Every executor stays on screen
- **WHEN** the layout is side by side and the project has more than one executor
- **THEN** every executor column is visible and the row has no horizontal scrollbar

#### Scenario: A thousand rows off screen
- **WHEN** the list is scrolled to the middle with 1000 cues loaded
- **THEN** the frame cost is the same as with 40 cues loaded

### Requirement: An idle cue window does not redraw
While playback is stopped and neither the pointer, the keyboard, nor the project state changed, the cue window MUST NOT draw more than twice per second. While a fade bar is inside its fade window, the window MUST draw on every deferred frame. While playback runs without an active fade, it MUST redraw between ten and twelve times per second so the countdown keeps up. Input MUST end the idle state on the next frame.

#### Scenario: An untouched window in a stopped project
- **WHEN** the window is open, playback is stopped, and nothing touches the window for ten seconds
- **THEN** it draws at most twenty frames in that time

#### Scenario: The countdown while playing
- **WHEN** playback runs for ten seconds with no active fade and nothing touches the window
- **THEN** the countdown updates at least a hundred times and the window draws at most a hundred and twenty frames

#### Scenario: A fade bar does not step
- **WHEN** a cue is inside its fade window and playback runs
- **THEN** the bar advances on every deferred frame instead of ten times per second

#### Scenario: Input wakes the window
- **WHEN** the window is idle and the user moves the pointer over a row
- **THEN** the next frame is drawn and the row shows its hover state

#### Scenario: A change outside the window wakes it
- **WHEN** the window is idle and a cue is added from the REAPER action
- **THEN** the next frame shows the new row
