# Spec Delta

## REMOVED Requirements

### Requirement: TCM windows use the same palette
**Reason**: A TCM window now follows the theme that is loaded, including a theme that is not Sustain.
**Migration**: Open the cue list under the loaded theme. The Sustain palette appears on that window only while the Sustain theme is selected.

## ADDED Requirements

### Requirement: TCM windows follow the loaded theme
A TCM window MUST paint its background, text, muted text, edit wells, borders, buttons, tabs, marked row, and selected control from the loaded REAPER theme. Painting a TCM window MUST leave the arrange view unchanged.

#### Scenario: Sustain still matches its palette
- **WHEN** the Sustain theme is loaded and the cue list is open
- **THEN** the cue list background is `#0A0A0A`, its text is `#F5F5F0`, and a selected control's fill is `#6CBB89` with `#0A0A0A` text

#### Scenario: Another theme is not forced to black
- **WHEN** the loaded theme's list background is not `#0A0A0A` and the cue list is open
- **THEN** the cue list background is that list background and is not `#0A0A0A`

#### Scenario: The cue list does not restyle the arrange view
- **WHEN** the cue list is open and the Sustain theme is not selected
- **THEN** the arrange view keeps the theme that was already active

### Requirement: TCM window text is the system UI font
Text in a TCM window MUST use the system UI font. A TCM window MUST NOT load DM Sans.

#### Scenario: The cue list is not DM Sans
- **WHEN** the cue list is open
- **THEN** its text is the system UI font and the window does not load DM Sans
