# 15. A childless Main lands as a plain track

Date: 2026-12-04

## Status

Accepted

Supplements [3. An executor is a folder track](0003-an-executor-is-a-folder-track.md)

## Context

ADR 0003 represents an executor as one folder track. Landing creates a track named "Main" when the project has no executor; when that track has no children, the code resets `I_FOLDERDEPTH` to 0 so it does not swallow the next track, and `project_scan` treats any track carrying cue items as an executor. The executor-timeline scenario "No executor yet" still says landing creates a folder named "Main", which the code does not keep.

## Decision

A landed "Main" without executor children stays a plain track; the scan still reports it as an executor. An executor with children MUST be a folder track, as ADR 0003 says.

The rejected alternative is to force the folder state with sentinel depth corrections. It was rejected because REAPER's folder-depth bookkeeping is fragile and risks swallowing adjacent tracks. The cost of this rule is that "an executor is a folder" gains one documented exception, and tests and UI must accept a childless executor on a plain track.

A violation is a childless landed "Main" left as a folder, or an executor with children that is not a folder. A landing test asserts folder depth 0 for the childless "Main" and folder state once a child exists; a scan test asserts the executor is reported from a plain track carrying cue items.

## Consequences

Supplements ADR 0003. The landing-shape change updates the executor-timeline spec so the "No executor yet" scenario matches this rule.
