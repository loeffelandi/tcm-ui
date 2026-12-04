# Spec Delta

## Purpose

Lets an external controller place, move, and target cues during a show over a local JSON API, and read back the state it needs to render its keys.

## ADDED Requirements

### Requirement: The bridge is the only network surface
The system MUST expose its control API from one resident process outside REAPER and MUST bind that process to `127.0.0.1`. REAPER MUST NOT open a listening socket and MUST NOT start a second resident process. The process MUST NOT read or write the project itself.

#### Scenario: The bridge listens on loopback
- **WHEN** the bridge is running
- **THEN** its port accepts connections on `127.0.0.1` only and the project file is not opened by that process

#### Scenario: No second resident process
- **WHEN** the user starts the bridge and the cue window
- **THEN** two processes exist: REAPER and the bridge

### Requirement: The bridge requires a token
Every request MUST carry the token that `scripts/install.sh` generated for this installation. A request without that token MUST be rejected with status 401 and MUST NOT change the project. The bridge MUST NOT send access-control headers.

#### Scenario: A request without a token
- **WHEN** a client posts a cue command without the token
- **THEN** the response is 401 and the project is unchanged

#### Scenario: The token from the install
- **WHEN** a client sends the token from `tools/bridge.json`
- **THEN** the request is accepted

### Requirement: The state snapshot is readable
`GET /state` MUST return the playhead timecode, the project frame rate, whether playback is running, the active project name, the resolved target executor, the last cue this API created or moved, and whether a write is allowed. A read MUST NOT change the project and MUST NOT open an undo step.

#### Scenario: The keys render from one read
- **WHEN** a client polls the state while the arrangement plays
- **THEN** the response carries the current playhead timecode, the frame rate, and `playing` true, and the project has no new undo entry

#### Scenario: No target is resolved
- **WHEN** no executor is latched and no track is selected
- **THEN** the state reports no target executor and reports that a write is not allowed

### Requirement: A command stamps a cue at the playhead
A cue command MUST create one cue item and one linked project marker on the target executor at the playhead position that is current when the command is executed. It MUST NOT use the position at the time the client sent the request.

#### Scenario: Stamped while playing
- **WHEN** playback is running, a client stamps a cue, and the playhead has advanced before the command runs
- **THEN** the cue sits at the later position and not at the position the client saw

#### Scenario: Stamped while stopped
- **WHEN** playback is stopped, the playhead is at `00:00:10:00`, and a client stamps a cue
- **THEN** the cue sits at `00:00:10:00` on the target executor

### Requirement: Cue times are frame-aligned
A cue time coming from the API MUST be rounded to the nearest frame boundary of the project frame rate. The API MUST NOT accept or return a time that falls between two frames.

#### Scenario: A time between frames
- **WHEN** the playhead sits between two frames and a client stamps a cue
- **THEN** the cue sits on the nearer frame boundary

#### Scenario: A nudge of one frame
- **WHEN** a client nudges a cue by one frame at 25 fps
- **THEN** the cue moves by exactly 0.04 seconds

### Requirement: A drop-frame project is refused
A project whose timecode runs in drop-frame MUST refuse a cue or nudge command with status 409 and MUST say that the frame rate is not supported. The system MUST NOT round to a grid that differs from the displayed timecode.

#### Scenario: Drop-frame is refused
- **WHEN** the project is set to 29.97 drop-frame and a client stamps a cue
- **THEN** the response is 409, no cue is created, and the message names the unsupported frame rate

#### Scenario: 25 and 30 work
- **WHEN** the project is set to 25 or 30 frames per second without drop-frame and a client stamps a cue
- **THEN** the cue sits on a frame boundary of that rate

### Requirement: A created cue follows the action's numbering
A cue created from the API MUST use the same cue number, cue name, command, fade, and delay rules as a cue created by the `TCM: New Cue` action. The API MUST NOT define its own numbering.

#### Scenario: The second cue on an executor
- **WHEN** an executor already holds one cue with a number and a client stamps a second cue on it
- **THEN** the new cue takes the next number that action would have chosen

### Requirement: The target executor is latched or selected
The target executor MUST be the latched executor while a latch is set. Without a latch it MUST be the first selected track of the active project. When neither exists the command MUST be rejected and MUST NOT create a cue.

#### Scenario: A latch wins over the selection
- **WHEN** `Main` is latched and the user has selected a track named `FX`
- **THEN** a stamped cue lands on `Main`

#### Scenario: The selection is the fallback
- **WHEN** no executor is latched and the user has selected the track `Main`
- **THEN** a stamped cue lands on `Main`

#### Scenario: Neither exists
- **WHEN** no executor is latched and no track is selected
- **THEN** the response is 409, no cue is created, and the message names the missing target

### Requirement: The latch reports a missing executor
When the latched executor no longer exists, the state MUST report no target executor and a write MUST be refused until a new latch is set or the latch is cleared. The system MUST NOT fall back to the selection while a latch is set.

#### Scenario: The latched track is deleted
- **WHEN** `Main` is latched, the user deletes the `Main` track, and a client stamps a cue
- **THEN** the response is 409, no cue is created, and the state no longer reports a target executor

