# Design

## Context

See proposal.md for why. Relevant current state:

- ReaScript's embedded Lua has no socket module, no LuaFileSystem, and no JSON library. Standard `io`, `os`, and string functions are all that exist. Directory listing needs a shell, so it is not a per-frame option.
- Every write already goes through one host per Lua state, under `undo.run`, with a project snapshot cached by `GetProjectStateChangeCount`. Two scripts never share memory.
- `scripts/install.sh` downloads SWS 2.14.0.7 and ReaImGui 0.10.0.5, writes four loaders, registers four actions, and sets one global startup action. It has no Python story yet; `beat-grid` and `program-stems` propose one but are not implemented.
- `tcm-arrange.lua` is a second defer loop already, so a second loop is an established shape, not a new one.
- The archived frame-budget change measured 1050 rows: list p50 5.031 ms / p95 12.751 ms, side by side p50 19.495 ms / p95 21.459 ms, tabs p50 5.137 ms / p95 9.641 ms, slowest frame 29.577 ms.

## Goals / Non-Goals

**Goals:**

- One resident process, one port, one protocol, provisioned by the installer and removable without touching a project.
- Deck commands execute on REAPER's main thread, serialized with the window's own edits.
- The control loop's per-frame work stays under 1 ms p95 and never runs a full project scan.
- The whole wire format is pure and testable under plain `lua`, with no REAPER and no Python.

**Non-Goals:**

- A native extension, a socket in Lua, or threads inside REAPER.
- Supervising the bridge process: no launchd, systemd, or service wrapper.
- An MCP server, OSC, MIDI, or a published Companion module.
- Transport recording, fan-out to all executors, and per-request executor overrides.

## Decisions

### The bridge is stdlib-only Python, not the analysis runtime

`tools/tcm-bridge.py` uses only `http.server`, `json`, `secrets`, and `pathlib`. It needs Python 3.9 or newer and no third-party package, so it does not depend on `tools/.venv`, which belongs to an unimplemented change. The installer resolves an interpreter in this order: `tools/runtime.path` when it exists, otherwise `python3` from `PATH`. The resolved path, port, and token live in one file, `tools/bridge.json`, which is gitignored.

Alternative: reuse `tools/.venv` from `beat-grid`. Rejected. That environment does not exist until that change is implemented, and a control surface that only works after an unrelated audio feature ships is a dependency the show cannot carry.

### The control loop is its own script

`scripts/tcm-control.lua` is one more defer loop. It tails the command file, writes the state snapshot, and runs commands. The cue window starts it through `Main_OnCommand` on its registered action id and guards against a second instance with a heartbeat in project-independent ExtState. Closing the window does not stop it.

Alternative: drain the spool in the cue window's loop. Rejected. A closed window would silently disable the deck mid-show, and the failure would look like a bridge problem.

### The spool is append-only JSON lines

The bridge appends one JSON object per command to `tools/bridge-commands.jsonl`. The loop opens the file, seeks to its stored byte offset, reads complete lines, and advances the offset. On startup it seeks to the end, so commands from an earlier session are never replayed. When the file is smaller than the stored offset, the bridge restarted and truncated it, and the loop resets to zero. The bridge truncates on start, so the file never grows across sessions.

Alternative: one file per command. Rejected. Finding new files needs a directory listing, and stock Lua has none without spawning a shell per frame. Alternative: a named pipe. Rejected. `io.open` on a FIFO blocks the main thread, and a blocked REAPER is worse than a late cue.

### The state snapshot is a file written at 10 Hz

The loop writes `tools/bridge-state.json` at most ten times per second, and only when a field changed. It writes a temporary file and renames it, so a reader never sees a partial document. The snapshot carries a wall-clock `written_at`, and the bridge answers `stale` when it is older than two seconds.

A state read costs the loop a timecode format, a frame rate, a playhead, the selected track context, and the project name. It does not call `capture()`, so it never scans tracks or items.

### Frame alignment uses the project frame rate

