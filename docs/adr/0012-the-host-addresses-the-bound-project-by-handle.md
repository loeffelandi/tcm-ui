# 12. The host addresses the bound project by handle

Date: 2026-12-04

## Status

Accepted

Supplements [8. The cue window stays on the project it opened](0008-the-cue-window-stays-on-the-project-it-opened.md)

## Context

ADR 0008 binds the cue window to the project at index 0 and assumed that every host call addressing project 0 reaches that project. In the REAPER API a project argument of 0/NULL means the active project tab, not the project at index 0. A code review verified the consequence: with another tab in front, the capture scans that tab, and the flush permit (`flush_bound`) writes pending cell edits into the front tab. The test fake hardwires `EnumProjects(0)` to the bound project, so no test can see the difference.

## Decision

The host captures the bound `ReaProject` handle when the window opens (`EnumProjects(0)`) and passes that handle, never the literal 0, to every REAPER read and write that targets the bound project. The binding rule of ADR 0008 stays: while another tab is active the window keeps showing the bound project and refuses writes.

The rejected alternative is to keep the literal 0 and freeze reads and flush while another tab is active. It was rejected because the window would show stale cues while its banner claims to show the bound project. The cost of this rule is that the handle must be threaded through the host façade and every call site once, and the fake must model the active project separately from index 0.

A violation is a host call that passes the literal 0 for the bound project, or a read/write that lands in the active tab while it is not the bound project. A test with a different active tab asserts that the capture reads the bound project and that a flushed edit never reaches the active project. When `EnumProjects` is missing the handle cannot be captured; the window stays bound and the host falls back to project 0, the single-tab assumption of ADR 0008.

## Consequences

ADR 0008's premise is corrected; its binding rule is preserved. The fake gains active-project semantics, which also strengthens `tests/bound_project_test.lua`. Rollback is a revert of the change; nothing is migrated.