### Requirement: A new executor can be created from the API
An executor command MUST add one folder track to the active project and MUST latch it. The track name MUST come from the request; without a name the system MUST use the smallest free name of the form `Executor <n>`. The command MUST NOT move an existing cue or change an existing executor.

#### Scenario: A new executor is latched
- **WHEN** a client creates an executor named `Wash` and then stamps a cue
- **THEN** the project has a folder track `Wash` and the cue lands on it

#### Scenario: The name is omitted
- **WHEN** the project has executors `Executor 1` and `Executor 3` and a client creates an executor without a name
- **THEN** the new folder track is named `Executor 2`

#### Scenario: A name is taken
- **WHEN** a folder track named `Wash` already exists and a client creates an executor named `Wash`
- **THEN** the response is 409, no track is added, and the message names the taken name

### Requirement: Nudge moves the current cue by whole frames
A nudge command with a signed frame count MUST move the current cue by exactly that many frames and MUST keep its marker id and marker name. The move MUST NOT be limited by the playhead.

#### Scenario: Five frames later
- **WHEN** a cue sits at `00:00:10:00` at 25 fps and a client nudges it by `+5`
- **THEN** the cue sits at `00:00:10:05` with the same marker id

#### Scenario: Off the project start
- **WHEN** a cue sits at `00:00:00:00` and a client nudges it by `-1`
- **THEN** the response is 422, the cue stays, and the message says the target time is invalid

### Requirement: Nudge to the playhead
A nudge command with the playhead as its target MUST move the current cue to the frame-aligned playhead position current when the command is executed.

#### Scenario: Snapped to the playhead
- **WHEN** a cue sits at `00:00:10:00`, the playhead is at `00:01:02:12` at 25 fps, and a client nudges the cue to the playhead
- **THEN** the cue sits at `00:01:02:12` with the same marker id

### Requirement: The nudge target is the selection or the last cue
The current cue for a nudge MUST be the cue item selected in the arrange view when exactly one cue item is selected. Without that selection it MUST be the last cue this API created or moved. When neither exists the command MUST be rejected.

#### Scenario: The arrange selection is the target
- **WHEN** the user selects one cue item in the arrange view and a client nudges
- **THEN** that cue moves

#### Scenario: The last stamped cue is the target
- **WHEN** a client stamps a cue, the user then clears the arrange selection, and a client nudges
- **THEN** the cue that was just stamped moves

#### Scenario: Nothing to nudge
- **WHEN** no cue item is selected and this API has not created or moved a cue
- **THEN** the response is 409, nothing moves, and the message names the missing cue

### Requirement: A stale snapshot is not shown as live
A response MUST report the snapshot as stale when REAPER has not written it for two seconds, and MUST NOT report a cue as the last cue while the snapshot is stale. A client MUST be able to distinguish a stale snapshot from a live one without comparing clocks.

#### Scenario: REAPER is closed
- **WHEN** the bridge is running and REAPER has been closed for longer than two seconds
- **THEN** the state reports the snapshot as stale and reports no playhead timecode

### Requirement: Each command is one undo step
Every command that changes the project MUST be exactly one undo step with a readable name. Undo MUST restore the cue, the marker, and the executor from before that command.

#### Scenario: Undo removes a stamped cue
- **WHEN** a client stamps one cue and the user then undoes once
- **THEN** that cue item and its marker are gone and earlier cues are unchanged

#### Scenario: Undo restores a nudged cue
- **WHEN** a client nudges a cue and the user then undoes once
- **THEN** the cue sits at its previous time with the same marker id

### Requirement: The command applies to the active project
A command MUST apply to the active project tab. A read MUST report the name of that project so a client can show which project it controls.

#### Scenario: Two tabs are open
- **WHEN** two project tabs are open, the second is active, and a client stamps a cue
- **THEN** the cue lands in the second project and not in the first

### Requirement: An unavailable bridge leaves the window unchanged
When the bridge is not running, or the installation has no usable interpreter, or the token file is missing, the cue window MUST behave as it does without this change. The system MUST report the bridge as unavailable and MUST NOT queue a command for later.

#### Scenario: The bridge is stopped
- **WHEN** the bridge is stopped and the user works in the cue window
- **THEN** the window creates, edits, and deletes cues as before and reports the bridge as unavailable

#### Scenario: The interpreter is missing
- **WHEN** no usable Python interpreter exists and the user runs `scripts/install.sh`
- **THEN** the theme, SWS, ReaImGui, and the cue scripts are installed, and the install report contains `bridge python-missing`

### Requirement: A rejected command reports why
Every rejected command MUST return a status code and one message that names the reason. The system MUST NOT change the project on a rejection and MUST NOT partially apply a command.

#### Scenario: A malformed request
- **WHEN** a client sends a cue command with an unknown field
- **THEN** the response is 422, the project is unchanged, and the message names the field

#### Scenario: REAPER does not answer
- **WHEN** a client sends a command and no result appears within 500 milliseconds
- **THEN** the response is 504 and the message says the outcome is unknown

#### Scenario: A port that is taken
- **WHEN** the configured port is already in use and the bridge starts
- **THEN** it exits without listening and the install report contains `bridge port-busy`
