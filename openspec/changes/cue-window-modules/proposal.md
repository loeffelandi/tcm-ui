# Proposal

## Why

Two files carry most of the product. `scripts/tcm-cues.lua` (about 1800 lines) holds the bootstrap, all UI state, theme handling, icon painting, toolbar, table, menus, undo wrappers, and the deferred loop. `src/reaper_host.lua` (about 1400 lines) holds the storage codec, the project scan, marker and item writes, executor folders, follows, hover, theme buttons, and the public API. Every change touches both, and the rules that keep them consistent — snapshot validity, batch scope, marker ownership, undo blocks — are learned by reading the whole file. The review found bugs that came exactly from that coupling.

## What Changes

- `scripts/tcm-cues.lua` becomes the composition root: root discovery, requires, context and state creation, the `loop`, layout dispatch, and error handling. Target: under 350 lines.
- The window body moves into `src/cue_window/` modules: `state.lua` (selection, edit buffers, filters, layout), `theme.lua` (theme roles, icons, colours), `toolbar.lua` (search, filter, layout, live, jump, help, settings), `table.lua` (rows, cells, executor cell, delta and time), and `menus.lua` (row menu, colour picker, rename and number, delete). They receive one explicit `ui` table and keep no module-level mutable state.
- `src/reaper_host.lua` becomes the façade and the only owner of the snapshot, batch, and caches. Domain logic moves into stateless modules: `src/cue_fields.lua` (codec and item fields), `src/project_scan.lua` (tracks, items, markers, program item), `src/arrange_follow.lua` (pure follow plans), and `src/executor_tracks.lua` (folders, modes, icons, colours).
- No observable behaviour changes. The existing `cue-editor`, `executor-timeline`, `marker-syntax`, and `project-frame-rate` specs stay the contract. A bug found on the way gets its own change.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

- `scripts/tcm-cues.lua`, new `src/cue_window/*`, `src/reaper_host.lua`, new `src/cue_fields.lua`, `src/project_scan.lua`, `src/arrange_follow.lua`, `src/executor_tracks.lua`.
- Tests: new unit tests for the pure modules, fake-REAPER tests for the host façade.
- Precondition: the fake-REAPER harness and the parse pass from `repo-hygiene`. Each stage is a separate commit with `sh scripts/check.sh` green.
- This change is a refactor and declares `skip_specs: true`.
