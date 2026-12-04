# Design

## Context

See proposal.md for why. The repo has no product code yet. REAPER 7.79 is installed with ReaImGui 0.10. TimecodeMAte v2.1 reads ordinary project markers through REAPER's web interface or a CSV export. It has no field for a visual track. With `use_marker_color_as_track_id` left at No, marker color paints the cue and `{executor}` selects the list.

The acceptance session is `docs/Mr 24h/Mr24.RPP`. It has a video item, an LTC item named `TC Mr24h`, a project offset of 7200 seconds, and 30 fps. Its 40 markers sit on the ruler in lane 0. Six names start with the cue number the session actually uses (`2 bump 1` on marker 3, `50.5 wushh` on marker 13). The other names are notes, six of them empty. Marker 1 stores color 8; the rest store color 0. No name contains an executor, a fade, or a timecode command. The video and the LTC wav stay out of git. The spec lists the 40 names, so the parser test does not need those media files.

## Goals / Non-Goals

**Goals:**

- Parse and write marker names as a pure function, and prove it on the 40 Mr24 names before any window exists.
- Keep the track list and the marker-to-track link in the REAPER project, outside the marker name. A marker with no track stays unassigned.
- Show tracks, the executor assignment, and the cue fields in one ReaImGui panel once that parse is in place. Saving a marker writes the canonical name and, when it has a track, the track color.

**Non-Goals:**

- Driving grandMA2, including merge, overwrite, and the plugin options.
- Ruler lanes. Colored markers plus the panel are enough for this slice.
- Importing the removed Markers to CueList data.

## Decisions

### A track is stored beside the marker, not inside its name

The marker name is reserved for TimecodeMAte syntax. Track name, color, executor, and which marker belongs to which track live in project extstate. The link uses the REAPER marker number, which this slice does not renumber.

Alternative: encode the track in the marker color. Rejected, because several tracks can share an executor and the color would then become the executor. Alternative: encode the track id in the marker name. Rejected, because TimecodeMAte would treat that text as a cue name or fail to parse it.

### Color is copied onto the marker for the console

On save, the marker's REAPER color is set from its track. TimecodeMAte uses that color as the cue color while the option above stays No. The track's own color remains the source of truth.

### One pure syntax module

Parse and write live in one Lua module with no `reaper` calls. Write order is fixed by the marker-syntax spec. The REAPER panel calls that module; it does not assemble strings itself.

A bare number is the cue number only until the first cue-name word. `2 bump 1` is cue 2 named `bump 1`. `bump 1` is a name. `<Go> 1 {blinders}` still yields cue 1, because the number appears before any cue-name word. The marker id is not a fallback cue number. TimecodeMAte v2.1 itself still substitutes the marker id on the desk when the written name contains no cue number. The parsed field stays empty so a session like Mr24 can show that marker 13 is not cue 13.

Alternative: build the name in the UI. Rejected, because the round-trip would be untested without a running REAPER. Alternative: treat every bare number as a cue number, wherever it sits. Rejected, because `bump 1` in Mr24 is a name.

### One workspace window

The editor is the cue workspace from change `cue-workspace`, not a second window. Ultraschall keeps the same split: plain Lua modules, then one script that runs a defer loop and draws the window. This window uses ReaImGui's draw list for the shared timeline. ReaGirl stays out, because its widgets do not draw that timeline. Creating a marker uses the edit cursor, or the play cursor while playing. The arrange view stays open.

## Risks / Trade-offs

- [Marker number used as the extstate key] → The manual already forbids renumbering marker ids. If a number changes outside this panel, the marker shows as unassigned until the user puts it back on a track. The name and color stay intact.
- [Console option left at Yes] → Same-colored tracks would become separate executors on the desk. The panel states that `use_marker_color_as_track_id` must be No.
- [Shared track colors] → Two tracks may use one color, and their cues then look the same on the desk. The panel does not forbid it.

## Migration Plan

Reading Mr24 assigns no tracks and rewrites no marker names. The first run of the parser is a read of those 40 names. Rollback is deleting the module. Markers already in the project stay as they are.

## Open Questions

- Mr24's project offset is 7200 seconds. Whether a later timecode readout shows `00:00:01` or `02:00:01` for the first marker is not decided here.
- Fade and delay are stored as the number TimecodeMAte writes. A friendlier time display can wait.