Times are rounded to the nearest frame boundary, never truncated, so no systematic lead appears. The boundary is `round(time * rate) / rate`, with `rate` from the existing frame-rate module. That module maps 25 and 30 onto REAPER's presets and always writes `drop = 0`; non-drop at 25 or 30 is therefore the supported case. A project whose `projfrdrop` is set is refused with a message instead of being rounded to a grid that does not match its displayed timecode.

Alternative: read `projfrbase` locally and compute the boundary inline. Rejected. It duplicates a mapping the module already owns, and the duplicate is what drifts.

### The command response travels back through a second journal

The bridge appends a command with an `id` to `tools/bridge-commands.jsonl` and then tails `tools/bridge-results.jsonl` for a line with that `id`, for up to 500 ms. The loop appends one result line per command with the same `id`, the status, and the message. Both journals use the same rule: the writer truncates on its own start, the reader resets to zero when the file is smaller than its stored offset.

Alternative: answer `202 Accepted` and let the client poll the state. Rejected. A refused nudge would look like a successful one until the next poll, and a deck key has no place to show that ambiguity.

Alternative: one result file per command id. Rejected. Cleaning up abandoned files needs a directory listing, which stock Lua does not have.

### The target is resolved by name at command time

A latch stores the executor name, not a track handle, because handles go stale after a track is deleted or the project is reloaded. Resolution runs per command: explicit latch name among folder tracks, otherwise the first selected track through the existing context. A latch that no longer resolves is reported as missing and does not fall back.

### Each command is one undo step

`undo.run` wraps the command with `TCM: New cue`, `TCM: Nudge cue`, or `TCM: New executor`. A command that fails validation returns before the undo block opens, so a rejected command leaves no empty undo entry.

### The installer provisions, it does not supervise

`scripts/install.sh` finds an interpreter, generates the token once, writes `tools/bridge.json`, and records `bridge ready`, `bridge python-missing`, or `bridge port-busy` in the install report. It does not start the bridge and does not install a service. The operator or their controller host starts it.

Alternative: start it detached from the installer. Rejected. A detached process survives REAPER restarts and the show machine ends up with orphans and two ports.

### Performance budget

The frame path gains one file open, one seek, a usually empty read, and ten small writes per second. Budget: the control loop stays under 1 ms p95 per frame, measured over 300 frames in the same 1050-row, 40-executor profile, and the window's numbers in that profile must not regress. Detection is the measurement task, not review. The rule itself is ADR 0010.

## Risks / Trade-offs

- [A command arrives up to one defer tick late] → The cue is placed at the playhead at execution time, which the spec states. The operator corrects with a nudge of one or two frames.
- [REAPER is busy or blocked] → The bridge gives up after 500 ms and answers 504. The command file is still there and the loop will run it, so the client must treat 504 as "unknown outcome" and read the state before retrying.
- [Windows file locking] → The rename may fail while a reader holds the file. The loop retries on the next tick and keeps the last good snapshot. The bridge only opens the file for a read and closes it immediately.
- [The bridge dies and the deck looks broken] → The install report and the cue window both report the bridge as unavailable, and no command is queued.
- [Another process binds the port] → The bridge exits without listening and the report says `bridge port-busy`.
- [A latch outlives the real target] → The state reports no target, and a stamp is refused instead of landing on the wrong executor.
- [Two REAPER instances] → Each writes the same state file. The last writer wins and the deck controls whichever wrote last. This is a single-instance tool; the risk is accepted and documented.

## Migration Plan

New files only: the bridge script, the control loop, one test module, and the JSON files the installer writes. `reaper_host.lua` gains one creation path with an explicit executor; the existing action keeps calling the selected-track path, so no behaviour changes for it. Removing the change means deleting `scripts/tcm-control.lua` and the bridge stanza from the installer; no project is modified, because no project data is created by the bridge.

## Open Questions

None that change the spec. The exact retry count for a locked state file and the message wording for each rejection are settled during implementation.
