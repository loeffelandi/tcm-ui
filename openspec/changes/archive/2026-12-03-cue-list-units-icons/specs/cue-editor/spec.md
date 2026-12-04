# Spec Delta

## MODIFIED Requirements

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay. The Zeit heading MUST read `Zeit (s)` and the Delta heading MUST read `Delta (s)`. The unit is seconds. The other headings MUST stay Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Zeit (s) is in the time column, Delta (s) is in the next column, Executor is in the executor column, and Befehl is in the command column

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include Delta directly after Zeit. The one-table layout MUST keep the columns Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay. The Zeit and Delta headings MUST read `Zeit (s)` and `Delta (s)` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Zeit (s), Delta (s), Executor, Cue, Name, Befehl, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the heading Delta (s) is the column immediately after Zeit (s)
