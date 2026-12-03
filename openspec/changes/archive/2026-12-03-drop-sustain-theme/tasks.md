# Tasks

## 1. Install and package

- [x] 1.1 Remove the theme copy, the `lastthemefn5` edit, and `OpenColorThemeFile` from `scripts/install.sh`. Delete `themes/`, `src/sustain_palette.lua`, `tests/sustain_palette_test.lua`, and `tests/sustain_theme_test.lua`, and drop those tests from `scripts/check.sh`. Update `README.md` so the install no longer describes a theme. Verify `sh scripts/check.sh` exits 0 and `scripts/install.sh` does not contain `Sustain`.

## 2. Window colors in the specs

- [x] 2.1 Keep the TCM window chrome and system-font requirements, and remove the requirements that paint the REAPER surface from a shipped palette. Cue-list icons and the fade bar use the loaded theme, with no Sustain scenario. Verify `openspec validate drop-sustain-theme --type change --strict` exits 0.
