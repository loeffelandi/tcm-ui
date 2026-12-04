# 3. An executor is a folder track

Date: 2026-12-02

## Status

Accepted

Supplemented by [15. A childless Main lands as a plain track](0015-a-childless-main-lands-as-a-plain-track.md)

## Context

One cue list is easier to read in the arrange view when its cues can sit on more than one row. The marker that Timecode Mate reads still has a single executor.

## Decision

An executor is a REAPER folder track. A sub-track inside it is only an overview row. The folder name is the Timecode Mate executor. Rejected: the sub-track name is the executor.

## Consequences

Drums and Other can be rows under Main, and collapsing the folder is the overview. Cues on those rows sync to markers that use Main, not the row name. A sub-track cannot name a different executor.
