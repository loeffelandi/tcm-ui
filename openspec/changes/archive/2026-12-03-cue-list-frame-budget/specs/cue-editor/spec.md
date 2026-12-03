# Spec Delta

## ADDED Requirements

### Requirement: The cue list stays responsive with large shows
With 1000 cues and 40 executors, the cue list MUST stay interactive. Scrolling, live follow, and a row edit MUST NOT become slower as the number of cues outside the viewport grows. A frame MUST do the same order of work as a frame in a 40-cue project, plus the visible rows.

#### Scenario: Scrolling a large show
- **WHEN** the project has 1000 cues and 40 executors and the user scrolls the list
- **THEN** rows follow without a visible stall and the sticky header stays in place

#### Scenario: Live follow in a large show
- **WHEN** live mode is on and the marked cue changes
- **THEN** the list scrolls that cue into view on that frame

#### Scenario: Editing a row in a large show
- **WHEN** the user edits a cue field with 1000 cues loaded
- **THEN** the row shows the new value on the next frame without a whole-list pause

#### Scenario: A repeated cue number
- **WHEN** the list draws the Cue column for many rows
- **THEN** the warning for a repeated number appears with the row and does not lag behind the list
