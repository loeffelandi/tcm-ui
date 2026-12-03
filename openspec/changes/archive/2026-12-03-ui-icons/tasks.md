# Tasks

## 1. Cue list

- [x] 1.1 Draw a line icon beside Suche, Gewählter Executor, Liste, Nebeneinander, Tabs, Live, Alle auswählen, Auswahl aufheben, and Umbenennen, keep each German label, and verify the cue list script still contains those labels
- [x] 1.2 Draw an idle icon in `#F5F5F0` and an armed icon in `#0A0A0A`, and verify the armed layout control uses the accent fill with the dark icon color

## 2. Toolbar and transport

- [x] 2.1 Add line-icon images for New, Open, Save, Project settings, Undo, Redo, Play, Stop, Pause, Record, Repeat, Go to start, and Go to end, with idle `#F5F5F0`, on `#6CBB89`, and record-on `#C4453C`, and verify a test reads those colors from the theme images
- [x] 2.2 Set the toolbar and transport backgrounds to `#0A0A0A`, ship the images in the theme package, and verify the theme test exits 0 and `sh scripts/check.sh` exits 0
- [x] 2.3 Verify the running REAPER instance is not switched to a different theme by this change

## Workflow follow-up

- Archive `ui-icons` after review.
