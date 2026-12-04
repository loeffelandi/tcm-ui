# 10. One resident bridge owns the network; REAPER polls it

Date: 2026-12-03

## Status

Accepted

Related to the control bridge budget [6. Per-frame cue work follows the visible rows](0006-per-frame-cue-work-follows-the-visible-rows.md)

## Context

ReaScript's embedded Lua 5.4 has no socket module, and SWS and ReaImGui expose no listener. Anything outside REAPER therefore needs a second process. Three features want one: a Stream Deck has to place and move cues and read state back, and `beat-grid` and `program-stems` already start short-lived analysis processes. Without a rule, each feature grows its own port and its own start logic. A command arrives at most one defer tick after it was sent, which is about one frame at show rates.

## Decision

Network listeners live in exactly one resident process outside REAPER. ReaScript never opens a socket and never starts a second resident process.

The bridge binds `127.0.0.1`, requires a token generated at install, and never reads or writes a project. It exchanges two append-only journals with REAPER: a command journal it writes and a result journal it reads. A headless control loop tails the command journal on `defer`, so every command runs on REAPER's main thread, serialized with the window's own edits, inside one undo block, under the same write guards as the window.

Rejected: a native C++ extension hosting the socket in-process. It saves one process and about one frame, and costs a rewrite of the window, the scan, and the domain modules, a build matrix for macOS and Windows, and a test suite that runs today without REAPER. Rejected: one sidecar per feature. The analysis changes start a process per job and let it exit; a resident listener has a port, a lifecycle, and a restart path, and three of those are three failure modes.

Detection. A change that adds a listening socket to Lua, or a second resident process, violates this. The measurable part is the frame path: the control loop must stay under 1 ms p95 over 300 frames in the 1050-row, 40-executor profile, whose recorded baseline is list p50 5.031 ms / p95 12.751 ms, side by side p50 19.495 ms / p95 21.459 ms, tabs p50 5.137 ms / p95 9.641 ms, slowest frame 29.577 ms. The install report carries `bridge ready`, `bridge python-missing`, or `bridge port-busy`.

Scope. Every feature that needs a local network surface. The analysis runtime stays outside this rule: one virtualenv at `tools/.venv` and one interpreter path in `tools/runtime.path`, shared, started per job and not resident. A project that runs drop-frame timecode is outside this decision; those commands are refused.

## Consequences

The Stream Deck feature needs no native build and no compiled artifact. A command lands up to one defer tick late, so cue placement is frame-aligned and corrected by a nudge rather than by transport accuracy. The two journals are an interface both sides have to keep compatible, and a stale result has to be ignored rather than matched to a new command. When the bridge is not running, the cue window behaves as it does today and reports the bridge as unavailable; no command is queued.

Removing the bridge touches no project, because the bridge creates no project data. The decision expires when the frame path can no longer carry it: if the control loop cannot stay under 1 ms p95, or if any layout exceeds its recorded profile at 1000 cues, the socket moves into a native extension and a new ADR replaces this one.
