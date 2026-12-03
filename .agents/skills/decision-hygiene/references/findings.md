# Findings to questions

The TCM-UI review findings and the question that would have caught each one. Use it as a review checklist; map new findings to the categories in `SKILL.md`.

| Finding | Question that would have caught it | Belongs in |
|---|---|---|
| `ImGui_End` only inside `if visible`; a collapsed window stops the loop | Which API contracts hold even on the error path, and who closes what? | Spec + test |
| A snapshot inside a batch returns stale rows, so a new cue gets 0.5 s | When is a cache valid, and which operation invalidates it? | ADR + spec |
| A deleted marker leaves an editable-looking row whose edits vanish | Who owns the marker id, and what happens when the counterpart is missing? | Spec |
| A copied item shares a marker id with the original | What happens on copy/paste outside the window? | Spec |
| Marker name, `P_EXT`, and item notes can disagree | Where is the truth, and who wins on divergence? | ADR |
| Reading item fields writes the project without an undo step | May a read write, and which undo step covers it? | ADR + spec |
| `AddProjectMarker2` returns `-1` and the failure is cached as success | What is the failure contract, silent or visible? | Spec |
| Clicking into a cell and out commits an unchanged value | When is a change a change? | Spec |
| A typed value is dropped when the row stops drawing or another field opens | What is the atomic unit of an edit, and when is it flushed? | Spec |
| An unparseable time silently reverts to the stored value | What happens to input the field cannot read? | Spec |
| A fade-handle drag writes without an undo step | What is the atomic unit — a frame or a gesture? | Spec |
| The window edits project 0 after another tab became active | What is the scope — one project, one tab, several? | ADR + spec |
| Delta and countdown sort the whole cue list for every row | Which dimension scales, and what is the budget? | ADR + spec |
| Two files carry most of the behavior | Who owns which state, and where does a module end? | ADR/refactor |
| Tests grep source text instead of behavior | How do we prove behavior without the UI? | ADR (tooling) |
| The installer replaces the global startup action | Which external side effects are allowed, and how are they reversed? | Spec |
| German undo names in an English cue list | Which terms are binding, and where are they defined? | Spec |
| Five bootstrap copies and three colour implementations | What is the single source for bootstrap and colour? | Task/refactor |

## Open gaps

- The module split of `scripts/tcm-cues.lua` and `src/reaper_host.lua` is not planned yet. It needs the fake-REAPER harness from `repo-hygiene` first.
- `luacheck` stays optional; the parse pass and `shellcheck` are the mandatory checks.
- The frame-rate default of 30 on open is required by the `project-frame-rate` spec and is not changed by the review.
