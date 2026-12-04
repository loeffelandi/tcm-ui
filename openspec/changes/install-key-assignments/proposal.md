# Proposal

## Why

The install registers five actions and never binds a key. New cue and the cue list are the two actions a show is typed with, and REAPER only runs them from the action list until someone adds a shortcut by hand. The README does not say that, and there is no manual for how the show is meant to be used.

## What Changes

- On an interactive install, REAPER asks for a main-section shortcut for New cue and for the cue list. The suggested keys are C for New cue and Command-Shift-C for the cue list (Ctrl-Shift-C when the machine is not macOS). The user presses the key in REAPER's shortcut dialog, so a different key is a valid choice.
- An action that already has a shortcut is left alone. A skipped, cancelled, or unavailable dialog does not fail the install. The report names what happened and how to bind the action later.
- `TCM_SKIP_KEYS=1`, or a run with no terminal, does not open the dialogs.
- The README names the two suggested shortcuts, the skip switch, and the Actions-window steps. A new English manual names every installed action, what it is for, and how to bind a key when the install did not.

## Capabilities

### New Capabilities

### Modified Capabilities

- `installer`: the install offers the two shortcuts, reports the result, and the README plus the manual tell the user how to bind an action that was left unbound.

## Impact

- `scripts/install.sh` and the generated `tcm-finish-install.lua`: the prompt, the two dialogs, and the report lines.
- `README.md`: the shortcut note.
- `docs/manual.md`: the English manual. No new dependency. The startup action, the five registered actions, and an existing shortcut are unchanged.

## Out of scope

- A default shortcut for track color, executor mode, or the arrange helper.
- Writing `reaper-kb.ini` by hand, or replacing a shortcut the user already has.
- Shortcuts outside the main section.
- Changing the startup-action behavior.
