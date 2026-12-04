# 13. Retire the TCP theme patch

Date: 2026-12-04

## Status

Accepted

Supercedes [4. Track buttons patch the loaded theme](0004-track-buttons-patch-the-loaded-theme.md)

## Context

ADR 0004 required a color button and a mode button in the track panel, added by patching the loaded writable theme. The executor-mode-toggle change removed the startup patch because the patched theme did not render. The reaper-theme spec still requires the buttons, and roughly 600 lines (`src/theme_buttons.lua`, the theme-button state in `src/reaper_host.lua`) have no caller. The patch code also carries CRLF and zip defects and shells out to POSIX-only tools.

## Decision

TCM does not patch theme files. The TCP color and mode buttons are retired; mode and color stay reachable through the cue window toolbar and the ExecConfig dialog. This decision supersedes ADR 0004.

The rejected alternative is to fix the CRLF/zip handling and retry the patch. It was rejected because the patch did not render in the real theme, and every theme update would re-impose the patch maintenance cost that ADR 0004 already named. The cost of this rule is that the operator loses the two track-panel buttons, and the spec requirements for them are removed.

A violation is any first-party code that writes a theme file or calls `apply_theme_buttons`, `follow_theme_buttons`, or `remove_theme_buttons`. A source-grep test pins that no script calls them and that the dead modules are gone.

## Consequences

The retire-tcp-theme-buttons change removes the dead code and the spec requirements. Rollback requires a new ADR that re-adopts patching with a rendering proof on a real theme.
