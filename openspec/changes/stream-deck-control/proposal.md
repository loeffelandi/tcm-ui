# Proposal

## Why

A Stream Deck has to place and move cues while the arrangement plays, and show the operator the state on its keys: the playhead timecode, the target executor, the last cue. Nothing outside REAPER can reach the session today. The host is ReaScript Lua with no socket API, and every write goes through one defer loop with REAPER's main thread.

## What Changes

- A resident bridge process outside REAPER binds `127.0.0.1` and exposes a small JSON API. It never reads or writes the project. It serves a state snapshot that REAPER writes and accepts commands as appended lines in one journal file.
- A headless control loop inside REAPER drains that journal on `defer` and runs each command as one undo block through the existing host.
- Commands: stamp a cue at the playhead on the target executor, nudge the current cue by whole frames or to the playhead, latch or clear the target executor, and create a new executor folder track and latch it.
- State: playhead timecode, frame rate, playing flag, target executor, last cue, and whether a write is allowed right now.
- Cue times coming from the API are rounded to the nearest frame boundary of the project frame rate. The API accepts and returns no subframe times.
- The target executor is the latched one when a latch is set, otherwise the first selected track in REAPER. With neither, the command fails and says so.
- The nudge target is the cue items selected in the arrange view, otherwise the last cue this loop created or moved.
- Every failure degrades: without the bridge, without a usable interpreter, or without the token, the cue window behaves exactly as it does today and the keys report the bridge as unavailable. No command is queued for later.
- Out of scope: a native extension, MIDI or OSC, transport recording, stamping one cue on all executors at once, editing cue fields from the deck, publishing a Companion module, and the cue-window frame-time rework.

## Capabilities

### New Capabilities

- `deck-control`: the local JSON API, its state snapshot, the command set, target resolution, frame alignment, and the failure contract an external controller sees.

### Modified Capabilities

None. The cue window and the `TCM: New Cue` action keep their behaviour. The new command surface reuses the existing executor numbering rules instead of restating them.

## Impact

- New `tools/tcm-bridge.py` with no third-party packages, and a new `scripts/tcm-control.lua` defer loop registered by `scripts/install.sh`.
- `scripts/install.sh` gains a bridge stanza: it records the interpreter, generates the token, and writes `bridge ready`, `bridge python-missing`, or `bridge port-busy` into `install-report.txt`. A missing interpreter does not fail the install.
- `src/reaper_host.lua` gains an explicit-executor creation path beside `create_cue_at_cursor`, so a cue can be created on a resolved target instead of the selected track.
- The bridge adds work to the deferred loop. It has a per-frame budget and is measured in the existing 1050-row profile.
- `beat-grid` and `program-stems` keep their short-lived analysis sidecar. They share the interpreter path but not this process.
- No project data is created by the bridge itself. Removing the bridge leaves every project unchanged.
