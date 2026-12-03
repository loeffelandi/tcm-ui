---
name: decision-hygiene
description: Triage whether a change needs an ADR, a spec, or only a task, and interrogate it for unwritten rules before planning or reviewing. Use when writing or reviewing an ADR, an OpenSpec proposal, spec, or design, or a change that touches ownership, state, persistence, caches, undo, failure handling, performance, or external side effects.
license: MIT
metadata:
  author: tcm-ui
  version: "1.0"
---

# Decision hygiene

Use this skill before an ADR, before a spec or design, and during review. Its job is to turn implicit rules into checkable ones. It asks questions; it does not invent answers. When a question changes observable behavior or the acceptance criteria and you cannot answer it from the code or the conversation, stop and ask the user.

## 1. Triage

Answer four questions in one sentence each:

1. Is it observable from outside? → **Spec**.
2. Is it a durable rule with a rejected alternative and a cost? → **ADR**.
3. Is it only a step toward the result? → **Task**.
4. Is it a bug against an existing rule? → **Fix and test**, no new artifact.

If two answers are yes: the rule goes into the spec, the rationale and the rejected alternative into the ADR, the work into the task. An ADR without a spec is a decision, not yet work. A spec without a scenario is a wish.

## 2. The ADR gate

An ADR is only a decision when a reviewer can detect a violation. Answer all ten:

1. **Rule:** Which sentence should hold for reviewers from now on?
2. **Invariant:** What must always be true? What breaks concretely if it is violated?
3. **Alternative:** What was seriously considered, and why was it rejected?
4. **Cost:** What does the rule cost in performance, complexity, UX, or maintenance?
5. **Scope:** Which modules, projects, or file types does it cover, and where does it end?
6. **Detection:** How is a violation found — test, check, measurement, or review question?
7. **Reversibility:** What does a rollback cost? Is there a migration path?
8. **Failure case:** What happens when the rule cannot be followed?
9. **Owner:** Who decides on a change to the rule?
10. **Expiry:** When does it become obsolete, and what would replace it?

If question 6 has no answer, the ADR is a note. Do not create it as an ADR.

Use `adr new` for the file. Fill in Context, Decision, Consequences. Keep behavior in OpenSpec.

## 3. Spec interrogation

Walk only the categories the change touches, but walk each one to the end.

**Identity and ownership**
- What is the key? Who owns it?
- Can duplicates exist? What happens to the second one?
- What happens when the counterpart is missing — deleted marker, copied item, renamed folder?

**Truth and persistence**
- Where is the truth when two stores claim the same fact?
- Who wins on divergence, and who repairs it?
- What is stored, in which format, and how is it migrated?

**States and lifecycle**
- Which states exist — linked/missing/duplicate, open/collapsed/error?
- Which transitions are allowed, and what is the start state?
- What does the user see in each state?

**Mutation and atomicity**
- What is the atomic unit — a frame, a gesture, a batch?
- What exactly is one undo step?
- On a partial failure: all, nothing, or half? What is the cleanup?

**Reads versus writes**
- May a read write? If yes, when, how often, and under which undo step?
- Which operations may use a cache, and which must invalidate it?

**External changes**
- What can the user do outside the window — delete, copy, move, switch project tab?
- What happens to selection, cache, undo, and display?

**Failure contract**
- What do `nil`, `false`, and a negative id mean for this API?
- Silent, visible, or retried? Who reports what to the user?

**Bounds**
- Empty, one, many; negative, zero length, duplicates, missing folders.
- One project, one tab, or several projects?

**Performance**
- Which dimension scales — frame, row, cue, item?
- What is the budget, and how is it measured?

**Compatibility**
- REAPER, SWS, and ReaImGui versions; missing APIs; OS paths.

**Language and terms**
- Which terms are binding, and where are they defined?
- Does the rule also cover undo names, tooltips, and error messages?

**Testability**
- How do we prove it without REAPER?
- What is the fake, and what stays a manual smoke test?

## 4. Review mode

Use `references/findings.md` for the question behind each finding from the TCM-UI review. For a new review, map each finding to a category above and ask the question that would have caught it.

## 5. Guardrails

- A requirement names observable behavior, not functions or modules.
- One requirement states one rule. Move examples and edge cases into scenarios.
- Every requirement needs a scenario that can fail.
- A performance claim needs a dimension, a budget, and a measurement.
- An external side effect needs a reversibility statement.
- Do not copy this catalog into a system prompt or a rule file. Load it when needed.
