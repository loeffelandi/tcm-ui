# Spec Delta

## MODIFIED Requirements

### Requirement: Cue list controls show icons
The controls Suche, Gewählter Executor, Liste, Nebeneinander, Tabs, Live, Alle auswählen, Auswahl aufheben, and Umbenennen MUST each show a line icon and MUST keep that German label. An idle icon MUST use the loaded theme's text color. An armed control's icon MUST use the loaded theme's selected-list text color, drawn on the loaded theme's selected-list fill.

#### Scenario: The layout control keeps its label
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and the label Nebeneinander

#### Scenario: The armed layout icon is dark
- **WHEN** the Sustain theme is loaded and Nebeneinander is the selected layout
- **THEN** its icon is `#0A0A0A` on `#6CBB89`

#### Scenario: An idle icon follows the theme text
- **WHEN** the loaded theme's text color is not `#F5F5F0` and the cue list is open
- **THEN** an idle icon uses that text color and is not `#F5F5F0`

#### Scenario: Live keeps its label
- **WHEN** the cue list is open
- **THEN** the live control shows an icon and the label Live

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
- **WHEN** the Sustain theme is loaded and live mode shows a fade bar
- **THEN** the bar is `#6CBB89`

#### Scenario: Another theme does not force the bar to green
- **WHEN** live mode shows a fade bar and the loaded theme's play cursor is not `#6CBB89`
- **THEN** the bar uses that play-cursor color and is not `#6CBB89`

## ADDED Requirements

### Requirement: A search match uses the theme selection color
A search match in the cue list MUST be drawn in the loaded theme's selected-list color.

#### Scenario: Sustain draws the match in the accent
- **WHEN** the Sustain theme is loaded and a search match is shown
- **THEN** the match is `#6CBB89`

#### Scenario: Another theme does not force the hover green
- **WHEN** a search match is shown and the loaded theme's selected-list color is not `#7DD49B`
- **THEN** the match is that selected-list color and is not `#7DD49B`

### Requirement: Theme chrome does not replace a cue color
A stored cue color and a stored executor color MUST stay those colors when the loaded REAPER theme changes. A cue with no color of its own MUST keep showing the executor color.

#### Scenario: A red cue stays red
- **WHEN** a cue shows red and the loaded theme is not the Sustain theme
- **THEN** the cue still shows red
