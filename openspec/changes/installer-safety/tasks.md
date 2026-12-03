# Tasks

## 1. Report the startup action

- [ ] 1.1 In the generated `tcm-finish-install.lua`, read `NF_GetGlobalStartupAction` when it exists and write `startup previous`, `startup set`, and `startup skipped` lines into `install-report.txt`. In `scripts/install.sh`, print the report lines and a restore note. Verify with a temp `HOME` that the report contains the previous value or `previous unknown`.
- [ ] 1.2 Add `TCM_SKIP_STARTUP=1` to skip `NF_SetGlobalStartupAction` and print that the startup action was left alone. Verify both paths with a temp `HOME`; run `shellcheck scripts/install.sh`.

## 2. Guard the loader

- [ ] 2.1 Change `write_loader` to generate a loader that opens its source, shows a message box with the expected path and "run scripts/install.sh again" when the open fails, and only then calls `dofile`. Verify by moving the checkout in a temp setup and running one loader in REAPER.

## 3. Report a failed launch

- [ ] 3.1 Capture the REAPER stdout and stderr into a `mktemp` file, remove `|| true`, print the captured output when the exit status is non-zero or the report is missing, and remove the file on success. Verify with a non-existent REAPER binary and with the normal path.

## 4. Document the dependency

- [ ] 4.1 Add the checkout-path note, the startup restore steps, `TCM_SKIP_STARTUP=1`, and the report path to `README.md`.

## 5. Verify

- [ ] 5.1 Run `shellcheck scripts/*.sh`, a temp-`HOME` install, and the normal install. Record the output. The new `installer` spec is updated by `openspec archive` after verification.
