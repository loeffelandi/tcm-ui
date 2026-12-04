# Spec Delta

## ADDED Requirements

### Requirement: Cue table headers stay while the table scrolls
While a cue table scrolls vertically, its column header row MUST stay visible at the top of that table. Activating the delta heading MUST still switch the delta mode. Each layout's table MUST keep its own header. The system MUST NOT freeze a column horizontally. The executor heading above a table and the toolbar MUST stay outside that table's scroll.

#### Scenario: Headers remain after a long scroll
- **WHEN** the cue list shows many rows and the user scrolls the table so later cues are in view
- **THEN** the column headings stay visible at the top of that table

#### Scenario: Delta still switches while frozen
- **WHEN** the header row is frozen and the user activates the delta heading
- **THEN** the heading switches between Δ prev and Δ next

#### Scenario: Side by side keeps one header per table
- **WHEN** the layout is Side by side and one column table scrolls
- **THEN** that table's headings stay at its top, and the other tables keep their own headings
