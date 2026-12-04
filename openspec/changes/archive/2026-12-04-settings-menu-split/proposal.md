# Proposal

## Why

The settings menu stacks Framerate, the grandMA2/grandMA3 switch, and Land markers as one block. The switch is not needed yet, and the frame-rate setting sits against an action with nothing between them.

## What Changes

- **BREAKING** The settings menu no longer shows Syntax or the grandMA2 and grandMA3 choices. Opening or closing the menu does not change the syntax stored on the project. A project with no stored choice stays grandMA2. Writing and reading marker names keeps using the stored choice.
- Framerate stays in the settings menu, with the same choices and the same effect on the project.
- A separator sits between Framerate and Land markers. Land markers is a menu row under that separator, not a button in the same group as the frame rate. Activating it still runs the same landing pass and then closes the menu.

Out of scope: removing the stored syntax or the rewrite that runs when that choice changes, moving Land markers out of the settings menu, changing what landing does, and changing the 25 and 30 frame-rate choices.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `cue-editor`: the settings menu shows Framerate, a separator, and Land markers, and does not show Syntax.
- `marker-syntax`: the cue list does not offer a Syntax control. The stored project choice still decides how marker names are written.

## Impact

- `src/cue_window/toolbar.lua` drops the Syntax combo from the settings popup and separates Framerate from Land markers.
- Tests that require the Syntax combo inside the settings menu change with the menu. The manual already describes Land markers and does not mention the switch.
