# Spec Delta

## ADDED Requirements

### Requirement: The Executor cell opens one color menu
Clicking an Executor cell MUST open one menu. That menu MUST contain one control for the executor color and MUST NOT contain a separate control for each cue of that executor. Setting the executor control MUST set the folder track color and MUST NOT rewrite a marker name.

#### Scenario: A hundred cues share one executor control
- **WHEN** Main has one hundred cues and the user opens the Executor menu of one of them
- **THEN** the menu contains one control for Main

#### Scenario: The executor control sets the folder
- **WHEN** the user sets the Main control in that menu to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

#### Scenario: A cue on the executor track has one control
- **WHEN** a cue sits on the Main track and the user opens its Executor menu
- **THEN** the menu contains the Main control and no child-track control

### Requirement: The menu sets the child track color
When the cue sits on a child track, the same menu MUST contain one control for that track's color. Setting it MUST change that track's color and MUST leave every marker name and every marker color unchanged. Two cues on the same child track MUST share that one control.

#### Scenario: Main and Drums are both in the menu
- **WHEN** a cue sits on Drums under Main and the user opens its Executor menu
- **THEN** the menu contains one control for Main and one control for Drums

#### Scenario: The track control does not touch markers
- **WHEN** the user sets the Drums control to red
- **THEN** the Drums track color is red and every marker name and marker color stays unchanged

#### Scenario: Two cues on Drums share the track control
- **WHEN** two cues sit on Drums under Main and the user opens either Executor menu
- **THEN** the menu contains one Drums control
