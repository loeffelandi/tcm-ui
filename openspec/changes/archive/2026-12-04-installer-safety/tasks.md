# Tasks

## 1. Report the startup action

- [x] 1.1 In the generated `tcm-finish-install.lua`, keep the registration of the cue list, new cue, track color, and executor mode. Read `NF_GetGlobalStartupAction` when it exists and write `startup previous`, `startup set`, and `startup skipped` lines into `install-report.txt`. The startup action stays the cue list. In `scripts/install.sh`, print the report lines and a restore note that names `SWS/S&M: Set global startup action` and `SWS/S&M: Clear global startup action`. Verify with a temp `HOME` that the report contains the previous command id or `previous unknown`.
- [x] 1.2 Add `TCM_SKIP_STARTUP=1` to skip `NF_SetGlobalStartupAction` and print that the startup action was left alone. Verify both paths with a temp `HOME`; run `shellcheck scripts/install.sh`.
- [x] 1.3 Register `scripts/tcm-arrange.lua` in the generated `tcm-finish-install.lua` beside the four existing actions, and name the arrange helper in the README action list. Verify the generated finish script contains the registration and `shellcheck scripts/install.sh` exits 0. `shellcheck scripts/install.sh` exited 0. A temp-`HOME` finish script contains `AddRemoveReaScript(true, 0, arrange, true)`.

## 2. Guard the loader

- [x] 2.1 Change `write_loader` to generate a loader that opens its source, shows a message box with the expected path and "run scripts/install.sh again" when the open fails, and only then calls `dofile`. Verify by moving the checkout in a temp setup and running one loader in REAPER.

## 3. Report a failed launch

- [x] 3.1 Capture the REAPER stdout and stderr into a `mktemp` file. When REAPER is already running, launch in the foreground and do not hide a non-zero status. When it is not, launch in the background, keep polling for the report, and do not wait for REAPER to exit. Print the captured output and the report path when the exit status is non-zero or the report is missing, and remove the file when the report appears and the launch did not fail. `TCM_REAPER` overrides the binary. A missing binary keeps the current message and does not launch. Verify with a missing `TCM_REAPER` path and with `TCM_REAPER` pointing at a command that exits non-zero.

## 4. Document the dependency

- [x] 4.1 Add the checkout-path note, the startup restore steps, `TCM_SKIP_STARTUP=1`, and the report path to `README.md`.

## 5. Verify

- [x] 5.1 Run `shellcheck scripts/*.sh`, a temp-`HOME` install, and the normal install. Record the output. The new `installer` spec is updated by `openspec archive` after verification. `shellcheck scripts/*.sh` exited 0. Temp `HOME` with `TCM_REAPER`: missing binary keeps the current message; the report contains `startup previous Old action _OLD` / `startup previous unknown` / `startup skipped 1`; the setter is not called when skipped; a missing checkout names the path and `scripts/install.sh`; a failing foreground launch prints `boom-fg` and the report path and exits 7; a background launch that writes the report returns immediately and leaves that process running. Normal install, 2026-12-04, REAPER was not already running. Output: `startup previous Script: tcm-cues.lua _RS76a48a8b893947e6375f20c8499d7fad6c02b851` and `startup set true` with the same command id. The report and the S&M startup action match that id. The arrange loader is registered.
