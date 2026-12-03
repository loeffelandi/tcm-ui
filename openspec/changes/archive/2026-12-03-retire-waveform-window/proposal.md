# Proposal

## Why

The first waveform window is no longer the editor. The cue list is. The main specs still require that window, and they still require its script to stay parked in the product.

## What Changes

- **BREAKING** The dockable waveform workspace is not part of the product. Opening REAPER does not show it, and no action opens it.
- The cue list no longer mentions that window. It does not have to stay parked, because it is not installed.
- The archived script under `archive/waveform-window/` is a copy of the draft. It is not a window the product opens.

## Capabilities

### New Capabilities

### Modified Capabilities

- `cue-workspace`: Remove the workspace. The capability is retired.
- `cue-editor`: The cue list no longer depends on a parked waveform window.

## Impact

- `openspec/specs/cue-workspace/spec.md` goes away.
- `openspec/specs/cue-editor/spec.md` drops the parked-window requirement and the sentence that the list opens without that window.
- The cue list, the new-cue action, and the install stay as they are.
- Open changes `beat-grid`, `program-stems`, and `arrange-executor-display` no longer treat the waveform window as the program-item chooser. Each of those changes resolves the program item itself: the first video item whose track is not timecode.
