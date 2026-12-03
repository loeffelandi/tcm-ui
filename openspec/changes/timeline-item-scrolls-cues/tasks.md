# Tasks

## 1. Choose the cue to follow

- [ ] 1.1 Add a pure function that returns the marker id when the arrange selection is exactly one item and that item is a cue, and returns nothing for any other count. Verify a test for one cue, a non-cue item, two cue items, and a cue selected together with a video, and `sh scripts/check.sh` exits 0.

## 2. Show that cue

- [ ] 2.1 From the cue window, when that function returns a new marker id and the cue is visible, select that cue alone and scroll it into view. Tabs shows that executor. Side by side scrolls that column. A cue hidden by search or the filter does not scroll and does not change the selection. The same selection does not scroll again. After the scroll, live mode does not scroll back until the marked cue changes. The window does not move the play position or rewrite a marker. Verify a test checks the window follows the selection and does not seek, and `sh scripts/check.sh` exits 0.

## Workflow follow-up

- Archive this change after review. Do not archive it in the same step as the implementation.
