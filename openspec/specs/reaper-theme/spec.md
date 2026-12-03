# reaper-theme Specification

## Purpose

Colors and type for the whole REAPER surface from the Sustain site, so arrange, mixer, editors, and the TCM windows belong to one theme.

## Requirements

### Requirement: TCM windows follow the loaded theme
A TCM window MUST paint its background, text, muted text, edit wells, borders, buttons, tabs, marked row, and selected control from the loaded REAPER theme. Painting a TCM window MUST leave the arrange view unchanged.

#### Scenario: Sustain still matches its palette
- **WHEN** the loaded theme's list background is `#0A0A0A`, its text is `#F5F5F0`, and its selected control is `#6CBB89` with `#0A0A0A` text, and the cue list is open
- **THEN** the cue list shows that background, that text, and that selected control

#### Scenario: Another theme is not forced to black
- **WHEN** the loaded theme's list background is not `#0A0A0A` and the cue list is open
- **THEN** the cue list background is that list background and is not `#0A0A0A`

#### Scenario: The cue list does not restyle the arrange view
- **WHEN** the cue list is open
- **THEN** the arrange view keeps the theme that was already active

### Requirement: TCM window text is the system UI font
Text in a TCM window MUST use the system UI font. A TCM window MUST NOT load DM Sans.

#### Scenario: The cue list is not DM Sans
- **WHEN** the cue list is open
- **THEN** its text is the system UI font and the window does not load DM Sans

### Requirement: The install does not select a theme
The install MUST NOT copy a theme into REAPER and MUST NOT select a theme. Arrange, mixer, and transport MUST stay on the theme that was already loaded.

#### Scenario: Install leaves the selected theme
- **WHEN** the user runs the install
- **THEN** REAPER's selected theme is unchanged
