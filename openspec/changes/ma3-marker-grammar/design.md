# Design

## Context

`marker_syntax.parse_ma3` walks whitespace-separated words and calls `pair_sides` on every word. `pair_sides` accepts any two numeric sides, so the first `number/number` anywhere in the name becomes fade and delay. `write_ma3` appends the pair only when one side is set. `marker_landing.plan` calls `syntax.parse`, which is the grandMA2 parser. `executor_timeline.plan` calls `syntax.write`, which is the grandMA2 writer. `reaper_host` never passes `host.syntax()` into either planner.

## Goals / Non-Goals

**Goals:**

- A grandMA3 cue name that contains `number/number` survives a read and a write.
- Landing reads and sync writes the syntax the project selected.
- The grandMA2 paths keep their current behavior.

**Non-Goals:**

- Changing the grandMA2 grammar.
- Escaping slashes in names. The Timecode Mate grammar has no escape.
- Rewriting existing markers when the syntax setting changes. `Switching syntax rewrites cue markers` already covers that.

## Decisions

**1. The pair is stripped before the token walk.**
`parse_ma3` trims the name, matches an optional trailing `number/number` token, removes it, and parses the rest as today. Only the last whitespace-separated token can become the pair. A pair before it stays in the cue name.
Alternative rejected: teaching `pair_sides` about position inside the loop. The loop does not know whether more tokens follow, so it would need a second pass anyway.

**2. An ambiguous name gets a trailing `0/0`.**
`write_ma3` checks whether the cue name's last token has the pair shape. When it does and both fade and delay are empty, the writer appends `0/0`. Reading that name gives the original cue name with empty fade and delay. The pair helper is shared, so the reader and writer agree on the shape.
Alternative rejected: refusing the write. It blocks a legitimate name and forces a rename for a formatting detail. Alternative rejected: escaping the slash. Timecode Mate has no escape and would read the backslash as part of the name.

**3. The dialect is a parameter with a grandMA2 default.**
`syntax.parse_for(name, id, dialect)` picks the parser. `marker_landing.plan` and `executor_timeline.plan` take a dialect as their last argument and fall back to grandMA2 when it is missing, so existing tests and callers keep working. `reaper_host.land_markers` and `sync_executors` pass `host.syntax()`.
Alternative rejected: reading the syntax inside the pure planners. It would couple them to the host and break the no-`reaper` rule in the tests.

## Risks / Trade-offs

- A name that is only a pair (`1/2`) reads as fade 1 and delay 2 with an empty name → the writer's `0/0` rule prevents it from being written that way; a hand-written marker with that name is still ambiguous. Documented by the spec.
- A pair in the middle of a name now stays in the name, so a project that relied on "first pair wins" parses differently → that behavior was never specified and silently lost name text; the new rule is the safer reading.
- Landing under grandMA3 now keeps fade and delay, so an MA3 landing creates different item fields than before → intended, covered by a scenario.

## Migration Plan

No data migration. Landing and sync apply the selected syntax on their next run. A rollback is a revert.

## Open Questions

None.
