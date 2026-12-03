# Spec Delta

## MODIFIED Requirements

### Requirement: The cue list shows the project frame rate
The cue list MUST show the open project's frame rate in the settings menu. The control MUST be labeled Framerate. The toolbar MUST NOT show it.

#### Scenario: The project is 30
- **WHEN** the project frame rate is 30 and the user opens the settings menu
- **THEN** the Framerate control shows 30

#### Scenario: The project is 25
- **WHEN** the project frame rate is 25 and the user opens the settings menu
- **THEN** the Framerate control shows 25

#### Scenario: Another rate stays visible
- **WHEN** the project frame rate is 24 and the user opens the settings menu
- **THEN** the Framerate control shows 24

#### Scenario: The toolbar has no frame rate
- **WHEN** the cue list is open and the settings menu is closed
- **THEN** the toolbar does not show Framerate

### Requirement: A missing rate is 30
When the project reports no positive frame rate, the extension MUST set the project frame rate to 30. Opening the cue list MUST NOT replace a positive rate the project already has. The Framerate control in the settings menu MUST show the rate the project has after that.

#### Scenario: No rate becomes 30
- **WHEN** the project reports no positive frame rate and the user opens the cue list
- **THEN** the project frame rate is 30

#### Scenario: The menu shows that 30
- **WHEN** the user then opens the settings menu
- **THEN** the Framerate control shows 30

#### Scenario: An existing 25 stays
- **WHEN** the project frame rate is 25 and the user opens the cue list without choosing a rate
- **THEN** the project frame rate is still 25
