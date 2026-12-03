# Spec Delta

## ADDED Requirements

### Requirement: The item shows the cue number and name
A cue item MUST show one line with the cue number and, when the cue has a name, the cue name. A cue with only a number MUST show the number. A cue with only a name MUST show the name. A cue with neither MUST show no line. The stored field lines MUST NOT be drawn on the item.

#### Scenario: Number and name
- **WHEN** a cue number is 4 and the cue name is hit
- **THEN** the item line is "4 hit"

#### Scenario: Number only
- **WHEN** a cue number is 4 and the cue name is empty
- **THEN** the item line is "4"

#### Scenario: Name only
- **WHEN** the cue number is empty and the cue name is hit
- **THEN** the item line is "hit"

#### Scenario: Neither number nor name
- **WHEN** the cue number and the cue name are empty
- **THEN** the item shows no line

#### Scenario: The field lines are not drawn
- **WHEN** a cue item is shown
- **THEN** the item does not draw marker, command, cue_number, cue_name, cue_command, fade, or delay lines

### Requirement: Hovering a cue item shows the other fields
Hovering a cue item MUST show the timecode command, the cue command, the fade, the delay, and the marker id.

#### Scenario: Hover shows the fields that are not on the line
- **WHEN** the mouse is over a cue whose command is Go, whose fade is 2, whose delay is 0.5, and whose marker id is 19
- **THEN** the hover shows Go, 2, 0.5, and 19

### Requirement: An executor is status or bump
An executor MUST be status or bump. The choice MUST be stored on the folder track. A missing choice MUST be status. Every sub-track MUST use the folder's choice. The folder name MUST stay the executor name. The folder track icon MUST show the choice. An action on the selected track MUST toggle the choice. A selected child track MUST toggle its folder.

#### Scenario: A new executor holds
- **WHEN** an executor has no stored choice
- **THEN** it is status

#### Scenario: Drums toggles Main
- **WHEN** the selected track is Drums under Main and the user toggles the mode
- **THEN** Main is bump and the folder name is still Main

#### Scenario: The icon shows bump
- **WHEN** Main is bump
- **THEN** the Main folder track icon shows bump

### Requirement: A status cue runs until the next cue
A status cue other than Off or Kill MUST run until the next cue of that executor. The next cue MAY sit on another sub-track. Off and Kill MUST NOT hold. The previous cue MUST end at an Off or Kill, and that Off or Kill item MUST be half a second, or the fade when the fade is longer. A span that is not positive MUST still leave an item of half a second when the fade is not longer than that. Delay MUST NOT change the length.

#### Scenario: Twenty seconds until the next cue
- **WHEN** a status cue at 10 seconds has no fade and the next cue of that executor is at 30 seconds
- **THEN** the item length is 20 seconds

#### Scenario: The next cue is on another sub-track
- **WHEN** a status cue on Drums is at 10 seconds and the next cue of that executor is on Wash at 18 seconds
- **THEN** the Drums item length is 8 seconds

#### Scenario: Off ends the hold
- **WHEN** a status cue at 10 seconds is followed by Off at 30 seconds
- **THEN** the cue item length is 20 seconds and the Off item length is half a second

#### Scenario: Two cues at the same time stay visible
- **WHEN** two status cues of one executor share a time and neither fade is longer than half a second
- **THEN** each item length is half a second

#### Scenario: Delay does not change the length
- **WHEN** a status cue has delay 5 and the next cue is 20 seconds later
- **THEN** the item length is 20 seconds

### Requirement: The last status cue runs to the program end
The last holding cue of a status executor MUST run until the program item ends. The program item MUST be the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word. When the program item does not end after that cue, the item MUST be 4 seconds, or the fade when the fade is longer.

#### Scenario: One cue covers the rest of the song
- **WHEN** the only status cue is at 10 seconds, its fade is empty, and the program item ends at 100 seconds
- **THEN** the item length is 90 seconds

#### Scenario: No program end leaves four seconds
- **WHEN** the last status cue has an empty fade and the program item does not end after it
- **THEN** the item length is 4 seconds

### Requirement: A longer fade widens the item
When the fade is longer than the span the length rules give, the item MUST be as long as the fade. The item MAY overlap the next cue.

#### Scenario: Fade 10 with six seconds to the next cue
- **WHEN** a status cue has fade 10 and the next cue is 6 seconds later
- **THEN** the item length is 10 seconds

### Requirement: A bump cue is a short flash
A bump cue MUST be half a second, or the fade when the fade is longer. It MUST NOT run until the next cue or until the program end.

#### Scenario: A bump does not fill the gap
- **WHEN** a bump cue has an empty fade and the next cue is 20 seconds later
- **THEN** the item length is half a second

#### Scenario: A longer fade widens the bump
- **WHEN** a bump cue has fade 3
- **THEN** the item length is 3 seconds

### Requirement: The fade-in handle is the cue fade
The item fade-in length MUST equal the stored fade, limited by the item length. Setting the fade MUST move the handle. Dragging the handle MUST store that length as the fade and MUST keep the marker id. An empty fade or a fade of 0 MUST leave no fade-in curve.

#### Scenario: The list sets the handle
- **WHEN** the user sets a cue fade to 2 and the item is longer than 2 seconds
- **THEN** the fade-in handle is at 2 seconds

#### Scenario: The handle sets the fade
- **WHEN** the user drags a cue's fade-in handle to 3 seconds
- **THEN** the stored fade is 3 and the marker id is unchanged

#### Scenario: Fade 0 has no curve
- **WHEN** a cue fade is 0
- **THEN** the item has no fade-in curve

### Requirement: A dragged edge does not keep a custom length
A cue item MUST return to the length the mode rules give. Dragging the right edge MUST NOT leave another length. Changing the length MUST NOT move the linked marker.

#### Scenario: The edge comes back
- **WHEN** the user drags the right edge of a cue item to a length other than the rule and the position stays the same
- **THEN** the item returns to the rule length and the marker stays at the item position
