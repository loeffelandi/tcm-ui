# 5. Parse Lua before tests and keep luacheck optional

Date: 2026-12-03

## Status

Accepted

## Context

`scripts/check.sh` listed test files by hand and did not parse the entry scripts. A syntax error in an entry script reached REAPER. luacheck would report more, and it would be a new dependency whose style findings hide that syntax error.

## Decision

Every Lua file under `src/`, `scripts/`, and `tests/` is parsed before the tests run. A file named `tests/*_test.lua` is run because of that suffix. luacheck stays optional. Rejected: requiring luacheck before the parse pass. The cost is that style and undefined globals do not fail the check.

## Consequences

A syntax error fails the local check and CI. Adding a test file does not require an edit to the check script. Smoke tests stay out of that run because their names do not end in `_test.lua`. The check does not install luacheck. A violation is a syntax error that `sh scripts/check.sh` does not report, or a new `*_test.lua` that the script does not run.
