# Spec Delta

## MODIFIED Requirements

### Requirement: The project chooses a marker syntax
The cue list MUST NOT show a Syntax control. The project owns one syntax choice. A project with no stored choice MUST be grandMA2. Opening the cue list or the settings menu MUST NOT change that choice, MUST NOT rewrite a marker, and MUST add no undo step. A missing choice is not an error and the user sees no message. Another project's choice MUST stay unchanged.

#### Scenario: A new project is grandMA2
- **WHEN** the project has no stored syntax and the user opens the cue list
- **THEN** the settings menu does not show Syntax, every marker name is unchanged, and the user sees no message

#### Scenario: A new marker uses grandMA2
- **WHEN** the project has no stored syntax and a cue for the executor Lights is written with no number, name, command, fade, or delay
- **THEN** the marker name is `{Lights}`

#### Scenario: The choice survives reopening
- **WHEN** the project stores grandMA3 and the user opens the cue list again
- **THEN** the settings menu does not show Syntax and every marker name is unchanged

#### Scenario: A stored grandMA3 choice still writes grandMA3
- **WHEN** the project stores grandMA3 and a cue for the executor Lights is written with cue number 5, cue name Chorus, fade 2, and delay 0.5
- **THEN** the marker name is `5 Chorus {Lights} 2/0.5`

#### Scenario: Another project is left alone
- **WHEN** the window shows one project, another project tab is active, and the user opens the settings menu
- **THEN** neither project's syntax choice changes and no marker is rewritten
