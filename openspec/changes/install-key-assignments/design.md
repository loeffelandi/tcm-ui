# Design

## Context

`scripts/install.sh` registers five actions from `tcm-finish-install.lua` and can set the cue list as the SWS global startup action. It never touches shortcuts. REAPER 7 exposes `CountActionShortcuts`, `GetActionShortcutDesc`, and `DoActionShortcutDialog` to Lua. The dialog is the only call that adds a shortcut to the live keymap. There is no Lua call that stores a chosen key such as C without the user pressing it. See proposal.md for why the install asks.

This change does not touch a frame path. The work runs once, during install.

## Goals / Non-Goals

**Goals:**

- The live keymap changes only when the user confirms a key in REAPER's shortcut dialog.
- An action that already has a shortcut is not offered another one.
- A skip, a cancel, or a missing dialog still finishes the install and says how to bind the action.
- The manual describes the five actions in the terms the action list shows.

**Non-Goals:**

- Encoding modifier flags into `reaper-kb.ini`.
- A shortcut for track color, executor mode, or the arrange helper.
- Prompting about the startup action. That stays `TCM_SKIP_STARTUP`.

## Decisions

**1. The dialog is the write. The file is not.**

Invariant: a shortcut becomes active only through `DoActionShortcutDialog` on the main section (`SectionFromUniqueID(0)`). The finish script does not open `reaper-kb.ini` and does not call `DeleteActionShortcut`.

What breaks: a `KEY` line appended while REAPER is running is not the live map. REAPER rewrites `reaper-kb.ini` from memory and drops that line. A hand-built modifier can also bind the wrong key. On this machine REAPER itself stored plain C as `KEY 1 67` and Command-Shift-L as `KEY 13 76`. Published flag tables disagree with that, so a hand-built Command-Shift-C is not trustworthy.

Rejected alternative: write `KEY` lines, then restart REAPER so it reloads them. Cost: the install would have to quit a session it is required to leave running, and a bad line can wipe other shortcuts when REAPER rewrites the file. Rejected alternative: queue the suggested key into the dialog with `StuffMIDIMessage`. Cost: the dialog is modal, the timing is untestable from `sh scripts/check.sh`, and a missed message binds nothing while the script reports success. Rejected alternative: add js_ReaScriptAPI. Cost: a new native dependency for a dialog REAPER 7 already exposes. When `DoActionShortcutDialog` or the main window is missing, the report says `unavailable` and the install continues.

Detection: `tests/install_keys_test.lua` reads `scripts/install.sh` and fails if the finish script writes `reaper-kb.ini` or calls `DeleteActionShortcut`. It fails if `DoActionShortcutDialog` is absent.

**2. The shell asks whether to bind. The dialog asks which key.**

C is New cue. Command-Shift-C is the cue list on macOS, and Ctrl-Shift-C otherwise. That pairing matches the request and the keymap already on this machine, where C is New cue and a Command-Shift letter opens the cue list.

When stdin is a terminal and `TCM_SKIP_KEYS` is not `1`, the shell names both suggestions and accepts Enter to continue or `n` to skip. The choice is baked into the generated finish script, the same way `TCM_SKIP_STARTUP` is. Before each dialog the script shows a message naming that action's suggestion. The key that gets bound is the key the user presses. The dialogs run after registration and before the cue list opens, New cue first.

Rejected alternative: parse a key typed in the shell. Cost: the flag encoding in decision 1, plus a second prompt for a key the dialog must capture anyway.

Detection: the test asserts both suggestion strings, `TCM_SKIP_KEYS`, and that a non-terminal path bakes the skip in. The dialogs themselves stay a manual check; `sh scripts/check.sh` cannot press them.

**3. An existing shortcut is a read.**

`CountActionShortcuts` greater than zero selects the bound state. The script reports `GetActionShortcutDesc` for index 0 and does not open the dialog. A count that is not a number, a non-positive command id, a missing section, or a missing main window selects `unavailable`. A false return from the dialog selects `cancelled`. The global skip writes `skipped` for both actions and does not look them up.

Report lines, one per action:

- `shortcut new-cue bound <text>`
- `shortcut new-cue already <text>`
- `shortcut new-cue skipped`
- `shortcut new-cue cancelled`
- `shortcut new-cue unavailable`

The cue list uses `cue-list` in the same five forms. The shell prints the report. For any line that is not `bound` or `already`, it names the Actions window and `docs/manual.md`.

Detection: the test asserts the five verbs and both labels in the generated script. A lookup that writes would show up as `DeleteActionShortcut` or a `KEY` line, which decision 1 forbids.

**4. The manual is `docs/manual.md`, in English.**

The README install section links it and names the two suggestions and `TCM_SKIP_KEYS=1`. The manual names the action-list entries and the intended use:

- `Script: tcm-cues.lua` opens the cue list. One project is one song. An executor is a folder track. The list edits the marker Timecode Mate reads. Suggested shortcut Command-Shift-C. This is also the startup action.
- `Script: tcm-new-cue.lua` creates one cue on the selected track at the edit cursor and opens no window. Suggested shortcut C.
- `Script: tcm-track-color.lua` sets the selected track's color. A folder sets the executor color. A child sets that child's color. No suggested shortcut.
- `Script: tcm-executor-mode.lua` toggles the selected executor between status and bump. No suggested shortcut.
- `Script: tcm-arrange.lua` lands existing markers, hides the ruler marker lane, offsets overlapping items, and keeps following item positions. Run it and leave it running. No suggested shortcut.

It states that a shortcut lives in the REAPER resource, not in the project, and gives the Actions-window steps: Actions, find the script name, add a shortcut in the Main section. It notes that an idle cue list passes a main shortcut through, so C still reaches New cue while the list is focused and no cell is being edited.

## Risks / Trade-offs

- [The user must press the suggested key; the install cannot apply C by itself.] → The message names the key, and the manual covers a skipped dialog.
- [REAPER older than the dialog API reports `unavailable`.] → The install still registers the actions and points at the manual.
- [A reinstall on a machine whose cue list is Command-Shift-L must not switch it to C.] → A count above zero skips the dialog. Rollback of a key the user did confirm is the Actions window, not a second install.
- [The shortcut dialog can replace another action's key if the user confirms that replacement.] → The script never deletes a shortcut itself. Declining leaves both actions as they were.

## Migration Plan

Re-running `sh scripts/install.sh` writes new loaders and a new report. Shortcuts already present stay. No project data moves. To undo a shortcut this install added, remove it in the Actions window. `TCM_SKIP_KEYS=1` is the way to reinstall without being asked.

## Open Questions

None.
