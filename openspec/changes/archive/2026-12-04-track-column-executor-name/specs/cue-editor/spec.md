# Spec Delta

## MODIFIED Requirements

### Requirement: Executor headers show the executor color
Side by side and Tabs MUST show a Track column. A cue on a child track MUST name only that child track and MUST NOT include the executor name. A cue on the executor track MUST name that executor. The cell MUST use only the track color. Showing the name MUST NOT write a marker or add an undo step. Each executor header MUST use that executor's color. In side by side the header MUST fill the column width. A tab MUST use its executor's color.

#### Scenario: Side by side fills the header
- **WHEN** the layout is side by side, an executor has a color, and a cue sits on a child track
- **THEN** that column's header is filled with the executor color across its width and the Track cell names the child track without the executor name

#### Scenario: A tab uses the executor color
- **WHEN** the layout is tabs, an executor has a color, and a cue sits on a child track
- **THEN** that tab uses the executor color and the Track cell names the child track without the executor name

#### Scenario: Tabs name the executor track
- **WHEN** the layout is tabs and a cue sits on the Drums track with no child track
- **THEN** the Track cell reads Drums

#### Scenario: Side by side names the executor track
- **WHEN** the layout is side by side and a cue sits on the Drums track with no child track
- **THEN** the Track cell reads Drums

#### Scenario: The executor track keeps its color
- **WHEN** the layout is tabs, a cue sits on Drums with no child track, and Drums has a color
- **THEN** the Track cell is filled with that color and the text reads Drums

#### Scenario: A child track stays unqualified
- **WHEN** the layout is tabs and a cue sits on Hats under Drums
- **THEN** the Track cell reads Hats and does not read Drums or a slash

#### Scenario: An executor with no name stays blank
- **WHEN** the layout is tabs and a cue has no executor name and no child track
- **THEN** the Track cell is blank and the user sees no message
