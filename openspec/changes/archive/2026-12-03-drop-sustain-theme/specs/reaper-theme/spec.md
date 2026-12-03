# Spec Delta

## ADDED Requirements

### Requirement: The install does not select a theme
The install MUST NOT copy a theme into REAPER and MUST NOT select a theme. Arrange, mixer, and transport MUST stay on the theme that was already loaded.

#### Scenario: Install leaves the selected theme
- **WHEN** the user runs the install
- **THEN** REAPER's selected theme is unchanged

## REMOVED Requirements

### Requirement: The palette is the Sustain site palette
**Reason**: TCM-UI no longer ships a theme.
**Migration**: Use the theme loaded in REAPER. TCM windows read that theme.

### Requirement: The theme colors the whole REAPER surface
**Reason**: TCM-UI no longer ships a theme.
**Migration**: Arrange, mixer, and the other REAPER views keep the theme the user loaded.

### Requirement: Stored colors stay
**Reason**: This described the shipped theme's treatment of uncolored tracks and markers.
**Migration**: REAPER keeps stored track, item, and marker colors under the loaded theme.

### Requirement: Uncolored tracks alternate
**Reason**: This described the shipped theme.
**Migration**: Track striping comes from the loaded theme.

### Requirement: The accent marks selection and playback
**Reason**: This described the shipped theme's accent.
**Migration**: Selection and the play cursor come from the loaded theme.

### Requirement: Record arm is not the accent
**Reason**: This described the shipped theme's record-arm color.
**Migration**: Record arm comes from the loaded theme.

### Requirement: Peaks and grid stay readable
**Reason**: This described the shipped theme.
**Migration**: Peaks and grid lines come from the loaded theme.

### Requirement: Envelopes stay distinct
**Reason**: This described the shipped theme.
**Migration**: Envelope colors come from the loaded theme.

### Requirement: Meters stay green, yellow, and red
**Reason**: This described the shipped theme.
**Migration**: Meter colors come from the loaded theme.

### Requirement: Theme text is DM Sans
**Reason**: TCM-UI no longer ships a theme font. TCM windows already use the system UI font.
**Migration**: REAPER text uses the font of the loaded theme.

### Requirement: One theme changes the surface together
**Reason**: The install no longer selects a theme.
**Migration**: The user selects a theme in REAPER.

### Requirement: The toolbar and transport use line icons
**Reason**: Those icons belonged to the shipped theme.
**Migration**: Toolbar and transport icons come from the loaded theme.

## MODIFIED Requirements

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
