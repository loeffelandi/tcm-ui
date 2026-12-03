# Spec Delta

## MODIFIED Requirements

### Requirement: Live mode shows a running fade in Zeit
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST be full at the cue time and MUST show the remaining fraction of the fade after that. The bar MUST use the loaded theme's play-cursor color. The cue time MUST stay readable in that cell.

#### Scenario: The fade has just started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 10 seconds
- **THEN** the Zeit cell of that cue shows a full bar and the cue time

#### Scenario: Half of the fade remains
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** the Zeit cell shows a bar at half width and the cue time

#### Scenario: The fade has ended
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: The cue has not started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 9 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Sustain draws the bar in the accent
- **WHEN** the loaded theme's play cursor is `#6CBB89` and live mode shows a fade bar
- **THEN** the bar is `#6CBB89`

#### Scenario: Another theme does not force the bar to green
- **WHEN** live mode shows a fade bar and the loaded theme's play cursor is not `#6CBB89`
- **THEN** the bar uses that play-cursor color and is not `#6CBB89`

### Requirement: A search match uses the theme selection color
A search match in the cue list MUST be drawn in the loaded theme's selected-list color.

#### Scenario: Sustain draws the match in the accent
- **WHEN** the loaded theme's selected-list color is `#6CBB89` and a search match is shown
- **THEN** the match is `#6CBB89`

#### Scenario: Another theme does not force the hover green
- **WHEN** a search match is shown and the loaded theme's selected-list color is not `#7DD49B`
- **THEN** the match is that selected-list color and is not `#7DD49B`

### Requirement: Theme chrome does not replace a cue color
A stored cue color and a stored executor color MUST stay those colors when the loaded REAPER theme changes. A cue with no color of its own MUST keep showing the executor color.

#### Scenario: A red cue stays red
- **WHEN** a cue shows red and the loaded theme changes
- **THEN** the cue still shows red

### Requirement: Icon-only cue list controls
Search, List, Side by side, Tabs, Select all, and Clear selection MUST each show a line icon and no label. Hovering a control MUST show that English name. An idle icon MUST use the loaded theme's text color. The icon of an armed control MUST use the loaded theme's selection text on the selected-list fill.

#### Scenario: The layout control is an icon
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and no label, and hovering it shows Side by side

#### Scenario: Select all is an icon
- **WHEN** the cue list is open
- **THEN** Select all shows an icon and no label, and hovering it shows Select all

#### Scenario: Clear selection is an icon
- **WHEN** the cue list is open
- **THEN** Clear selection shows an icon and no label, and hovering it shows Clear selection

#### Scenario: The armed layout icon is dark
- **WHEN** Side by side is the selected layout
- **THEN** its icon uses the loaded theme's selection text on the selected-list fill

### Requirement: Labeled cue list controls
Selected executor, Live, and Rename MUST each show a line icon and MUST keep that English label. An idle icon MUST use the loaded theme's text color.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open
- **THEN** the live control shows an icon and the label Live
