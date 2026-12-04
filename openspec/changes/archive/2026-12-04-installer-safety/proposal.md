# Proposal

## Why

`scripts/install.sh` replaces REAPER's single global startup action with the cue list without showing the previous value and without an opt-out. The generated loaders point at the absolute checkout path, so moving or deleting the repository leaves a startup action that fails on every REAPER start, and the installer discards the REAPER output that would explain it.

## What Changes

- The install prints the previous global startup action when REAPER exposes it, its command id, the new cue-list action, and how to restore or clear it from the Actions window. It writes the same lines into `Scripts/TCM-UI/install-report.txt`.
- The install keeps registering the cue list, new cue, track color, and executor mode. The startup action, when set, is the cue list.
- `TCM_SKIP_STARTUP=1` keeps the existing startup action and only registers the actions. The install says so.
- A generated loader checks that its checkout still exists and shows a readable message when it does not.
- A failed launch prints the REAPER output and the report path instead of discarding both. When the install starts REAPER and the report appears, it leaves REAPER running.
- The README states that the checkout must stay in place, and how to restore or clear the startup action.

## Capabilities

### New Capabilities

- `installer`: how the extension is installed into a REAPER resource folder, which actions it registers, and what it reports about the startup action.

### Modified Capabilities

## Impact

- `scripts/install.sh`: startup action reporting, the skip switch, loader content, and launch error output.
- `README.md`: the install note about the checkout path, `TCM_SKIP_STARTUP=1`, and the Actions-window restore steps.
- Generated files under `<resource>/Scripts/TCM-UI`: loaders and the install report.
