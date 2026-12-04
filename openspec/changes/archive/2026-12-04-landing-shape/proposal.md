# Proposal

## Why

Landing creates "Main" when no executor exists, then resets it to a plain track while it has no children so it does not swallow the next track; the scan still reports it as an executor. The executor-timeline spec says landing creates a folder and an executor is always a folder. ADR 0015 supplements ADR 0003 and documents the childless exception; the spec must match.

## What Changes

- Modify "An executor is a folder track": an executor with child tracks MUST be a folder; a childless landed executor track MAY stay plain and MUST still be reported as an executor.
- Modify the "No executor yet" landing scenario: landing creates a track named "Main" that stays plain while it has no children.
- Add tests pinning folder depth 0 for the childless "Main", folder state once a child exists, and the scan reporting a plain track with cue items as an executor.

Out of scope: landing positions and links, sync, item lengths, and any behavior change beyond what the tests pin — the code already behaves this way; this change reconciles the spec and pins it.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `executor-timeline`: the folder rule gains the childless exception; the "No executor yet" scenario matches it.

## Impact

- Tests: `tests/marker_landing_test.lua`, `tests/project_scan_test.lua`.
- ADRs: 0015 supplements 0003 (already created and linked).
