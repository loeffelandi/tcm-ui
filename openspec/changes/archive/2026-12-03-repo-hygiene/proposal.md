# Proposal

## Why

The checks run 15 hand-listed test files and never parse the five entry scripts; a syntax error in `tcm-cues.lua` reaches REAPER. Eight smoke tests are orphaned, hard-code `/Users/Software/TCM-UI`, and assert German UI strings that no longer exist. Large parts of two test files grep source text instead of behaviour. CI runs only on `main`. Dead modules (`marker_tracks`, `timecode`), a retired prototype, five copies of the bootstrap, and three colour-packing implementations remain in the tree. The working tree also carries untracked assets that tests and the installer already need.

## What Changes

- `scripts/check.sh` parses every Lua file under `src/`, `scripts/`, and `tests/` before it runs tests, discovers `tests/*_test.lua` instead of a hand list, and runs `shellcheck` when it is installed.
- CI runs on every push and pull request, offers a manual run, and uses the same Lua and tools as the local check.
- A small test harness provides `fail`/`eq` and a fake REAPER table for host-level tests. Behaviour tests replace source-text assertions where the logic can move into a pure module.
- The Mr24 fixture moves from `src/` to `tests/fixtures/`.
- Smoke tests are either revived with a documented manual runner and relative paths, or removed. Stale German assertions go either way.
- Dead modules, the retired waveform prototype, unused host and view exports, and duplicate bootstrap and colour logic are removed or consolidated.
- Untracked assets that tests and the installer need move into the same commit as the change that uses them.

## Capabilities

### New Capabilities

### Modified Capabilities

## Impact

- `scripts/check.sh`, `.github/workflows/check.yml`, `tests/*`, `scripts/*.lua`, `src/script_root.lua`, `src/cue_color.lua`.
- Deletions: `src/marker_tracks.lua`, `src/timecode.lua`, their tests, `archive/waveform-window/`.
- No product behaviour changes; this change carries `skip_specs: true`.
