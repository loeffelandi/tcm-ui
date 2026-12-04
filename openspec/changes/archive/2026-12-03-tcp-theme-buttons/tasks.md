# Tasks

## 1. Record the decision

- [x] 1.1 Record the ADR from the Decisions section of `design.md` with `adr new`. The rejected alternative is shipping a TCM theme. The rule is that TCM patches the loaded theme when that file is writable, does not select a theme, and leaves a factory theme inside the application bundle untouched. Fill in only Context, Decision, and Consequences. Verify `docs/adr/` contains that decision and `sh scripts/check.sh` exits 0.

## 2. Plan the theme edit

- [x] 2.1 Add pure functions that build the marked block for the color and mode buttons, insert it after every `clear tcp.*`, and append it to the default section when the file has no `clear tcp.*`. A second run replaces the existing block. Removal deletes the block and leaves every other line. A theme path inside the application bundle is refused. Verify each scenario from this change that is about the file contents in a new test under `tests/`, and `sh scripts/check.sh` exits 0.

## 3. Apply the patch without selecting a theme

- [x] 3.1 From the arrange helper, when the loaded theme file is writable, write the block, copy the two button images next to the theme images, and refresh the layout. Do not select a theme. When the file is not writable, leave it unchanged. When either action id is missing, write nothing. Install does not open the theme file. Verify `tests/` checks that the arrange script calls the patch and that `scripts/install.sh` does not, and `sh scripts/check.sh` exits 0.

## 4. Remove the buttons

- [x] 4.1 Add a way to delete the marked block and the two images TCM copied, and to leave the theme's other lines and images. Verify the pure removal from task 2.1 stays covered and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `arrange-executor-display` before this change if both still say opposite things about a theme button. This change adds the buttons. That change keeps the folder icon.
- Do not archive this change in the same step as the implementation.
