# 9. A read never creates or deletes a marker

Date: 2026-12-03

## Status

Proposed

Related [2. One REAPER project is one song](0002-one-reaper-project-is-one-song.md)

## Context

A cue is one project marker and one media item. The cue list reads both on every refresh. A marker deleted in REAPER, or an item copied with its marker id, leaves the two stores disagreeing. Repairing that during the read would create or delete a marker before the user had seen the row, and the write would have no undo step of its own.

## Decision

A read never creates or deletes a marker. Repair is an explicit action and one undo step. The list keeps the row, marks it unlinked, and refuses edits until the user re-creates the marker. Rejected: reconcile during the scan. The cost is a stale row until the user repairs it.

A violation is a list or scan path that calls `AddProjectMarker2` or `DeleteProjectMarker`. The check is `tests/cue_host_test.lua`: deleting a marker leaves the row unlinked and creates nothing until `relink_cue`, which is one undo step. `src/cue_links.lua` does not call the host.

The rule covers the cue scan and the cue list. An explicit delete, re-create, or landing may still write markers. Moving legacy note fields writes item state and does not write a marker.

## Consequences

The list can show a row whose marker is gone. That row accepts no field, time, or color edit until the user re-creates the marker. A copied item is counted and does not become a second row. If re-create cannot add the marker, the row stays unlinked and the user is told the write failed. Nothing is cached for a marker that was not created.
