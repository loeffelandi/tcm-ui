# installer Specification

## Purpose

Installing the extension into a REAPER resource folder: which actions are registered, how the global startup action is handled, and what the install reports when it cannot finish.

## Requirements

### Requirement: The install reports the startup action
The install output MUST name the global startup action it replaced and the action it set. When REAPER exposes the previous action, the output MUST name that action and its command id. When it does not, the output MUST say that the previous action is unknown. The output MUST state how to restore the previous action or clear the startup action. The same lines MUST be written to `Scripts/TCM-UI/install-report.txt`.

#### Scenario: The previous action is readable
- **WHEN** the global startup action is set and the install replaces it
- **THEN** the output names the previous action, its command id, the new cue-list action, and the restore step

#### Scenario: The previous action is not readable
- **WHEN** REAPER does not expose the previous startup action
- **THEN** the output says the previous action is unknown and still names the restore path

### Requirement: The install registers the current actions
The install MUST register the cue list, the new-cue action, the track-color action, the executor-mode action, and the arrange helper. When it sets the global startup action, that action MUST be the cue list.

#### Scenario: The executor mode action is registered
- **WHEN** the install finishes and sets the startup action
- **THEN** the executor-mode action is registered and the startup action is the cue list

#### Scenario: The arrange helper is registered
- **WHEN** the install finishes
- **THEN** the arrange helper action is registered beside the cue list and is runnable from the REAPER action list

### Requirement: The install can keep the startup action
When `TCM_SKIP_STARTUP=1` is set, the install MUST NOT change the global startup action. It MUST still register the actions and MUST say that the startup action was left alone.

#### Scenario: The user keeps the startup action
- **WHEN** the install runs with `TCM_SKIP_STARTUP=1`
- **THEN** the global startup action is unchanged, the actions are registered, and the output says so

### Requirement: A missing checkout is reported
A generated loader MUST check that its source file exists. When the source is missing, the loader MUST show a readable message that names the expected path and says to run `scripts/install.sh` again.

#### Scenario: The checkout moved
- **WHEN** REAPER runs a loader whose checkout no longer exists
- **THEN** a message names the missing path and asks for a reinstall instead of failing silently

### Requirement: A failed launch is reported
When the installer launches REAPER to finish the setup and the launch fails or the report does not appear, the install MUST print the captured REAPER output and the report path.

#### Scenario: The setup did not finish
- **WHEN** REAPER exits with a failure or writes no report
- **THEN** the install prints the captured output and the report path

### Requirement: A started REAPER is left running
When REAPER is not already running and the setup report appears, the install MUST leave REAPER running and MUST NOT wait for REAPER to exit.

#### Scenario: The install started REAPER
- **WHEN** REAPER is not running, the install starts it, and the report appears
- **THEN** the install finishes while REAPER is still running
