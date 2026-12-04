# Design

## Context

`install.sh` runs with `set -eu` and writes five loaders into `<resource>/Scripts/TCM-UI`: `tcm-cues.lua`, `tcm-new-cue.lua`, `tcm-track-color.lua`, `tcm-executor-mode.lua`, and `tcm-arrange.lua`. It generates `tcm-finish-install.lua`, which registers all five, reads the cue action's named id, and calls `NF_SetGlobalStartupAction` without reading the previous value. The startup action is the cue list, not the executor-mode action. It writes `startup <ok> <id>` into `install-report.txt`. When REAPER is already running, the shell launches it in the foreground with `>/dev/null 2>&1 || true`. When it is not, the shell starts it in the background and polls for the report. `TCM_REAPER`, when set, replaces the REAPER binary path so a missing binary can be checked without launching the installed app.

## Goals / Non-Goals

**Goals:**

- The user sees what the install did to the startup action and how to undo it.
- The install can leave the startup action alone.
- A moved checkout produces a readable message, not a silent failure.
- A failed setup prints the REAPER output.

**Non-Goals:**

- Copying the checkout into the resource folder. The loaders keep pointing at the repository.
- Editing `reaper.ini`. The SWS API is the supported surface.
- Automating a REAPER launch in CI.

## Decisions

**1. Read the previous action from SWS when available.**
`tcm-finish-install.lua` calls `reaper.NF_GetGlobalStartupAction` when it exists. Lua returns a boolean, a description, and a command id. A true result with a non-empty command id is the previous action; otherwise the report says `previous unknown`. The shell prints the report lines and names `SWS/S&M: Set global startup action` and `SWS/S&M: Clear global startup action`.
Alternative rejected: parsing `reaper.ini`. The key differs across versions and a wrong write can corrupt user settings. Alternative rejected: pointing at Preferences. The startup action lives in the Actions window, not in Preferences.

**2. `TCM_SKIP_STARTUP=1` skips only the setter.**
The finish script always registers all five actions, including executor mode and the arrange helper, and opens the cue list. With the switch, it skips `NF_SetGlobalStartupAction`, writes `startup skipped 1` into the report, and the shell prints that the startup action was left alone. The flag is baked into the generated script from the environment at install time.
Alternative rejected: an interactive prompt. The install is meant to be one command; an environment switch is scriptable and explicit.

**3. Loaders check their source.**
Each generated loader opens its source path, and when the open fails it shows a message box with the expected path and "run scripts/install.sh again", then returns. The check is three lines and runs once per start.
Alternative rejected: a shared loader module. It would need the same path check to find itself.

**4. The launch output is kept.**
The shell captures stdout and stderr into a `mktemp` file. When REAPER is already running, the launch stays in the foreground and a non-zero status is not hidden. When REAPER is not running, the launch stays in the background and the shell keeps polling for the report; it does not wait for REAPER to exit. The capture is printed when the exit status is non-zero or the report is missing, together with the report path, and the file is removed when the report appears and the launch did not fail. A missing binary still skips the launch and keeps the existing "run tcm-finish-install.lua once" message.
Alternative rejected: leaving the output on the terminal. The installer also runs from a file manager where there is no terminal scrollback; a report is the durable place. Alternative rejected: waiting for the background REAPER process to exit. The install would then block until the user quits REAPER.

**5. The README states the checkout dependency.**
The install note says the checkout must stay where it is, names `SWS/S&M: Set global startup action` and `SWS/S&M: Clear global startup action`, and shows `TCM_SKIP_STARTUP=1` and the report path. It is two short paragraphs, not a new document.

## Risks / Trade-offs

- `NF_GetGlobalStartupAction` may not exist in the installed SWS → the report says unknown; the restore path is still printed.
- A moved checkout now shows a message box on every REAPER start → that is the point; the message says how to fix it.
- Capturing output can hide progress during a slow start → the installer already waits silently for the report; on failure it prints more than before, not less.
- A user who expected the old unconditional startup may now skip it with an env var → documented.

## Migration Plan

Existing installs keep working. Re-running the installer writes the new loaders and the new report. No project data changes.

## Open Questions

None.
