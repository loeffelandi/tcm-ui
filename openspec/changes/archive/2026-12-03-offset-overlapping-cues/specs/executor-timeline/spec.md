# Spec Delta

## ADDED Requirements

### Requirement: Overlapping items are drawn one above the other
When the arrange helper starts and "Offset overlapping media items vertically" is off, the helper MUST turn that option on. Overlapping media items MUST then be drawn one above the other. Media items that do not overlap MUST stay on one row. The option applies to every track.

#### Scenario: Overlapping cues are stacked
- **WHEN** the option is off, two cue items on one track overlap, and the arrange helper starts
- **THEN** the option is on and those items are drawn one above the other

#### Scenario: Separate cues stay on one row
- **WHEN** the option is on and two cue items on one track do not overlap
- **THEN** both items are drawn on one row

### Requirement: The helper does not turn the offset off
The arrange helper MUST NOT turn "Offset overlapping media items vertically" off.

#### Scenario: A later start keeps the option
- **WHEN** the option is already on and the arrange helper starts
- **THEN** the option stays on

### Requirement: A missing offset action changes nothing
When the arrange helper cannot find the action for "Offset overlapping media items vertically", it MUST leave that option unchanged.

#### Scenario: The action is missing
- **WHEN** the action cannot be found and the option is off
- **THEN** the option stays off

### Requirement: The helper does not resize tracks
Turning the offset option on MUST NOT change any track's height.

#### Scenario: Tracks keep their height
- **WHEN** the arrange helper turns the option on
- **THEN** every track keeps its height
