# Design

## Context

`install.sh` runs with `set -eu`, writes four loaders into `<resource>/Scripts/TCM-UI`, and generates `tcm-finish-install.lua`. That script registers the actions, reads the cue action's named id, and calls `NF_SetGlobalStartupAction` without reading the previous value. It writes `startup <ok> <id>` into `install-report.txt`. The shell then launches REAPER with `>/dev/null 2>&1 || true` and waits for the report.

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
`tcm-finish-install.lua` calls `reaper.NF_GetGlobalStartupAction` when it exists and writes the result into the report. When the function is missing, the report says `previous unknown`. The shell prints the report lines.
Alternative rejected: parsing `reaper.ini`. The key differs across versions and a wrong write can corrupt user settings.

**2. `TCM_SKIP_STARTUP=1` skips only the setter.**
The finish script always registers the actions and opens the cue list. With the switch, it skips `NF_SetGlobalStartupAction`, writes `startup skipped 1` into the report, and the shell prints that the startup action was left alone.
Alternative rejected: an interactive prompt. The install is meant to be one command; an environment switch is scriptable and explicit.

**3. Loaders check their source.**
Each generated loader opens its source path, and when the open fails it shows a message box with the expected path and "run scripts/install.sh again", then returns. The check is three lines and runs once per start.
Alternative rejected: a shared loader module. It would need the same path check to find itself.

**4. The launch output is kept.**
The shell captures stdout and stderr into a `mktemp` file, prints it when REAPER exits non-zero or the report is missing, and removes the file on success. The `|| true` disappears.
Alternative rejected: leaving the output on the terminal. The installer also runs from a file manager where there is no terminal scrollback; a report is the durable place.

**5. The README states the checkout dependency.**
The install note says the checkout must stay where it is, names the startup action location in REAPER's preferences, and shows `TCM_SKIP_STARTUP=1` and the report path. It is two short paragraphs, not a new document.

## Risks / Trade-offs

- `NF_GetGlobalStartupAction` may not exist in the installed SWS → the report says unknown; the restore path is still printed.
- A moved checkout now shows a message box on every REAPER start → that is the point; the message says how to fix it.
- Capturing output can hide progress during a slow start → the installer already waits silently for the report; on failure it prints more than before, not less.
- A user who expected the old unconditional startup may now skip it with an env var → documented.

## Migration Plan

Existing installs keep working. Re-running the installer writes the new loaders and the new report. No project data changes.

## Open Questions

None.
