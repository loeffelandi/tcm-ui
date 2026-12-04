# Spec Delta

## ADDED Requirements

### Requirement: Opening the cue window docks it at the bottom
The cue window is one window, and its placement belongs to that window. Each time that window opens, the first frame that draws MUST dock it in the lowest docker whose position is the bottom and MUST leave the arrange view open. A placement saved by an earlier open MUST NOT keep the window out of that docker. A later frame of the same open MUST NOT move the window, so a move or an undock during that open stays until the window is opened again. Reading docker positions MUST NOT write a cue, a marker, the play position, or an undo step. The user sees no message.

#### Scenario: Open docks at the bottom
- **WHEN** the user opens the cue window and one docker is at the bottom
- **THEN** the window is docked in that docker, the arrange view is still open, and no cue, marker, play position, or undo step changes

#### Scenario: The bottom docker is not the first docker
- **WHEN** the docker at the bottom is not the first docker and the user opens the cue window
- **THEN** the window docks in the docker that is at the bottom

#### Scenario: Two dockers report the bottom
- **WHEN** more than one docker reports the bottom and the user opens the cue window
- **THEN** the window docks in the lowest of those dockers

#### Scenario: A saved placement does not keep the window away
- **WHEN** the window was last left in another docker or undocked and the user opens it again
- **THEN** the window docks in the bottom docker

#### Scenario: A later frame leaves a move in place
- **WHEN** the cue window has stayed open past its first drawn frame and the user moves or undocks it
- **THEN** that frame does not move it back to the bottom docker

#### Scenario: An empty project still docks
- **WHEN** the shown project has no cues and the user opens the cue window
- **THEN** the window docks in the bottom docker and no undo step is added

#### Scenario: Another project tab is open
- **WHEN** another project tab is open and the user opens the cue window
- **THEN** the window docks in the bottom docker and the other project is unchanged

### Requirement: A missing bottom docker uses the first docker
When no docker reports the bottom, or the host cannot report positions, the window MUST dock in the first docker and still open. A position reported as unknown MUST NOT count as the bottom. The user sees no message.

#### Scenario: No docker is at the bottom
- **WHEN** every reported position is something other than the bottom and the user opens the cue window
- **THEN** the window docks in the first docker and the user sees no message

#### Scenario: The host cannot report positions
- **WHEN** the host cannot report docker positions and the user opens the cue window
- **THEN** the window docks in the first docker and the user sees no message

#### Scenario: An unknown position is not the bottom
- **WHEN** one docker reports an unknown position, another reports the bottom, and the user opens the cue window
- **THEN** the window docks in the docker that reports the bottom

### Requirement: The cue window takes focus once when it opens
Opening the cue window MUST give that window keyboard focus once, including when its docker is already showing another tab. A later frame of the same open MUST NOT take focus again. After that open, a click in the arrange view MUST leave focus there. When focus cannot be requested, the window MUST still open and the user sees no message.

#### Scenario: Open focuses the cue window
- **WHEN** the user opens the cue window
- **THEN** the cue window has keyboard focus and the user sees no message

#### Scenario: The docker already shows another tab
- **WHEN** the docker the window opens in is showing another tab and the user opens the cue window
- **THEN** the cue window's tab is selected and the cue window has keyboard focus

#### Scenario: A later frame does not take focus
- **WHEN** the cue window has stayed open past its first frame
- **THEN** that frame does not give the cue window keyboard focus

#### Scenario: A click in the arrange view keeps focus
- **WHEN** the cue window is open and the user clicks the arrange view
- **THEN** focus stays in the arrange view

#### Scenario: Focus cannot be requested
- **WHEN** the host cannot give the window keyboard focus and the user opens it
- **THEN** the window still opens and the user sees no message
