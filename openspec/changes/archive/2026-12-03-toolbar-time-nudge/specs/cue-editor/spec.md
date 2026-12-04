# Spec Delta

## MODIFIED Requirements

### Requirement: The toolbar groups its controls
The toolbar MUST separate four groups with a vertical line: search with the filter, the layout icons, Live with Jump, and the transport buttons. It MUST NOT show a name field, Interval, or Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Jump and -1s, and no name field follows the transport buttons

#### Scenario: Transport is the last group
- **WHEN** the cue list is open
- **THEN** +1s is the last control of that group and no name field follows it

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, Live, Jump, -1s, -10f, -1f, +1f, +10f, and +1s. The toolbar MUST NOT show Select all, Clear selection, a name field, Interval, or Rename. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show a name field, Interval, or Rename

#### Scenario: Jump follows Live
- **WHEN** the cue list is open
- **THEN** Jump is immediately after Live

#### Scenario: Transport follows Jump
- **WHEN** the cue list is open
- **THEN** -1s is immediately after Jump

## ADDED Requirements

### Requirement: The toolbar shows six transport buttons
The toolbar MUST show six buttons labeled -1s, -10f, -1f, +1f, +10f, and +1s, in that order, immediately after Jump.

#### Scenario: The labels are the deltas
- **WHEN** the cue list is open
- **THEN** the transport buttons read -1s, -10f, -1f, +1f, +10f, and +1s, in that order

### Requirement: A transport button shifts every selected cue
Activating a transport button MUST add its delta to every cue selected in the list and MUST leave every other cue at its time. The cue item and its marker MUST move to the new time. The marker id and the marker name MUST stay unchanged. The selection and the play position MUST stay. The undo MUST be one TCM Time block. With no cue selected, every cue MUST stay at its time.

#### Scenario: Two selected cues move by one frame
- **WHEN** the frame rate is 25, cues at 1 second and 3 seconds are selected, another cue is not, and the user activates +1f
- **THEN** the selected cues are at 1.04 seconds and 3.04 seconds, the other cue stays, and both marker ids and names stay unchanged

#### Scenario: No selection changes nothing
- **WHEN** no cue is selected and the user activates -10f
- **THEN** every cue stays at its time

#### Scenario: Playback stays
- **WHEN** playback is at 8 seconds, a cue at 2 seconds is selected, and the user activates +1s
- **THEN** playback stays at 8 seconds and that cue is at 3 seconds

#### Scenario: A nudge may pass zero
- **WHEN** a selected cue is at 0.5 seconds and the user activates -1s
- **THEN** that cue is at -0.5 seconds

### Requirement: Transport deltas use frames and seconds
-1f and +1f MUST be one project frame. -10f and +10f MUST be ten project frames. -1s and +1s MUST be one second. An unset or non-positive frame rate MUST use 30.

#### Scenario: Ten frames at 25
- **WHEN** the frame rate is 25, a selected cue is at 1 second, and the user activates -10f
- **THEN** that cue is at 0.6 seconds

#### Scenario: One second
- **WHEN** a selected cue is at 1 second and the user activates +1s
- **THEN** that cue is at 2 seconds

#### Scenario: An unset rate uses 30
- **WHEN** the frame rate is unset, a selected cue is at 0, and the user activates +1f
- **THEN** that cue is at 1/30 second
