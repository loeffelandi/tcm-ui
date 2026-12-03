# Design

## Context

See proposal.md. REAPER draws the track panel from the loaded theme. Since REAPER 7 a theme can declare its own track button in `rtconfig.txt`:

```
custom tcp.custom.tcm_color "Color" <command> "TCM color" "tcm_color"
custom tcp.custom.tcm_mode "Mode" <command> "TCM mode" "tcm_mode"
```

A `set` gives the button a rectangle. Default 7 clears `tcp.*` once, near the top, and its layouts inherit that default. A button set before that clear disappears. The factory theme ships inside `REAPER.app` and is not writable. The main spec already says install does not select a theme.

The color and mode actions already exist. A custom track button runs an action. The action uses the selected track.

## Goals / Non-Goals

**Goals:**

- Add the two buttons to the theme that is already loaded, when its file can be written.
- Leave every other theme control where the theme put it.
- Put the same two buttons on the next writable theme the user loads.
- Remove the TCM lines without touching the theme's own lines.

**Non-Goals:**

- A TCM theme, or selecting a different theme.
- Editing a theme file inside the application bundle.
- Mixer buttons.
- Drawing over the track panel with ImGui.
- Replacing the folder icon. The icon still shows status or bump.

## Decisions

### Patch the loaded theme file, and only when it is writable

Read the loaded theme path. When the file is a zip the user can write, patch `rtconfig.txt` inside that zip and add the two images beside the theme images. When it is a directory the user can write, patch `rtconfig.txt` and add the images there. When the path is not writable, including the factory file inside `REAPER.app`, do nothing.

Rejected: copying the factory theme into the user folder and selecting the copy. That would select a theme, which the install spec forbids, and it would stop being the theme the user loaded.

The lines live in one marked block so a second run replaces the block instead of appending again. A backup of `rtconfig.txt` is written once, next to the theme, before the first patch. Removal deletes the marked block and the two images, then restores nothing else.

The block is inserted after the theme's `clear tcp.*` in the default layout. A layout that clears `tcp.*` itself gets the same `set` lines after that clear. Layouts that do not clear inherit the default. The rectangle sits on the right edge of the panel so a narrow panel still keeps the theme's own buttons.

The command ids are the registered color action and the registered mode action. The images are the two files TCM ships, copied under the names the `custom` lines use.

After a successful patch, refresh the theme layout. Do not call the API that selects a theme file.

Rejected: shipping a TCM theme. The user would have to leave the theme they loaded.

This decision rejects an alternative and should be an ADR before implementation. The text to accept is: TCM adds track buttons by patching the loaded theme when that file is writable; it does not ship a theme and does not select one; a factory theme inside the application bundle stays untouched. The cost is that an unwritable theme shows no buttons, and a theme update drops the buttons until the next start patches the file again.

### Startup patches, install does not

The arrange helper applies the patch when it starts, and again when the loaded theme path changes. Install does not open the theme file.

### The button uses the selected track

The color button runs the color action. The mode button runs the mode action. Both already read the selected track. A click on the track panel selects that track before the action runs. This design does not add a per-track command.

## Risks / Trade-offs

- [A theme update overwrites `rtconfig.txt`] → The next start sees the missing block and patches again. The backup is only the pre-TCM file from the first patch.
- [A layout TCM does not recognize clears the buttons] → Insert after every `clear tcp.*`. A theme with no `clear tcp.*` gets the block at the end of the default section.
- [A bad patch breaks the theme] → The marked block is the only edit. Removal deletes that block. The backup can be copied back by hand.
- [The factory theme shows no buttons] → The file is not writable. The user saves or installs the theme into the user theme folder, then the next start patches that copy.
- [The action id is missing because install has not registered the script] → Skip the patch until both actions have ids. Do not write a `custom` line with an empty command.

## Migration Plan

1. Accept the ADR text above, then record it with adr-tools.
2. Patch on arrange start. Existing themes gain the block on the next start when the file is writable.
3. Removal deletes the marked block and the two images.

## Open Questions

None.
