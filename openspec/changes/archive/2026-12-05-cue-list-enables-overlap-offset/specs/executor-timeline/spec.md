# Spec Delta

## ADDED Requirements

### Requirement: The cue list turns the overlap offset on at start
When the cue list starts and "Offset overlapping media items vertically" is off, the cue list MUST turn that option on before the first frame. The cue list MUST leave the option unchanged when it is already on or when the action cannot be found. The cue list MUST NOT turn the option off. The option applies to every track.

#### Scenario: A start with the option off
- **WHEN** the option is off and the cue list starts
- **THEN** the option is on

#### Scenario: A start with the option on
- **WHEN** the option is on and the cue list starts
- **THEN** the option stays on

#### Scenario: The action is missing
- **WHEN** the action for "Offset overlapping media items vertically" cannot be found and the option is off
- **THEN** the option stays off
