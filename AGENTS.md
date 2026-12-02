# tcm-ui

TCM-UI is a REAPER extension for Timecode Mate shows: marker tracks, fade times, and the Timecode Mate syntax, starting with grandMA2.

## Language
- Commit messages, PR titles, and PR descriptions in English.
- Code comments and docstrings in English. UI strings stay German until something else is decided.
- ADRs, OpenSpec artifacts, and the rest of the documentation are in English. Headings and the words SHALL and MUST stay English.

## Layout
- `docs/adr/` holds architecture decisions.
- `openspec/` holds observable behavior. Only the OpenSpec CLI writes the main specs.

## Checks
Run `sh scripts/check.sh` before a commit and report the result, including when it fails.

## Working style
- Minimal diffs. Change only what the task requires. Do not rename or reformat anything alongside.
- Do not add a file that was not asked for. Propose it instead of adding it.
- Before a change that affects behavior or structure, name the plan and wait for approval.
- After two failed attempts at the same problem, stop, state the finding, and do not repeat the same path.
- State assumptions.
- At the end, briefly: what changed, what was checked, what is open.
- Work on a feature branch. Commits, pushes, and PRs only when the user asks for them in that message.
- When the tool has subagents, exploration runs through them. Decisions and edits stay in the main run.

## Decisions and behavior
- A new technical decision is an ADR. Create one only with `adr new`, link only with `adr link`. Do not edit number, title, date, or link lines by hand. After that, fill in only Context, Decision, and Consequences.
- An accepted ADR stays. Typos and wording are not a reason to touch it. Change it only with a new ADR: `adr new -s` supersedes, `adr new -l` supplements.
- An ADR names the rejected alternative, the rule, and the cost. Behavior belongs in OpenSpec, not in the ADR.
- Observable behavior starts as an OpenSpec change (`openspec new change`) and is implemented after that. Main specs and the archive are written by `openspec archive`. Do not edit `openspec/specs/` by hand and do not move a change into `openspec/changes/archive/` by hand.
- A bugfix with no new behavior and no new rule needs neither an ADR nor a change.

## Secrets
- `.env`, keys, and credential files stay local. `.env.example` is the template in the repo.
- The gitignore is the public-safe set and stays even for a private repo.

## GitHub
- The repo belongs to `loeffelandi` (`https://github.com/loeffelandi/tcm-ui.git`).
- The active gh account is the owner. `git` and `gh` run without an extra token.
