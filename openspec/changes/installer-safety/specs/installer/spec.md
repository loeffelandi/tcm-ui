# Spec Delta

## Purpose

Installing the extension into a REAPER resource folder: which actions are registered, how the global startup action is handled, and what the install reports when it cannot finish.

## ADDED Requirements

### Requirement: The install reports the startup action
The install MUST print the global startup action before and after it changes it. When REAPER exposes the previous action, the print MUST name it. When it does not, the print MUST say that the previous action is unknown. The print MUST state how to restore the previous action or clear the startup action. The same lines MUST be written to `Scripts/TCM-UI/install-report.txt`.

#### Scenario: The previous action is readable
- **WHEN** the global startup action is set and the install replaces it
- **THEN** the output names the previous action, the new action, and the restore step

#### Scenario: The previous action is not readable
- **WHEN** REAPER does not expose the previous startup action
- **THEN** the output says the previous action is unknown and still names the restore path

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
