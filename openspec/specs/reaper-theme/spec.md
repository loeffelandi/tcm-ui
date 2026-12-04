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

### Requirement: The track panel shows color and mode
When the loaded theme file can be written, the track panel MUST show a color button and a mode button. The theme's other controls MUST stay. The selected theme MUST stay the same theme.

#### Scenario: A writable theme gains the two buttons
- **WHEN** the loaded theme file can be written and TCM starts
- **THEN** the track panel shows a color button and a mode button, and the theme's other controls stay

#### Scenario: The selected theme does not change
- **WHEN** TCM adds the two buttons
- **THEN** REAPER's selected theme is the same theme as before

### Requirement: The color button sets the selected track
The color button MUST open the color picker for the selected track. A selected folder MUST set the executor color. A selected child MUST set that child's color. A track outside a folder MUST set its own color.

#### Scenario: The folder button sets the executor color
- **WHEN** the selected track is the Main folder and the user uses the color button to set blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

#### Scenario: The child button sets that child
- **WHEN** the selected track is Drums under Main and the user uses the color button to set red
- **THEN** the Drums track color is red, the Main folder color is unchanged, and every marker name stays unchanged

### Requirement: The mode button toggles the executor
The mode button MUST toggle the selected track's executor between status and bump. A selected child MUST toggle its folder. The folder name MUST stay the executor name.

#### Scenario: Drums toggles Main from the track panel
- **WHEN** the selected track is Drums under Main and the user uses the mode button
- **THEN** Main is bump and the folder name is still Main

### Requirement: An unwritable theme is left alone
A theme file that cannot be written MUST stay unchanged. The selected theme MUST stay unchanged. The track panel MUST NOT show the color button or the mode button in that case.

#### Scenario: The factory theme is not edited
- **WHEN** the loaded theme file cannot be written and TCM starts
- **THEN** that file is unchanged, the selected theme is unchanged, and the track panel does not show the color button or the mode button

### Requirement: Another theme gets the same buttons
Loading another theme whose file can be written MUST show the color button and the mode button on that theme. The previous theme's other controls MUST NOT be copied onto it.

#### Scenario: A second theme keeps its own look
- **WHEN** the user loads a different writable theme
- **THEN** that theme's track panel shows the color button and the mode button, and its other controls stay its own

### Requirement: The buttons can be removed
Removing the TCM buttons MUST take the color button and the mode button off the track panel. The theme's other controls MUST stay.

#### Scenario: Removal leaves the theme
- **WHEN** TCM removes the buttons it added
- **THEN** the color button and the mode button are gone and the theme's other controls stay

### Requirement: Install does not patch the theme
The install MUST NOT change the loaded theme file and MUST NOT select a theme.

#### Scenario: Install leaves the theme file
- **WHEN** the user runs the install
- **THEN** the loaded theme file is unchanged and the selected theme is unchanged
