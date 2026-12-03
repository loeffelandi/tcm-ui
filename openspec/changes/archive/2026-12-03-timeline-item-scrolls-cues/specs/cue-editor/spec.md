# Spec Delta

## MODIFIED Requirements

### Requirement: Live mode keeps the marked cue in view
While live mode is on and a cue is marked, the list MUST keep that cue visible. Selecting one cue item in the arrange view MUST show that cue instead until the marked cue changes.

#### Scenario: The marked cue moves on
- **WHEN** live mode is on and the marked cue changes to a cue that was outside the visible part of the list
- **THEN** that cue is shown

#### Scenario: A clicked item holds until the mark moves
- **WHEN** live mode is on, a cue is marked, and the user selects a different cue item in the arrange view
- **THEN** the list shows the selected cue, and it shows the marked cue again when that mark changes

## ADDED Requirements

### Requirement: A selected arrange cue item is shown
Selecting exactly one cue item in the arrange view MUST scroll that cue into view and MUST select that cue alone. Other selections in the list MUST be cleared. The cue's fields MUST stay unchanged.

#### Scenario: A click shows that cue
- **WHEN** the user selects one cue item in the arrange view and that cue is outside the visible part of the list
- **THEN** the list shows that cue and that cue is the only selected cue

#### Scenario: The fields stay
- **WHEN** the user selects one cue item in the arrange view
- **THEN** that cue's fields are unchanged

### Requirement: A non-cue item leaves the list
Selecting an arrange item that is not a cue MUST NOT scroll the list and MUST NOT change which cues are selected.

#### Scenario: A video item stays put
- **WHEN** a cue is selected in the list and the user selects an arrange item that is not a cue
- **THEN** the list stays at its scroll position and that cue stays selected

### Requirement: Several cue items leave the list
Selecting more than one cue item MUST NOT scroll the list and MUST NOT change which cues are selected.

#### Scenario: Two cue items stay put
- **WHEN** one cue is selected in the list and the user selects two cue items in the arrange view
- **THEN** the list stays at its scroll position and the original cue stays selected

### Requirement: A hidden cue is not revealed
When search or the executor or track filter hides the selected cue item, the list MUST NOT scroll to it and MUST NOT clear the search or the filter.

#### Scenario: A filtered cue stays hidden
- **WHEN** the search hides a cue and the user selects that cue's item in the arrange view
- **THEN** the list does not show that cue and the search text stays

### Requirement: Each layout shows the selected cue
The list layout MUST scroll its table to the selected cue item. Side by side MUST scroll the column that contains that cue. Tabs MUST show that cue's executor tab and scroll that table.

#### Scenario: Tabs opens the executor
- **WHEN** the layout is tabs, another executor's tab is shown, and the user selects one cue item of a different executor
- **THEN** that executor's tab is shown and that cue is in view

#### Scenario: Side by side scrolls one column
- **WHEN** the layout is side by side and the user selects one cue item in one column
- **THEN** that column shows the cue

### Requirement: An arrange click does not move playback
Selecting a cue item MUST NOT move the play position and MUST NOT rewrite a marker name or a marker id.

#### Scenario: Playback stays
- **WHEN** playback is at 8 seconds and the user selects a cue item at 30 seconds
- **THEN** playback stays at 8 seconds and that marker name and id stay unchanged
