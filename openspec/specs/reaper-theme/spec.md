# reaper-theme Specification

## Purpose

Colors and type for the whole REAPER surface from the Sustain site, so arrange, mixer, editors, and the TCM windows belong to one theme.

## Requirements

### Requirement: The palette is the Sustain site palette
The theme MUST use background `#0A0A0A`, raised surface `#1A1A1A`, alternate surface `#2A2A2A`, well `#111111`, text `#F5F5F0`, muted text `#888888`, accent `#6CBB89`, accent hover `#7DD49B`, accent dim `#4A9A6A`, and a white hairline at 7% opacity.

#### Scenario: Background and accent
- **WHEN** the theme is active
- **THEN** the theme background is `#0A0A0A` and the accent is `#6CBB89`

### Requirement: The theme colors the whole REAPER surface
While the theme is active, the arrange view, track panels, mixer, transport, toolbars, timeline, marker lane, region lane, media items, MIDI editor, routing view, docks, tabs, and REAPER lists and dialogs MUST use the palette. Native macOS menus and native file dialogs MUST stay system-drawn.

#### Scenario: Arrange and mixer match
- **WHEN** the theme is active
- **THEN** the arrange background and the mixer background are `#0A0A0A`

#### Scenario: A REAPER list uses the palette
- **WHEN** the theme is active and a REAPER list window is open
- **THEN** that window background is `#0A0A0A` and its text is `#F5F5F0`

#### Scenario: The macOS menu stays native
- **WHEN** the theme is active
- **THEN** the macOS menu bar is not drawn in the theme palette

### Requirement: Stored colors stay
A track, item, or marker color stored in the project MUST stay that color. A track, item, or marker with no stored color MUST use the neutral palette.

#### Scenario: An uncolored track is neutral
- **WHEN** a track has no stored color and the theme is active
- **THEN** that track uses a neutral background and `#F5F5F0` text

#### Scenario: A stored marker color stays
- **WHEN** a marker has a stored color and the theme is active
- **THEN** that marker keeps its stored color

### Requirement: Uncolored tracks alternate
Adjacent uncolored tracks MUST alternate between `#0A0A0A` and `#1A1A1A`.

#### Scenario: Two uncolored tracks
- **WHEN** two adjacent tracks have no stored color and the theme is active
- **THEN** one track is `#0A0A0A` and the other is `#1A1A1A`

### Requirement: The accent marks selection and playback
A selected track, a selected item, a selected list row, an armed toolbar control, and the play cursor MUST use `#6CBB89`. Hover on a toolbar control MUST use `#7DD49B`. Text on an accent fill MUST be `#0A0A0A`. The edit cursor MUST be `#F5F5F0`.

#### Scenario: The play cursor is green
- **WHEN** the theme is active
- **THEN** the play cursor is `#6CBB89` and the edit cursor is `#F5F5F0`

#### Scenario: A selected row is green with dark text
- **WHEN** a list row is selected and the theme is active
- **THEN** the row fill is `#6CBB89` and the row text is `#0A0A0A`

### Requirement: Record arm is not the accent
A record-armed control MUST use `#C4453C` and MUST NOT use `#6CBB89`.

#### Scenario: Record arm is red
- **WHEN** a track is record-armed and the theme is active
- **THEN** the record-arm control is `#C4453C`

### Requirement: Peaks and grid stay readable
Peaks on an uncolored item MUST be `#F5F5F0`. Grid lines and lane dividers MUST be `#2A2A2A` or the white hairline, and MUST be quieter than the text `#F5F5F0`.

#### Scenario: Peaks on an uncolored item
- **WHEN** an item has no stored color and the theme is active
- **THEN** its peaks are `#F5F5F0`

### Requirement: Envelopes stay distinct
Envelope lines shown together MUST be distinguishable from each other and MUST NOT all be `#6CBB89`.

#### Scenario: Two envelopes differ
- **WHEN** one track shows two envelopes and the theme is active
- **THEN** the two envelope lines are different colors

### Requirement: Meters stay green, yellow, and red
The meter scale MUST stay green, then yellow, then red. The theme MUST NOT paint that scale with the accent `#6CBB89`. The low range is green, the middle range is yellow, and the high range and the clip indication are red.

#### Scenario: The low range is green
- **WHEN** a meter shows a low level and the theme is active
- **THEN** that range is green and is not `#6CBB89`

#### Scenario: The high range is yellow then red
- **WHEN** a meter shows a high level and the theme is active
- **THEN** the middle range is yellow and the top range is red

### Requirement: Theme text is DM Sans
Text drawn for the themed REAPER surface MUST use DM Sans. Track names, item labels, toolbar labels, and list text MUST NOT use Bebas Neue.

#### Scenario: A track name uses DM Sans
- **WHEN** the theme is active
- **THEN** the track name is drawn in DM Sans

#### Scenario: Item labels are not Bebas Neue
- **WHEN** the theme is active
- **THEN** item labels are not drawn in Bebas Neue

### Requirement: TCM windows use the same palette
A TCM window MUST use background `#0A0A0A`, text `#F5F5F0`, muted text `#888888`, and accent `#6CBB89`, and MUST draw its text in DM Sans. Coloring a TCM window without the REAPER theme MUST leave the arrange view unchanged.

#### Scenario: The cue list matches the theme
- **WHEN** the theme is active and the TCM cue list is open
- **THEN** the cue list background is `#0A0A0A`, its text is `#F5F5F0`, and its accent is `#6CBB89`

#### Scenario: The cue list alone is not the theme
- **WHEN** a TCM window uses the palette and this theme is not selected
- **THEN** the arrange view keeps the theme that was already active

### Requirement: One theme changes the surface together
Selecting this theme MUST apply the palette to the arrange view, the mixer, and the transport together.

#### Scenario: The theme is selected
- **WHEN** the user selects this theme
- **THEN** the arrange background, the mixer background, and the transport use the palette
