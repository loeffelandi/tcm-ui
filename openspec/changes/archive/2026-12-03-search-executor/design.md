# Design

## Context

Search lives in `src/cue_list.lua`. `hit_for` walks `cue_number`, `cue_name`, and `command`, and keeps the first case-insensitive substring. The row's executor is `folder`, the name drawn in the Executor column. That column is plain text. Cue number and name go through an editable cell that highlights when `hit.field` matches. The command highlights beside its dropdown. See proposal.md for why the executor joins the search.

## Goals / Non-Goals

**Goals:**

- Treat the executor name as one more searched field, with the same match and a single highlight.
- Leave the executor name non-editable.

**Non-Goals:**

- Searching time, fade, delay, or the bracket command.
- Changing the selected-executor checkbox.
- Highlighting every matching field at once.

## Decisions

1. Match `folder`. That is the string in the Executor column. A separate executor id is not shown and is not what someone types.
2. Walk `folder`, then `cue_number`, then `cue_name`, then `command`. The first hit is the leftmost column, which is the highlight rule in the spec. Appending `folder` last would keep today's name highlight when the executor also matches, and would break that rule.
3. When `hit.field` is `folder`, draw the existing highlight on the executor text. Do not send the executor through the editable cell. A click there would open a text editor and try to write the folder as a cue field. The command column already highlights a non-edited value the same way, then keeps its own control.

## Risks / Trade-offs

- [A query that used to highlight the name now highlights the executor when the executor also contains the text] → That is the leftmost-field rule. The name scenario in the spec states that the executor does not contain the query.
- [Tabs and the selected-executor checkbox both already consume the filtered rows] → No second filter. `visible` drops the row, and the existing folder tabs and checkbox stay as they are.
