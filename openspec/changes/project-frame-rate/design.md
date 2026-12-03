# Design

## Context

See proposal.md for why the rate belongs on the cue list. `host.frame_rate()` already returns `TimeMap_curFrameRate`. The timecode readout uses that value, or 30 when it is missing. `GetSetProjectInfo` with `PROJECT_FPS` reads 0 and does not change the rate on REAPER 7.86.

On the open project, `SNM_SetIntConfigVar("projfrbase", 25)` together with `SNM_SetIntConfigVar("projtimemode2", 2)` made `TimeMap_curFrameRate` return 25. Restoring `projfrbase` to 30 and `projtimemode2` to 5 made it return 30 again. The project was not saved. `reaper.ini` already has `projfrbase=30` and `projtimemode2=5`.

The fps preset in the project `TIMEMODE` line is 2 for 25 fps and 5 for 30 fps. Both are non-drop (`projfrdrop` 0).

## Goals / Non-Goals

**Goals:**

- One Framerate control on the cue list toolbar.
- A pure mapping from 25 and 30 to the two integers the host writes.
- A missing or non-positive rate becomes 30 once, when the list reads it. An existing positive rate is left alone.

**Non-Goals:**

- 23.976, 24, 29.97, drop frame, or any rate other than 25 and 30 as a choice.
- Changing the ruler unit, the cue-list time format, or the project offset.
- Editing `reaper.ini` by hand, or selecting a theme.
- An icon for the control. The icon change names its own controls.
- An ADR. The rejected API is recorded here.

## Decisions

### Write the two SWS config values

The host sets `projfrbase` to 25 or 30, `projtimemode2` to 2 or 5, and `projfrdrop` to 0, then calls `UpdateTimeline`. `GetSetProjectInfo("PROJECT_FPS")` was tried and left the rate at 30, so it is not the writer.

A pure module returns `{ base, preset, drop }` for 25 and 30 and returns nothing for any other number. The module does not contain the substring `reaper`. The host is the only place that calls SWS.

The cue list wraps a user choice in an undo block named `TCM Framerate`, the same shape as `TCM Event anlegen`.

### The toolbar shows the live rate

A combo labeled Framerate sits with the existing toolbar. Its closed label is the project's current rate, including 24 when that is the project rate. The menu items are 25 and 30. Choosing one calls the host. The list does not call the setter on later frames.

When the read rate is missing or not positive, the list sets 30 once.

### Cue times stay seconds

The setter does not walk items or markers. The smoke checks one cue time and one marker name before and after a 25/30 round trip, then leaves the project at the rate it started with.

## Risks / Trade-offs

- [The SWS keys are also the keys in `reaper.ini`] → The smoke restores the starting rate. Apply checks those two ini values before and after the round trip. If a choice of 25 also changes the machine default, the smoke's restore puts 30 back, and the note in the apply result says so. This change does not add a separate ini write.
- [SWS is missing] → The host returns false and the control keeps showing the last read rate. The unit test does not need SWS.
- [An undo block around SWS may be empty] → The block is still opened, so the action is named if REAPER records it.

## Migration Plan

No stored TCM data changes. A project already at 25 stays at 25 until the user chooses 30. Rollback is choosing the previous rate, or undo if REAPER recorded the block.
