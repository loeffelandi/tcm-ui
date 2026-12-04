# 7. The cue window is a composition root over stateless domains

Date: 2026-12-03

## Status

Accepted

Supplemented by [14. Name the allowed module-level state](0014-name-the-allowed-module-level-state.md)

## Context

The cue window and the host each grew into one file that owns the bootstrap, the drawing, the storage, the scan, and the caches. A change in any of those has to be read against the whole file, and the rules for the snapshot and the undo block are easy to break. An event bus would hide who calls whom. A cache in each module would give the snapshot more than one owner. One file per host method would spread the same cache rules across many tiny files.

## Decision

The entry script is the composition root: it creates the ImGui context, the host, the `ui` table, and the loop, and it is the only place that wires them. Domain modules are stateless: data in, a value out, no module-level mutable table. The host façade is the only owner of the snapshot, the batch, and the follow caches. A domain module that changes the project returns a value; the façade decides whether to remember, invalidate, or batch.

The rejected alternatives are an event bus, a cache inside each module, and one module per host method. The cost is more files and explicit parameters on every call.

A violation is a `require("reaper_host")` under `src/cue_window/`, a module-level mutable table in a new domain or window module, or a host path with no fake-REAPER test. The check is a grep of those paths and `sh scripts/check.sh`.

## Consequences

Window code receives one `ui` table and does not reach past it for the host. Adding a host behaviour is a pure function plus a short method on the façade. The entry script and the façade stay readable in one sitting. A helper that two window modules need moves down into a pure module rather than a sideways require.
