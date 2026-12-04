# Tasks

## 1. Offer the two shortcuts

- [x] 1.1 In `scripts/install.sh`, when stdin is a terminal and `TCM_SKIP_KEYS` is not `1`, prompt once with the suggestions C for New cue and Command-Shift-C or Ctrl-Shift-C for the cue list. Enter continues. `n` skips. No terminal, or `TCM_SKIP_KEYS=1`, skips without prompting. Bake that choice into `tcm-finish-install.lua` the same way `TCM_SKIP_STARTUP` is baked. Do this only on the path that will launch the finish script. Add `tests/install_keys_test.lua` asserting those strings, the terminal check, and the baked skip. Verify `lua tests/install_keys_test.lua` exits 0.

- [x] 1.2 In the generated finish script, after the five actions are registered and before the cue list opens, offer New cue and then the cue list. Use `SectionFromUniqueID(0)`, `CountActionShortcuts`, `GetActionShortcutDesc`, and `DoActionShortcutDialog`. A count above zero reports `shortcut <label> already <text>` and does not open the dialog. A confirmed dialog reports `bound`. A false dialog reports `cancelled`. A missing dialog, a missing section, a missing main window, or a command id that is missing, nil, false, or not positive reports `unavailable`. The global skip reports `skipped` for `new-cue` and `cue-list` and does not look the shortcuts up. A message before each dialog names C or the cue-list suggestion. Do not open `reaper-kb.ini` and do not call `DeleteActionShortcut`. The shell prints the report. For a line that is not `bound` or `already`, it names the Actions window and `docs/manual.md`. Extend `tests/install_keys_test.lua` for the five verbs, both labels, the call order, and the two forbidden calls. Verify `lua tests/install_keys_test.lua` exits 0 and `shellcheck scripts/install.sh` exits 0.

## 2. Document the actions

- [x] 2.1 Add `docs/manual.md` in English. Name `Script: tcm-cues.lua`, `Script: tcm-new-cue.lua`, `Script: tcm-track-color.lua`, `Script: tcm-executor-mode.lua`, and `Script: tcm-arrange.lua`, what each one is for, the two suggested shortcuts, that a shortcut belongs to the REAPER resource and not to the project, the Actions-window steps for a Main shortcut, and that an idle cue list passes a main shortcut through. Extend `tests/install_keys_test.lua` to require those names and those statements. Verify `lua tests/install_keys_test.lua` exits 0.

- [x] 2.2 In the README install section, name C, Command-Shift-C, Ctrl-Shift-C, `TCM_SKIP_KEYS=1`, and `docs/manual.md`. Extend the test to require those strings in `README.md`. Verify `lua tests/install_keys_test.lua` exits 0.

## 3. Check

- [x] 3.1 Run `sh scripts/check.sh` and record the result. The shortcut dialogs stay a manual check: `sh scripts/check.sh` cannot press them. `sh scripts/check.sh` exited 0. `shellcheck scripts/install.sh` exited 0. The dialogs were not pressed.

## Workflow follow-up

- Archive the change after review with `openspec archive`.
