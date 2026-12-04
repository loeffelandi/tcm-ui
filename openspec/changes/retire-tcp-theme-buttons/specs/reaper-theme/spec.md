# Spec Delta

## ADDED Requirements

### Requirement: TCM leaves theme files alone
TCM MUST NOT modify any REAPER theme file at runtime, whether the file is writable or not. The track panel MUST NOT show a TCM color button or a TCM mode button.

#### Scenario: A writable theme stays unchanged
- **WHEN** TCM starts and the loaded theme file can be written
- **THEN** the theme file is unchanged and the track panel shows no TCM color button and no TCM mode button

#### Scenario: Mode and color stay reachable
- **WHEN** the operator sets an executor's mode or color
- **THEN** the cue window toolbar and the ExecConfig dialog offer both, and no theme file is written

## REMOVED Requirements

### Requirement: The track panel shows color and mode
**Reason**: The theme patch did not render; ADR 0013 supersedes ADR 0004 and retires the TCP buttons.
**Migration**: Use the cue window toolbar and the ExecConfig dialog for executor mode and color.

### Requirement: The color button sets the selected track
**Reason**: The TCP color button is retired with the theme patch (ADR 0013).
**Migration**: Set executor color through the ExecConfig dialog; track color through REAPER's own track color control.

### Requirement: The mode button toggles the executor
**Reason**: The TCP mode button is retired with the theme patch (ADR 0013).
**Migration**: Toggle executor mode through the cue window toolbar or the ExecConfig dialog; the selected-track action keeps working.

### Requirement: An unwritable theme is left alone
**Reason**: Subsumed by the new requirement that TCM never modifies any theme file, writable or not.
**Migration**: No operator action; the protection is now unconditional.

### Requirement: Another theme gets the same buttons
**Reason**: No theme is patched any more, so no theme gains buttons (ADR 0013).
**Migration**: Mode and color stay in the cue window regardless of the loaded theme.

### Requirement: The buttons can be removed
**Reason**: There are no TCM buttons to remove; theme files are never written.
**Migration**: No operator action.
