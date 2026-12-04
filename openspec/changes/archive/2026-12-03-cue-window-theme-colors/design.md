# Design

## Context

See proposal.md for why the cue list and the waveform window should follow the loaded theme. Both scripts push a fixed table from `sustain_palette` and load `themes/Sustain/DMSans-Regular.ttf`. The Sustain theme file already writes the same colors into REAPER theme keys such as `genlist_bg`, `genlist_fg`, `genlist_selbg`, `genlist_selfg`, `col_tl_fg2`, `col_main_editbk`, `docker_unselface`, and `playcursor_color`. `scripts/tcm-ui.lua` also cycles a separate set of track colors when it creates a track. That cycle is not the window chrome.

## Goals / Non-Goals

**Goals:**

- One mapping from theme color keys to window roles, with no `reaper` dependency, so a test can feed Sustain's colors and a second palette.
- The cue list and the waveform window read the loaded theme through that mapping and draw text with the system UI font.

**Non-Goals:**

- A new theme package, or any edit to the Sustain theme, `src/sustain_palette.lua`, or `scripts/install.sh`.
- An ADR. The spec states the colors. This change replaces the previous requirement that the windows always use the Sustain palette.
- Parsing a theme font blob. The system UI font is the face.

## Decisions

### Theme keys, not the Sustain module

The window reads these keys. A missing key is omitted, and that slot keeps the toolkit default. It does not fall back to a Sustain hex value.

| Role | Theme key |
| --- | --- |
| Window and title background, list background | `genlist_bg`, then `col_main_bg` |
| Text, idle icons | `genlist_fg`, then `col_main_text` |
| Muted text | `col_tl_fg2` |
| Edit well, empty color swatch | `col_main_editbk` |
| Buttons, idle tabs, active title | `docker_unselface` |
| Borders, separators, scrollbar | `genlist_grid` |
| Selected control, armed icon fill, check mark, selected tab, search match | `genlist_selbg` |
| Text on that fill, armed icon | `genlist_selfg` |
| Marked row | `genlist_selbg` at alpha `0x66`, hover at `0x99` |
| Play cursor, live fade bar | `playcursor_color` |

Hover and pressed states lighten or darken the role they come from. They are not a second palette.

Under the Sustain theme those keys are `#0A0A0A`, `#F5F5F0`, `#888888`, `#111111`, `#1A1A1A`, `#2A2A2A`, and `#6CBB89` with `#0A0A0A` on the selection. A search match becomes `#6CBB89`. It was the hover green `#7DD49B`.

The rejected alternative is to keep pushing `sustain_palette` whenever the Sustain theme is not selected. That is the black and green window this change removes.

### The system UI font is a family name

ReaImGui creates the font from `sans-serif`, which is the system UI font, and the windows push it at the sizes they already use. If that font cannot be created, the window skips the push and uses the toolkit font. It does not open the DM Sans file.

The rejected alternative is to unpack the theme's font blob. That blob is per theme and is not a file the window can load.

### Stored colors stay on the draw path they already have

Cue colors, executor colors, and track colors in the waveform window keep their native-color conversion. The track-color cycle in the waveform window stays. Only a neutral label, an empty swatch, the playhead, and the window chrome use the theme roles.

## Risks / Trade-offs

- [A theme leaves `genlist_selbg` unset] → That slot is omitted. The window does not invent green.
- [Sustain's child panels were `#1A1A1A` and `genlist_bg` is `#0A0A0A`] → The list background matches the theme's list, which under Sustain is `#0A0A0A`. The spec requires that background, not the old child tint.
- [Docked ImGui does not use REAPER's list renderer] → The colors are the theme's list colors, so the dock reads as the same surface. Images inside a theme still do not paint the ImGui window.

## Migration Plan

Reload the two scripts. No project data changes. Rollback is restoring the palette pushes and the DM Sans font in those scripts.
