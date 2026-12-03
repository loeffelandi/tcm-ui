# Design

## Context

See proposal.md for why the theme package goes. `scripts/install.sh` copies `themes/Sustain.ReaperThemeZip`, writes `lastthemefn5`, and calls `OpenColorThemeFile`. `src/sustain_palette.lua` exists only to build and test that theme. The cue list and the waveform window already read theme keys through `src/theme_chrome.lua`.

## Goals / Non-Goals

**Goals:**

- The install registers the scripts and opens the cue list, and leaves the selected theme alone.
- No theme file, palette module, or theme test remains in the repository.

**Non-Goals:**

- Uninstalling a Sustain theme that is already in a user's REAPER resource folder.
- Changing how a window maps theme keys, or the contrast fallback.
- An ADR in this change. The rejected alternative is recorded when the ADR text is agreed.

## Decisions

### The installer stops at the scripts

`install.sh` no longer knows a theme path. It does not create `ColorThemes`, does not edit `lastthemefn5`, and the one-shot script does not call `OpenColorThemeFile`. The startup action and the cue list stay.

The rejected alternative is to keep the zip in the repo and stop selecting it. The package would still be a theme we ship.

### Specs drop the surface palette

The requirements that describe arrange, mixer, transport, icons, and DM Sans are removed. The two requirements that describe TCM window chrome and the system UI font stay. Cue-list icon colors are the loaded theme's text and selection text.

## Risks / Trade-offs

- [A machine that already selected Sustain keeps that theme] → This change does not delete files inside REAPER. The user switches themes in REAPER.
- [The main spec purpose still mentions the Sustain site until archive] → The delta removes the requirements. Archive updates the body.
