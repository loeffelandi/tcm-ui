# Spec Delta

## REMOVED Requirements

### Requirement: A track is not an executor
**Reason**: Contradicts accepted ADR 0003 (an executor is a folder track); the assignment model was never implemented in the current tree.
**Migration**: The executor model is specified in executor-timeline.

### Requirement: One executor per track
**Reason**: Part of the retired assignment model; an executor is a folder track, not an assignment on a track.
**Migration**: See executor-timeline, "An executor is a folder track".

### Requirement: Track names are unique
**Reason**: No name-uniqueness rule exists in the implementation; REAPER allows duplicate track names and the executor model does not need uniqueness.
**Migration**: Executor names come from folder track names as specified in executor-timeline.

### Requirement: A marker belongs to at most one track
**Reason**: Markers are project-level in the current model; cues are items on executor tracks and link markers by id.
**Migration**: See executor-timeline, "A cue is an item on an executor track" and "Sync writes one marker per cue".

### Requirement: Marker color follows the track
**Reason**: The track-assignment color model was never implemented; executor color is set through the cue window and ExecConfig.
**Migration**: Executor color behavior is specified in executor-timeline and cue-editor.

### Requirement: A track with markers cannot be deleted
**Reason**: No delete-refusal exists in the implementation; cue deletion and marker cleanup follow the sync rules instead.
**Migration**: See executor-timeline, "Deleting a cue deletes its marker".
