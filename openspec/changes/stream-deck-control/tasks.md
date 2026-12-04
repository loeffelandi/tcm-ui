# Tasks

## 1. Wire format

- [ ] 1.1 Add `src/deck_wire.lua` with `encode_state(state)` and `decode_command(line)`. Verify `tests/deck_wire_test.lua` round-trips a full snapshot, rejects an unknown field, rejects a line without an `id`, and returns nil for a malformed line.
- [ ] 1.2 Add `align(time, rate)` and `refuse(rate, drop)` to the same module. Verify the test covers 25 and 30 fps, a value exactly between two frames, a negative time, and `drop = 1` returning a refusal.
- [ ] 1.3 Verify `sh scripts/check.sh` discovers `tests/deck_wire_test.lua` by its suffix and exits 0. ADR 0005 owns the discovery; `scripts/check.sh` needs no edit for a new Lua test.

## 2. Host paths

- [ ] 2.1 Add `executor_tracks.context_for_name(folders, name)` returning the folder context without a selection. Verify `tests/executor_tracks_test.lua` resolves a folder by name, resolves a child to its folder, and returns nil for an unknown name.
- [ ] 2.2 Split `host.create_cue_at_cursor()` into a path that takes an explicit time and executor name. The action keeps passing the edit cursor and the selected track. Verify `tests/cue_host_test.lua` creates a cue on a named folder while a different track is selected, and the existing action test still passes.
- [ ] 2.3 Add `host.nudge_cue(marker_id, time)` on top of the existing time write. Verify the test moves the cue, keeps the marker id and name, and one undo restores the previous time.

## 3. Control loop

- [ ] 3.1 Add `src/bridge_journal.lua` that reads appended lines from a stored byte offset and resets to zero when the file is smaller than that offset. Verify `tests/bridge_journal_test.lua` reads two appended lines in order, ignores a partial last line, and resets after a truncation.
- [ ] 3.2 Add `scripts/tcm-control.lua` writing the snapshot through a temporary file and a rename, at most ten times per second, and only when a field changed. Verify a test with a fake clock writes once per interval and leaves no temporary file behind.
- [ ] 3.3 Dispatch the four commands in the loop, each inside `undo.run` with its label, and append one result line per command. Verify `tests/control_dispatch_test.lua` maps a successful stamp to 200, a missing target to 409, an unknown field to 422, and a drop-frame project to 409.
- [ ] 3.4 Guard against a second instance with a heartbeat in ExtState. Verify a test starts the loop twice and the second instance exits without writing a snapshot.
- [ ] 3.5 Start the control loop from the cue window through its registered action id. Verify in REAPER that closing the cue window leaves the loop running and one snapshot per 100 ms keeps arriving.

## 4. Bridge process

- [ ] 4.1 Add `tools/tcm-bridge.py` with `GET /state` and `POST /cue`, `POST /nudge`, `POST /target`, `POST /executor`, the bearer token, the stale rule, the 504 timeout, and no access-control headers. Verify `tests/bridge_test.py` starts the script against a temporary directory and asserts 200, 401, 409, 422, 503, and 504.
- [ ] 4.2 Add the Python test to `scripts/check.sh` as an optional stanza next to `shellcheck`. Verify `sh scripts/check.sh` runs it when `python3` exists and skips it cleanly when it does not.

## 5. Installer

- [ ] 5.1 Add the bridge stanza to `scripts/install.sh`: resolve `tools/runtime.path` or `python3`, require 3.9 or newer, generate the token once, write `tools/bridge.json`, and add `bridge ready`, `bridge python-missing`, or `bridge port-busy` to `install-report.txt`. Verify by running the installer and reading the report.
- [ ] 5.2 Add `tools/bridge.json` to `.gitignore`. Verify `git check-ignore -v tools/bridge.json` reports the rule and `git status` stays clean after an install.

## 6. Integration

- [ ] 6.1 Profile 300 frames with 1050 rows and 40 executors with the control loop running. Verify the loop stays under 1 ms p95 and the three layouts stay at or below their recorded p50 and p95 values.
- [ ] 6.2 Smoke-test in REAPER: stamp ten cues during playback on a latched executor, nudge five of them, create one executor from a request, and then undo once per command. Verify every time sits on a frame boundary and each undo removes exactly one command.

## Workflow follow-up

- Archive the change after the review requirements are satisfied.
- Note in `beat-grid` and `program-stems` that they share the interpreter path but do not start a resident process, and that ADR 0010 owns that boundary.
