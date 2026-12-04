# Spec Delta

## ADDED Requirements

### Requirement: Cue list controls show icons
The controls Suche, Gewählter Executor, Liste, Nebeneinander, Tabs, Live, Alle auswählen, Auswahl aufheben, and Umbenennen MUST each show a line icon and MUST keep that German label. An idle icon MUST be `#F5F5F0`. The icon of an armed control MUST be `#0A0A0A`.

#### Scenario: The layout control keeps its label
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and the label Nebeneinander

#### Scenario: The armed layout icon is dark
- **WHEN** Nebeneinander is the selected layout
- **THEN** its icon is `#0A0A0A` on the accent fill

#### Scenario: Live keeps its label
- **WHEN** the cue list is open
- **THEN** the live control shows an icon and the label Live
