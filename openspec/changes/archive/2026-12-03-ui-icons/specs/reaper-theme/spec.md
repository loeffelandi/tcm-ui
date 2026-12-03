# Spec Delta

## ADDED Requirements

### Requirement: The toolbar and transport use line icons
While the theme is active, New, Open, Save, Project settings, Undo, and Redo on the main toolbar, and Play, Stop, Pause, Record, Repeat, Go to start, and Go to end on the transport, MUST be line icons. An idle icon MUST be `#F5F5F0`. An on icon MUST be `#6CBB89`. Hover on an icon MUST be `#7DD49B`. The record-on icon MUST be `#C4453C` and MUST NOT be `#6CBB89`. The toolbar background and the transport background MUST be `#0A0A0A`.

#### Scenario: Save is an icon
- **WHEN** the theme is active
- **THEN** the main toolbar Save control is a line icon and not a text button

#### Scenario: Play is an icon
- **WHEN** the theme is active
- **THEN** the transport Play control is a line icon

#### Scenario: Record on is red
- **WHEN** the theme is active and transport record is on
- **THEN** that icon is `#C4453C`

#### Scenario: The toolbar background is dark
- **WHEN** the theme is active
- **THEN** the toolbar background is `#0A0A0A`
