# Proposal

## Why

The marker-tracks main spec describes a track≠executor assignment model — unique track names, markers assigned to tracks, delete refusal — that contradicts accepted ADR 0003 (an executor is a folder track) and has no implementation or tests in the current tree. It misleads readers and reviews about how the system works.

## What Changes

- Remove the marker-tracks capability: all six requirements are retired. The current executor model lives in executor-timeline; executor color behavior lives in executor-timeline and cue-editor.
- No code changes.

Out of scope: executor-timeline, cue-editor, and every other spec; no observable behavior changes.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `marker-tracks`: remove all requirements; the capability is retired.

## Impact

- `openspec/specs/marker-tracks` is removed by `openspec archive`.
- ADR 0003 and executor-timeline become the single written model for tracks and executors.
