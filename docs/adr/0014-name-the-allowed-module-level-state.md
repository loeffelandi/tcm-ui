# 14. Name the allowed module-level state

Date: 2026-12-04

## Status

Accepted

Supplements [7. The cue window is a composition root over stateless domains](0007-the-cue-window-is-a-composition-root-over-stateless-domains.md)

## Context

ADR 0007 requires stateless domain modules with no module-level mutable tables. The tree keeps an edit-session registry (`src/edit_session.lua`), an open-field closure counter (`src/cue_window/editing.lua`), and per-frame caches (`src/cue_list.lua`: visible, index, clash, display). ADR 0011 sanctions the display cache; the other tables are unrecorded exceptions, and the tension between the two ADRs is unresolved in writing.

## Decision

ADR 0007's stateless rule stays for domain logic. This ADR inventories the allowed module-level state: the token-keyed edit-session registry, the open-field closure counter, and the per-frame visible/index/clash/display caches in `cue_list`. Every entry must be resettable and must not outlive its project or token lifetime. A new module-level mutable table requires a new ADR that amends this inventory.

The rejected alternative is to move all of this state into the host façade. It was rejected because the state is UI-lifecycle-local, and threading it through the host adds parameter noise without an observable gain. The cost of this rule is that the inventory must be kept current at review time.

A violation is a module-level mutable table in `src/` that the inventory does not name. A source-grep test pins the inventory (files and table names); a new table fails the test until a new ADR extends the inventory.

## Consequences

Supplements ADR 0007 and resolves its tension with ADR 0011 in writing. The caches keep their ADR 0011 budget; the registry and counter gain an explicit owner and a reset rule.
