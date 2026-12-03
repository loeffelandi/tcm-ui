# Tasks

## 1. Settings menu

- [x] 1.1 Add a gear icon labeled Settings on hover, open a popup from it, move the Framerate and Syntax combos into that popup, and verify the cue list script contains the gear hover text and both labels and `sh scripts/check.sh` exits 0.
- [x] 1.2 Keep a missing frame rate becoming 30 on open, and verify the frame-rate test still passes inside `sh scripts/check.sh`.

## 2. Select all and clear

- [x] 2.1 Draw Select all and Clear selection as icon-only buttons with those English names as hover text, leave Live and Rename labeled, and verify the script contains both hover names and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive `cue-list-units-icons` before `cue-settings-menu`, so the seconds headings land first and this change is the one that replaces the icon requirement.
