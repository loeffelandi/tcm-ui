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

#### Scenario: Four times the executors
- **WHEN** the same profile runs with 160 executors instead of 40
- **THEN** p50 rises by no more than 20 %

## ADDED Requirements

### Requirement: Cost follows the visible rows and columns
The cue window MUST draw only the rows and the executor columns that are visible in its content area. Scrolling sideways MUST reveal a column that was not drawn a frame earlier. The number of cues and executors outside the content area MUST NOT raise the per-frame cost.

#### Scenario: Forty executors side by side
- **WHEN** the project has 40 executors, the layout is `side by side`, and the window is 1200 pixels wide
- **THEN** only the columns that fit the content width are drawn and horizontal scrolling reaches the rest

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
