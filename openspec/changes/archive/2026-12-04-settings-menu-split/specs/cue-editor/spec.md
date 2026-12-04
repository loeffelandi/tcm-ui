# Spec Delta

## REMOVED Requirements

### Requirement: A settings gear opens Framerate and Syntax
**Reason**: The settings menu no longer offers a Syntax control.
**Migration**: The gear still opens Settings. That menu shows Framerate and does not show Syntax. The project keeps its stored syntax choice.

## ADDED Requirements

### Requirement: A settings gear opens Framerate
The toolbar MUST show a settings gear and MUST NOT show Framerate or Syntax. The gear MUST show no label. Hovering it MUST show Settings. Opening it MUST show Framerate and MUST NOT show Syntax. The project owns the frame rate and the syntax choice. Opening or closing the menu MUST NOT write either and MUST add no undo step.

#### Scenario: Settings opens on the gear
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Framerate, does not show Syntax, and the toolbar shows neither

#### Scenario: Closing the menu writes nothing
- **WHEN** the user opens the settings menu and closes it without a choice
- **THEN** the frame rate and the syntax choice are unchanged and no undo step is added

## MODIFIED Requirements

### Requirement: Settings offers Land markers
The settings menu MUST contain a Land markers control below a separator, with Framerate above that separator. The menu MUST NOT show Syntax. Activating Land markers MUST close the menu. The window's project owns the markers that control acts on, from none to many.

#### Scenario: The gear shows Land markers
- **WHEN** the user opens the settings gear
- **THEN** Framerate is above a separator, Land markers is below it, and the menu does not show Syntax

#### Scenario: Land markers closes the menu
- **WHEN** the user activates Land markers
- **THEN** the settings menu closes
