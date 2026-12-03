# marker-tracks Specification

## Purpose

Marker tracks are the rows a user marks on. Each track has its own name and color, and an executor is only an assignment on that track.

## Requirements

### Requirement: A track is not an executor
The system MUST store a marker track and an executor as different values. A track MUST have a non-empty name and a color. The executor MUST be optional.

#### Scenario: Two tracks share one executor
- **WHEN** tracks "Snare" and "Kick" are both assigned the executor "Drums"
- **THEN** each track keeps its own name and color, and both report the executor "Drums"

#### Scenario: A track has no executor
- **WHEN** a track has no executor assignment
- **THEN** the track reports no executor

### Requirement: One executor per track
The system MUST store at most one executor on a track. Setting a new executor MUST replace the previous one.

#### Scenario: Replacing the executor
- **WHEN** the executor of track "Snare" is "Drums" and the user sets it to "Perc"
- **THEN** the track reports only the executor "Perc"

### Requirement: Track names are unique
The system MUST reject a track name that is empty or already used by another track in the project. The existing track MUST stay unchanged.

#### Scenario: Duplicate name
- **WHEN** a track named "Snare" exists and the user names another track "Snare"
- **THEN** the system rejects the name and the other track is not renamed

### Requirement: A marker belongs to at most one track
The system MUST place a marker on at most one track. A marker that the user has not assigned MUST stay unassigned. Reading a project MUST NOT invent a track for an existing marker.

#### Scenario: Add a marker on a track
- **WHEN** the user adds a marker on track "Snare"
- **THEN** that marker is listed on "Snare" and on no other track

#### Scenario: Mr24 markers stay unassigned
- **WHEN** the 40 markers from `docs/Mr 24h/Mr24.RPP` are read and the user has assigned no tracks
- **THEN** each of those markers reports no track

#### Scenario: Move a marker
- **WHEN** the user moves a marker from track "Snare" to track "Kick"
- **THEN** the marker is listed on "Kick" and is no longer listed on "Snare"

### Requirement: Marker color follows the track
When a marker has a track, the system MUST set the REAPER marker color to that track's color. Changing the track color MUST update every marker on that track. A marker with no track MUST keep the color stored in the project.

#### Scenario: New marker takes the track color
- **WHEN** the user adds a marker on a track whose color is green
- **THEN** the REAPER marker color is green

#### Scenario: Recolor the track
- **WHEN** the user changes a track's color from green to blue
- **THEN** every marker on that track has the color blue

#### Scenario: Unassigned Mr24 colors stay as stored
- **WHEN** the Mr24 markers are read and none is assigned to a track
- **THEN** marker 1 keeps color 8 and the other 39 markers keep color 0

### Requirement: A track with markers cannot be deleted
The system MUST refuse to delete a track that still has markers. The markers MUST remain on that track.

#### Scenario: Delete a populated track
- **WHEN** track "Snare" has at least one marker and the user deletes the track
- **THEN** the system refuses the deletion and the markers stay on "Snare"

#### Scenario: Delete an empty track
- **WHEN** track "Snare" has no markers and the user deletes the track
- **THEN** the track is removed
