# Design

## Context

See proposal.md for why. The cue list in `scripts/tcm-cues.lua` is the editor the install registers. The waveform draft lived in `scripts/tcm-ui.lua`, `src/session.lua`, and `src/program_item.lua`. Those files are already under `archive/waveform-window/`. `src/script_root.lua` finds the checkout by `src/reaper_host.lua`. Peak and item-list helpers that only the window called are gone from the host.

## Goals / Non-Goals

**Goals:**

- The main specs stop requiring a window the product does not open.
- The cue list requirement no longer names that window.

**Non-Goals:**

- Restoring the window as a runnable script.
- A new program-item chooser. `beat-grid`, `program-stems`, and `arrange-executor-display` each use the first video item whose track is not timecode. A track is timecode when its name begins with "TC" or contains "LTC" as a word.

## Decisions

### Retire the workspace capability

The delta removes every `cue-workspace` requirement. The change metadata sets `retire_capabilities: true`, so archive deletes `openspec/specs/cue-workspace/spec.md` instead of leaving an empty requirements section.

Alternative: keep the spec and mark the window optional. Rejected. The product does not open it, and an optional window would still be a requirement.

### The archive is not on the load path

The draft files stay in `archive/waveform-window/`. Scripts do not `require` them, and the install does not register `tcm-ui.lua`.

Alternative: delete the draft. Rejected. The first window is kept as a copy, off the product path.

### Later changes choose the program item themselves

Nothing stores a manual program id. A change that needs the song uses the first non-timecode video item. A timecode item is never that item.

Alternative: keep the extstate key `program-item` and the workspace as its writer. Rejected. There is no workspace to write the key.

## Risks / Trade-offs

- [An open change still says the workspace draws the program item] → Those three changes are edited in the same pass so their program item is the automatic video item.
- [The archived script cannot be run from `src/`] → That is the point of the archive. Restoring it would be a new change.

## Migration Plan

Archive this change so the main specs drop `cue-workspace` and the parked-window requirement. The cue list and the install do not change. No project file is rewritten.
