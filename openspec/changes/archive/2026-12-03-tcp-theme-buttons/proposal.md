# Proposal

## Why

Color and mode are actions, so the track panel shows neither control. The panel belongs to the loaded theme. The buttons have to be added to that theme, so the user keeps the theme they already loaded.

## What Changes

- The loaded theme's track panel shows two buttons: color and mode.
- The color button runs the selected-track color action. The mode button toggles that track's executor mode.
- The rest of the theme stays: colors, fonts, layouts, and the other track buttons.
- Install still does not copy a theme and does not select one.
- A theme file that cannot be written is left untouched, and the buttons stay absent.
- Switching to another writable theme adds the same two buttons there.
- TCM can remove the buttons it added.

## Capabilities

### New Capabilities

### Modified Capabilities

- `reaper-theme`: The loaded theme's track panel gains the color and mode buttons when its file can be written. Install still does not select a theme.

## Impact

- A patch of the loaded theme's `rtconfig.txt`, plus two button images next to that theme's images.
- Startup from the arrange helper applies the patch and reloads the layout. It does not change which theme is selected.
- The factory theme inside the REAPER application bundle is not edited.
- The unarchived change `arrange-executor-display` refused a theme button. This change adds the buttons by patching the loaded theme. The folder icon from that change still shows the mode.
