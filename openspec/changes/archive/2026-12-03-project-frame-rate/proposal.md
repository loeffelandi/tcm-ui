# Proposal

## Why

The project frame rate is a REAPER project setting. Switching a Timecode Mate song between 25 and 30 frames means opening Project Settings. The cue list is already the place where that song is edited, so the rate belongs there.

## What Changes

- The cue list shows the open project's frame rate.
- The user can set that rate to 25 or to 30 from the cue list.
- Both choices are non-drop.
- Setting the rate does not move cues, markers, or item times, and does not rewrite marker names.
- A project that reports no positive frame rate is 30. Opening the cue list does not replace a rate the project already has.
- The readout that already uses the project frame rate, or 30 when the project has none, stays as it is.

## Capabilities

### New Capabilities

- `project-frame-rate`: Show and set the open project's frame rate from the cue list, with 25 and 30 as the choices and 30 when the project has none.

### Modified Capabilities

## Impact

- The cue list window gains one control.
- The host reads and writes the open project's frame rate.
- Cue times stay in seconds. The REAPER ruler and the existing timecode readout follow the rate the user set.
- SWS is required to write the rate. This machine already reports 30 as both the open project and the REAPER default. The change does not edit `reaper.ini`.
