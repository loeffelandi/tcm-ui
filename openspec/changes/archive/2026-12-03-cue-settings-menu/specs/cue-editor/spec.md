# Spec Delta

## REMOVED Requirements

### Requirement: Cue list controls show icons
**Reason**: Alle auswählen and Auswahl aufheben no longer show a label, and Framerate and Syntax leave the toolbar for a settings menu.
**Migration**: The added requirements for icon-only controls, labeled controls, and the settings gear replace this one.

## ADDED Requirements

### Requirement: Icon-only cue list controls
Search, List, Side by side, Tabs, Select all, and Clear selection MUST each show a line icon and no label. Hovering a control MUST show that English name. An idle icon MUST be `#F5F5F0`. The icon of an armed control MUST be `#0A0A0A`.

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
- **THEN** its icon is `#0A0A0A` on the accent fill

### Requirement: Labeled cue list controls
Selected executor, Live, and Rename MUST each show a line icon and MUST keep that English label. An idle icon MUST be `#F5F5F0`.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open
- **THEN** the live control shows an icon and the label Live

### Requirement: A settings gear opens Framerate and Syntax
The toolbar MUST show a settings gear and MUST NOT show Framerate or Syntax. The gear MUST show no label. Hovering it MUST show Settings. Opening it MUST show a menu that contains Framerate and Syntax. Choosing either value MUST keep the behavior those controls have today. Closing the menu without a choice MUST NOT change the frame rate or the syntax.

#### Scenario: Settings opens on the gear
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Framerate and Syntax, and the toolbar shows neither

#### Scenario: Syntax stays put until chosen
- **WHEN** the user opens the settings menu and closes it without a choice
- **THEN** the project syntax is unchanged
