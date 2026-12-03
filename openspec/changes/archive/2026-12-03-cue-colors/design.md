# Design

## Context

See proposal.md for why marker colors have to be written. The host already reads and writes a marker color when a name or a time changes, and it passes the color through unchanged. New cues are created with color 0. The folder track and the cue item can each store a REAPER custom color. The waveform window stays parked. use_marker_color_as_track_id stays No.

## Goals / Non-Goals

**Goals:**

- One executor color, one optional cue color, and a marker color that downstream can read.
- The cue list shows the color that was written.

**Non-Goals:**

- Using the marker color as a grandMA track id.
- Painting the whole cue row, which would fight the live-mode mark and the text.
- Changing the parked track-color model in marker-tracks.

## Decisions

### The folder track holds the executor color

The executor color is the folder track's custom color. Cues with no color of their own read it from there. The rejected alternative is a second color stored only in extstate. The arrange view would then show a different color from the list.

### The item holds the cue color

A cue color is the item's custom color. Color 0 means the cue has no color of its own and uses the executor. The shown color is the cue color when it is not 0, otherwise the executor color. The marker is written to that shown color.

The rejected alternative is writing the executor color onto every marker and keeping the cue color only on the item. Downstream would not see the cue color.

### The list shows a swatch

Each row shows a swatch of the shown color. Setting the swatch on a cue writes the cue color. Setting the executor color writes the folder track and refreshes markers that still follow it. A full-row fill is rejected because the live mark and the text need the row background.

## Risks / Trade-offs

- [A stored item color of 0 cannot mean black] → 0 means "follow the executor". A chosen black is a non-zero REAPER color.
- [The old marker-tracks model also writes marker colors] → This change writes colors on the cue path. It does not call that model.
