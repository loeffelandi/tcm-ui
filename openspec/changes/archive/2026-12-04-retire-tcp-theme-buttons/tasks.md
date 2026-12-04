# Tasks

## 1. Remove the dead patch code

- [x] 1.1 Delete `src/theme_buttons.lua`, every `require` of it, and `tests/theme_buttons_test.lua`. Verify no module references `theme_buttons`. The files are gone and the guard reports no reference.
- [x] 1.2 Delete the theme-button state, follow, and remove functions in `src/reaper_host.lua` and the `tcm_probe` TCP button. Verify `grep -rn "theme_buttons\|tcm_probe" src scripts` is empty. The grep is empty.

## 2. Pin the retirement

- [x] 2.1 Add a source-grep test: no script calls `apply_theme_buttons`, `follow_theme_buttons`, or `remove_theme_buttons`, and no first-party code writes a theme file. Verify the test fails when a call is reintroduced. `tests/theme_retired_test.lua` passed after the deletion.
- [x] 2.2 Run `sh scripts/check.sh` and report the result. `sh scripts/check.sh` exited 0.

## 3. Smoke in REAPER

- [ ] 3.1 Start TCM with a writable theme loaded. Verify the theme file is unchanged, the track panel shows no TCM buttons, and the cue window still follows the theme.
