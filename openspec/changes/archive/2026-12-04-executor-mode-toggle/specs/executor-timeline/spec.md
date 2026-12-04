# Spec Delta

## ADDED Requirements

### Requirement: The toolbar opens the executor configuration
The cue window toolbar MUST show an `ExecConfig` button after the nudge buttons. The button MUST open a modal dialog that lists every executor of the project with its name, its mode, and its color. A project without an executor MUST show an empty-state sentence instead of an empty list.

#### Scenario: The dialog lists the executors
- **WHEN** the project has executors `Main`, `testy`, and `mc` and the user presses `ExecConfig`
- **THEN** a modal dialog lists those three names with their mode and color

#### Scenario: No executors
- **WHEN** the project has no executor and the user presses `ExecConfig`
- **THEN** the dialog says that the project has no executor

### Requirement: The dialog sets an executor's mode
Choosing `status` or `bump` for an executor in the dialog MUST set that executor's mode and MUST mark the chosen one. The change MUST be exactly one undo step named `TCM Mode`, and undo MUST NOT change any other executor.

#### Scenario: Status becomes bump
- **WHEN** the user chooses `bump` for Main in the dialog
- **THEN** Main is bump, its cue items shorten, and its track icon becomes a bolt

#### Scenario: Undo restores status
- **WHEN** the user chooses `bump` for Main and then undoes once
- **THEN** Main is status again and every other executor keeps its mode

### Requirement: The dialog sets an executor's color
Choosing a color for an executor in the dialog MUST set that executor's color. The change MUST be one undo step and MUST NOT change any marker name or any other executor.

#### Scenario: The executor turns blue
- **WHEN** the user picks blue for Main in the dialog
- **THEN** the Main folder track is blue, its marker names are unchanged, and undo restores the previous color
