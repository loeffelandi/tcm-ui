# 2. One REAPER project is one song

Date: 2026-12-02

## Status

Accepted

Supplemented by [8. The cue window stays on the project it opened](0008-the-cue-window-stays-on-the-project-it-opened.md)

Related to [9. A read never creates or deletes a marker](0009-a-read-never-creates-or-deletes-a-marker.md)

## Context

CuePoints keeps several songs in one document and switches the waveform. REAPER already has a document: the project file. Markers, media, and the track assignment all belong to that project. A show in this tool is prepared one song at a time.

## Decision

The open REAPER project is one song. Marker tracks are lanes of that song. Another song is another project file. Rejected: several songs inside one project, switched from a song list in the window.

## Consequences

The window has no song list and no song switch. A set of songs is a set of project files, and moving between them is opening another project. A medley that should be one timeline is one project, not several songs inside it.
