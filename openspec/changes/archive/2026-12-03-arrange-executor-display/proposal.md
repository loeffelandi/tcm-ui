# Proposal

## Why

Cue items in the arrange view show every stored field as small lines, and every item is half a second long. A status list should show how long a look stays up, a bump list should show a flash, and the executor needs a control on its track for that mode and for its colors.

## What Changes

- An executor is either status or bump. The choice is stored on the folder track. Status is the default. Sub-tracks follow the folder. The folder name stays the executor name.
- The folder track icon shows the mode. An action on the selected track toggles it. A child track toggles its folder.
- A status cue runs until the next cue of that executor, on any sub-track. Off and Kill do not hold: the previous cue ends there, and the Off or Kill item stays short. The last holding cue runs to the end of the program item. With no program end after the cue, it runs for 4 seconds.
- A bump cue is half a second. It does not run to the next cue.
- The fade-in handle is the stored fade, in both directions. A fade longer than the span widens the item to the fade, even when that overlaps the next cue. Delay does not change the length. Dragging the right edge does not keep a custom length, and it does not move the marker.
- The item shows the cue number and, when there is one, the cue name, on one line. The stored field lines are not drawn on the item. Hovering the item shows the command, the cue command, the fade, the delay, and the marker id.
- The color action sets the color of the selected track. The folder sets the executor color. A child sets that child's color and leaves the folder and the markers alone.

## Capabilities

### New Capabilities

### Modified Capabilities

- `executor-timeline`: Item length follows status or bump, the fade-in handle is the fade, and the item label and hover replace the field lines.
- `cue-editor`: The selected-track color action sets the selected track's own color. A child no longer sets the folder.

## Impact

- `scripts/tcm-arrange.lua` keeps lengths, fade handles, and the hover.
- `src/reaper_host.lua` stores the mode and the cue fields where the arrange view does not paint them, and sets the take name.
- The color action in `scripts/tcm-track-color.lua` targets the selected track.
- A new action toggles the mode. The track control panel does not gain a theme button.
- The separate change `executor-cell-gradient` still owns the soft join in the Executor cell. This change does not paint that cell.
