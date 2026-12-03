# Proposal

## Why

The grandMA3 parser treats any `number/number` word as a fade/delay pair. A cue named "Hit 1/2" loses "1/2" from its name and silently gains fade 1 and delay 2. Landing and sync parse and write grandMA2 names even when the project chose grandMA3, so a landing under grandMA3 drops fade and delay and a sync would rewrite grandMA3 markers as grandMA2.

## What Changes

- The grandMA3 fade/delay pair is read only from the last whitespace-separated token. A numeric pair before that point stays part of the cue name.
- A grandMA3 name whose cue name ends in a numeric pair is written with a trailing `0/0` when no fade or delay is set. That keeps the name unambiguous and round-trips.
- Landing and sync use the project's selected syntax instead of always grandMA2.

## Capabilities

### New Capabilities

### Modified Capabilities

- `marker-syntax`: grandMA3 names parse without losing a cue-name pair, and writing disambiguates a name that ends in one.
- `executor-timeline`: landing and sync follow the selected syntax.

## Impact

- `src/marker_syntax.lua`: `pair_sides`, `parse_ma3`, `write_ma3`, and a dialect-aware parse entry point.
- `src/marker_landing.lua`: `plan` takes the dialect and parses with it.
- `src/executor_timeline.lua`: `plan` takes the dialect and writes with it.
- `src/reaper_host.lua`: `land_markers` and `sync_executors` pass `host.syntax()`.
- `tests/marker_syntax_test.lua` and `tests/executor_timeline_test.lua` gain cases for pairs in a name and for grandMA3 landing and sync.
