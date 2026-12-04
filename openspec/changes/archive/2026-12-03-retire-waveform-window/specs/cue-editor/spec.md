# Spec Delta

## MODIFIED Requirements

### Requirement: The cue list shows the cue fields
The system MUST show one row per cue item with the time, the executor folder name, the cue number, the cue name, the command, the fade, and the delay. The sub-track name MUST NOT appear as the executor.

#### Scenario: Hero under Main
- **WHEN** a cue item on the "Marker" sub-track of "Main" has the cue name "Hero" and the user opens the cue list
- **THEN** that row shows the executor "Main" and the cue name "Hero"

## REMOVED Requirements

### Requirement: The waveform window stays parked
**Reason**: The waveform window is not part of the product, so there is no parked script to keep free of the cue list.
**Migration**: The cue list is a separate window. Nothing in the product opens a waveform window.
