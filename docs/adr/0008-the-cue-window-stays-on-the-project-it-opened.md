# 8. The cue window stays on the project it opened

Date: 2026-12-03

## Status

Accepted

Supplements [2. One REAPER project is one song](0002-one-reaper-project-is-one-song.md)

Supplemented by [12. The host addresses the bound project by handle](0012-the-host-addresses-the-bound-project-by-handle.md)

## Context

ADR 0002 says one REAPER project is one song. The cue window reads and writes that song through project 0. REAPER can keep another project open in a second tab, and the active tab can change while the window is open. Following that tab would edit a song the window does not show. Every host call already addresses project 0, so following the tab would mean threading a project handle through the adapter.

## Decision

The cue window stays bound to the project it opened, the project at index 0. It does not follow the active tab. While another tab is active it does not write, and it says which project it edits. A missing `EnumProjects` leaves the window bound.

The rejected alternative is to follow the active tab. The cost of this rule is that editing stops until the operator returns to the bound project, and a pending cell is written to that project rather than to the tab in front.

A violation is a write that runs while the active project is not the bound one, or a window that retargets itself when the tab changes. `tests/bound_project_test.lua` refuses a marker add on the other tab and allows it again when the bound project returns.

## Consequences

The operator switches back to the bound project to edit. The host keeps addressing project 0. A later change that wants the window to follow a tab replaces this rule and threads a project handle through the host. Rollback is a revert of the change; nothing is migrated.
