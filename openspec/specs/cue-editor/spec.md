# cue-editor Specification

## Purpose

Creates a cue on the selected track from a REAPER action, and edits its executor, cue, command, and fade in a list instead of the built-in region/marker manager.

## Requirements

### Requirement: The action creates a cue on the selected track
The action MUST create one cue item on the selected track at the edit cursor and MUST create one project marker for that item. The item MUST link that marker id. The item length MUST NOT be used as the fade.

#### Scenario: Drums at five seconds
- **WHEN** the selected track is "Drums" under the executor "Main", the edit cursor is at 5 seconds, and the user runs the action
- **THEN** "Drums" has a new item at 5 seconds linked to a new marker whose name is `{Main}`

#### Scenario: No selected track
- **WHEN** no track is selected and the user runs the action
- **THEN** no item is created and no marker is created

#### Scenario: A track outside an executor
- **WHEN** the selected track is not inside an executor folder and the user runs the action
- **THEN** the new item is on that track and the new marker name is empty

### Requirement: A new cue does not invent cue fields
A cue created by the action MUST start with an empty command, fade, and delay. The system MUST NOT copy the new marker id into the cue number. Its cue number and cue name follow the executor numbering rules. A cue created on a track that is not inside an executor MUST keep an empty cue number and an empty cue name.

#### Scenario: Empty fields under Main
- **WHEN** the action creates a cue on a track under "Main" and Main has no numbered cue
- **THEN** the marker name is `{Main} 1 Cue 1`, the command, fade, and delay are empty, and the cue number is not the new marker id

#### Scenario: Outside an executor stays empty
- **WHEN** the action creates a cue on a track that is not inside an executor
- **THEN** the marker name is empty and the cue number is empty

### Requirement: The cue list shows the cue fields
The system MUST show one row per cue item with the time, the executor folder name, the cue number, the cue name, the command, the fade, and the delay. The sub-track name MUST NOT appear as the executor.

#### Scenario: Hero under Main
- **WHEN** a cue item on the "Marker" sub-track of "Main" has the cue name "Hero" and the user opens the cue list
- **THEN** that row shows the executor "Main" and the cue name "Hero"

### Requirement: Editing a field rewrites that marker
Editing the cue number, cue name, command, fade, or delay of a row MUST rewrite that marker's name in canonical order and MUST keep the marker id. An invalid command MUST leave the stored marker name unchanged.

#### Scenario: Fade becomes 2
- **WHEN** the user sets the fade of a `{Main}` cue to 2
- **THEN** the same marker id has the name `{Main} [fade=2]`

#### Scenario: Go cue
- **WHEN** the user sets the command to Go, the cue number to 4, and the cue name to "hit" on a cue whose executor is "Main"
- **THEN** the same marker id has the name `{Main} <Go> 4 hit`

#### Scenario: Off does not invent a cue number
- **WHEN** the user sets the command to Off and leaves the cue number empty on a cue whose executor is "Main"
- **THEN** the marker name is `{Main} <Off>`

#### Scenario: A bad command is refused
- **WHEN** the user sets the command to "Bump"
- **THEN** the stored marker name is unchanged

### Requirement: Editing the time moves the item and the marker
Editing a row's time MUST move that cue item and its linked marker to the new time and MUST keep the marker id and the marker name.

#### Scenario: Move to 10 seconds
- **WHEN** the user sets a row's time to 10 seconds
- **THEN** the item and its marker are at 10 seconds and the marker id is unchanged

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be time, delta, Executor, Cue, Name, Command, Fade, and Delay. The list MUST NOT show a Color column or a checkbox column. The time heading MUST read Time. The delta heading MUST show Δ and either `prev` or `next`, and MUST NOT be the word Delta. The command heading MUST read Command.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** Time is in the time column, the delta symbol is in the next column, Executor is in the executor column, and Command is in the command column

### Requirement: Befehl is a command dropdown
The command field MUST be a dropdown whose choices are empty, Go, Goto, Top, On, Off, and Kill. Choosing a command MUST rewrite that marker in canonical order and MUST keep the marker id. The empty choice MUST clear the command.

#### Scenario: Choose Go
- **WHEN** the user chooses Go for a cue whose executor is "Main" and whose other fields are empty
- **THEN** the same marker id has the name `{Main} <Go>`

#### Scenario: Clear the command
- **WHEN** the user chooses the empty command for a cue whose marker name is `{Main} <Go>`
- **THEN** the same marker id has the name `{Main}`

### Requirement: A selection accepts one command, fade, or delay
The user MUST be able to select more than one cue. Setting the command, fade, or delay while more than one cue is selected MUST write that value onto every selected cue and MUST keep each marker id.

#### Scenario: One fade for two cues
- **WHEN** two cues are selected and the user sets the fade to 2
- **THEN** both markers include `[fade=2]` and both marker ids are unchanged

### Requirement: Rename copies a name that has no number
A rename whose text does not end in a whole number, and does not end in a whole number followed by x and a whole number of at least 1, MUST give every selected cue that exact cue name.

#### Scenario: Six cues named Bump
- **WHEN** six cues are selected and the user renames them to "Bump"
- **THEN** every selected cue is named "Bump"

### Requirement: Rename counts up from a trailing number
A rename whose text ends in a whole number, and does not end in x and a whole number, MUST give the selected cues that text, then the same words with the number increased by one for each following cue. The cues MUST be taken in time order.

#### Scenario: Bump 1 through Bump 6
- **WHEN** six cues are selected and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

#### Scenario: Earlier cue gets the first number
- **WHEN** the selected cues are at 10 seconds and at 2 seconds and the user renames them to "Bump 1"
- **THEN** the cue at 2 seconds is named "Bump 1" and the cue at 10 seconds is named "Bump 2"

#### Scenario: Three names count up
- **WHEN** three cues are selected and the user renames them to "test 1"
- **THEN** the cue names in time order are "test 1", "test 2", and "test 3"

### Requirement: An interval without a number adds nothing
A rename that does not end in a whole number, and does not end in a whole number followed by x and a whole number of at least 1, MUST give every selected cue that exact cue name.

#### Scenario: Hit with interval 2
- **WHEN** six cues are selected and the user renames them to "Hit"
- **THEN** every selected cue is named "Hit"

### Requirement: An interval repeats from the typed number
A rename that ends in a whole number, x, and a whole number N of at least 1 MUST start at the first number, use the next N numbers, and then start at that number again. The cues MUST be taken in time order.

#### Scenario: One and two
- **WHEN** six cues are selected and the user renames them to "Bump 1x2"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", and "Bump 2"

#### Scenario: Bump 3 repeats with the next number
- **WHEN** six cues are selected and the user renames them to "Bump 3x2"
- **THEN** the cue names in time order are "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", and "Bump 4"

#### Scenario: Three names repeat a block of two
- **WHEN** three cues are selected and the user renames them to "test 1x2"
- **THEN** the cue names in time order are "test 1", "test 2", and "test 1"

### Requirement: Search narrows the list
The cue list MUST offer a search. A cue MUST stay visible when its executor, cue number, cue name, or command contains the search text, ignoring case. An empty search MUST NOT hide a cue by itself. The matching text MUST be highlighted in the field that matched. When more than one of those fields contains the text, the highlighted field MUST be the leftmost of executor, cue number, cue name, and command.

#### Scenario: The name matches
- **WHEN** the list contains a cue named "hit" whose executor does not contain "hi", and the user searches for "hi"
- **THEN** that cue stays visible and the matching part of the name is highlighted

#### Scenario: The executor matches
- **WHEN** the list contains a cue on the executor "Wash" whose cue number, name, and command do not contain "wa", and the user searches for "wa"
- **THEN** that cue stays visible and the matching part of the executor name is highlighted

#### Scenario: Another executor stays hidden
- **WHEN** the list contains a cue on the executor "Wash" and a cue on the executor "Main", no cue number, name, or command contains "wash", and the user searches for "wash"
- **THEN** the Wash cue stays visible and the Main cue is hidden

#### Scenario: The executor is highlighted when it also matches
- **WHEN** a cue's executor is "Main" and its name is "Main lamp", and the user searches for "main"
- **THEN** that cue stays visible and the matching part of the executor is highlighted

#### Scenario: An empty search shows the cues
- **WHEN** the search text is empty
- **THEN** the search hides no cue

### Requirement: The list can filter to the selected executor
The filter control MUST be an icon and MUST open a compact menu with Selected Executor and Selected Track. Only one option MUST be on. Choosing one MUST turn the other off, and choosing the active option MUST turn the filter off. Selected Executor MUST show only that executor. Selected Track MUST show only cues on that track. An option that is off MUST hide nothing. While one option is on, the icon MUST use the theme selection text on the selected-list fill.

#### Scenario: Drums selects Main
- **WHEN** Selected Executor is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues of "Main" and hides cues of other executors

#### Scenario: The filter is off
- **WHEN** neither filter is on
- **THEN** cues of every executor stay visible

#### Scenario: Selected Track keeps that track
- **WHEN** Selected Track is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues on "Drums" and hides cues on the "Main" track and on other tracks

#### Scenario: The filter icon is armed
- **WHEN** Selected Track is on
- **THEN** the filter icon shows no label and uses the loaded theme's selection text on the selected-list fill

#### Scenario: One filter clears the other
- **WHEN** Selected Executor is on and the user chooses Selected Track
- **THEN** Selected Track is on and Selected Executor is off

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include the delta column directly after time. The one-table layout MUST keep the columns color, time, delta, Executor, Cue, Name, Command, Fade, and Delay. The time heading MUST read Time and the delta heading MUST show Δ with `prev` or `next` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Color, Time, the delta symbol, Executor, Cue, Name, Command, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the delta column is immediately after Time

### Requirement: The last played cue is marked
The cue list MUST mark the cue with the latest time at or before the play position. A cue after the play position MUST NOT be marked. When every cue is after the play position, no cue is marked. The mark MUST stay separate from the checkbox selection.

#### Scenario: The play position is between two cues
- **WHEN** one cue is at 2 seconds, another cue is at 10 seconds, and the play position is 5 seconds
- **THEN** the cue at 2 seconds is marked and the cue at 10 seconds is not

#### Scenario: Playback has not reached a cue
- **WHEN** every cue is after the play position
- **THEN** no cue is marked

### Requirement: Live mode shows the countdown
Live mode MUST be a switch. While it is on, every cue after the play position MUST show the remaining time until that cue in Delta as hours, minutes, seconds, and frames with a leading minus. Zeit MUST show that cue's time as the same clock. A cue at or before the play position MUST show its cue time in Zeit and its gap in Delta. While live mode is off, Zeit MUST show the cue time and Delta MUST show the gap. Live mode MUST NOT add a project offset. An unset frame rate MUST use 30.

#### Scenario: Two seconds remain
- **WHEN** live mode is on, the frame rate is 30, the play position is 8 seconds, and a cue is at 10.2 seconds
- **THEN** that cue's Delta shows -02:06 and its Zeit shows 00:00:10:06

#### Scenario: Every later cue counts down
- **WHEN** live mode is on, the frame rate is 30, the play position is 8 seconds, and later cues are at 10.2 seconds and 12 seconds
- **THEN** those Delta cells show -02:06 and -04:00

#### Scenario: The marked cue keeps its time
- **WHEN** live mode is on, the preceding cue is at 2 seconds, the marked cue is at 5 seconds, and the play position is 8 seconds
- **THEN** the marked cue shows 00:00:05:00 in Zeit and 03:00 in Delta

#### Scenario: A passed cue keeps its gap
- **WHEN** live mode is on, cues are at 2 seconds and 5 seconds, and the play position is 8 seconds
- **THEN** the cue at 2 seconds shows an empty Delta and the cue at 5 seconds shows 03:00

#### Scenario: Live mode is off
- **WHEN** live mode is off, the frame rate is 30, the preceding cue is at 5 seconds, and this cue is at 10.2 seconds
- **THEN** Zeit shows 00:00:10:06 and Delta shows 05:06

#### Scenario: A tab counts down too
- **WHEN** live mode is on, the tab layout is open, the frame rate is 30, the play position is 8 seconds, and a cue in that tab is at 10.2 seconds
- **THEN** that cue's Delta shows -02:06 and its Zeit shows 00:00:10:06

### Requirement: Live mode keeps the marked cue in view
While live mode is on and a cue is marked, the list layout and side by side MUST keep that cue visible. While tab chase is on, the tab layout MUST open the marked cue's executor tab. The open tab MUST keep a marked cue visible when that cue belongs to it. Selecting one cue item MUST show that cue until the marked cue changes. In the tab layout while tab chase is off, that selection MUST open the cue's tab, and a later marked cue on another executor MUST NOT change it.

#### Scenario: The marked cue moves on
- **WHEN** live mode is on, the layout is the list, and the marked cue changes to a cue that was outside the visible part of the list
- **THEN** that cue is shown

#### Scenario: A clicked item holds until the mark moves
- **WHEN** live mode is on, the layout is the list, a cue is marked, and the user selects a different cue item in the arrange view
- **THEN** the list shows the selected cue, and it shows the marked cue again when that mark changes

#### Scenario: Side by side ignores tab chase
- **WHEN** live mode is on, the layout is side by side, tab chase is off, and the marked cue changes to a cue outside the visible part of its column
- **THEN** that column shows the cue

#### Scenario: The open tab keeps its own marked cue
- **WHEN** live mode is on, tab chase is off, the open tab is Wash, and the marked cue changes to a Wash cue that was outside the visible part of that tab
- **THEN** Wash stays open and that cue is shown

#### Scenario: Another executor does not take the tab
- **WHEN** live mode is on, tab chase is off, the open tab is Wash, and the marked cue changes to a cue on Spot
- **THEN** Wash stays open and the Wash table stays at its scroll position

#### Scenario: Tab chase still holds a clicked item
- **WHEN** live mode is on, tab chase is on, the marked cue is on Spot, and the user selects one Wash cue item
- **THEN** the Wash tab is shown until the marked cue changes, and then the marked cue's tab is shown

#### Scenario: A manual tab does not hold
- **WHEN** live mode is on, tab chase is on, the marked cue is on Spot, and the user opens the Wash tab
- **THEN** the Spot tab is shown

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, live mode, jump mode, or tab chase MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged

#### Scenario: Jump mode writes nothing
- **WHEN** the user turns jump mode on
- **THEN** every marker name and every marker id stays unchanged

#### Scenario: Tab chase writes nothing
- **WHEN** the user turns tab chase off
- **THEN** every marker name and every marker id stays unchanged and the play position stays

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. In prev mode, delta MUST be this cue's time minus the preceding cue's time. In next mode, delta MUST be the following cue's time minus this cue's time. The value MUST omit a leading zero unit and MUST NOT add a project offset. Search and the executor filter MUST NOT change the neighbor. Opening the list MUST start in prev mode. Switching mode MUST NOT move a cue.

#### Scenario: Two seconds later
- **WHEN** the preceding cue is at 5 seconds and this cue is at 7 seconds
- **THEN** this cue's delta is 02:00

#### Scenario: The same time
- **WHEN** two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 00:00

#### Scenario: A hidden cue still counts
- **WHEN** a cue at 5 seconds is hidden by search and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

#### Scenario: Next is the following cue
- **WHEN** next mode is on, this cue is at 7 seconds, and the following cue is at 10 seconds
- **THEN** this cue's delta is 03:00

#### Scenario: Switching mode moves nothing
- **WHEN** the user switches between prev and next
- **THEN** every cue stays at its time

### Requirement: The first cue has an empty delta
In prev mode the earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue as hours, minutes, seconds, and frames with a leading minus. In next mode the latest cue MUST show an empty delta. Editing an empty delta MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** a cue is the earliest cue in the song and the mode is prev
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -03:00

#### Scenario: The earliest cue has been reached
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 4 seconds
- **THEN** its delta cell is empty

#### Scenario: Editing the first delta does nothing
- **WHEN** the user types 2 into the earliest cue's delta while the mode is prev
- **THEN** that cue stays at its time

#### Scenario: The last cue in next mode
- **WHEN** next mode is on and a cue is the latest cue
- **THEN** its delta cell is empty and typing 2 there does not move it

### Requirement: Editing a delta moves that cue
In prev mode, editing a later cue's delta to a number MUST move that cue item and its marker to the preceding cue's time plus that number. In next mode, editing MUST move that cue to the following cue's time minus that number. The edit MUST keep the marker id and the marker name. The neighbor used as the anchor, and every other cue, MUST stay at their times.

#### Scenario: Open the gap to 3 seconds
- **WHEN** the preceding cue is at 5 seconds and the user sets this cue's delta to 3
- **THEN** this cue's item and marker are at 8 seconds and the marker id and name are unchanged

#### Scenario: The following cue stays
- **WHEN** cues are at 5, 7, and 10 seconds and the user sets the middle cue's delta to 3
- **THEN** the middle cue is at 8 seconds and the cue at 10 seconds stays at 10 seconds

#### Scenario: A negative delta moves the cue earlier
- **WHEN** the preceding cue is at 5 seconds and the user sets this cue's delta to -1
- **THEN** this cue is at 4 seconds and its marker id is unchanged

#### Scenario: A selection does not share the delta
- **WHEN** two cues are selected and the user sets the delta on one of them
- **THEN** only that cue moves

#### Scenario: A countdown cell still takes a gap
- **WHEN** live mode is on, the preceding cue is at 5 seconds, this cue's Delta shows a countdown, and the user sets this cue's delta to 3
- **THEN** this cue's item and marker are at 8 seconds and the marker id and name are unchanged

#### Scenario: Next mode anchors on the following cue
- **WHEN** next mode is on, the following cue is at 10 seconds, and the user sets this cue's delta to 3
- **THEN** this cue is at 7 seconds and the cue at 10 seconds stays at 10 seconds

### Requirement: A delta that is not a number does not move the cue
A delta that is not a number MUST leave the cue at its time.

#### Scenario: Text in the delta
- **WHEN** the user sets a cue's delta to "soon"
- **THEN** that cue stays at its time

#### Scenario: The countdown text is not a gap
- **WHEN** the user leaves a cue's delta as "-2.2s"
- **THEN** that cue stays at its time

### Requirement: An executor has a color
An executor MUST have one color, stored as the folder track color. Cues of that executor that have no color of their own MUST use it.

#### Scenario: Two cues share the executor color
- **WHEN** the executor Main is green and two of its cues have no color of their own
- **THEN** both cues show green

### Requirement: A cue can have its own color
A cue MUST be able to have its own color. A cue with its own color MUST keep that color when the executor color changes. A cue with no color of its own MUST follow the executor color.

#### Scenario: The cue color wins
- **WHEN** the executor is green and the cue has its own color red
- **THEN** the cue shows red

#### Scenario: Recolor the executor
- **WHEN** a cue has no color of its own and the user changes the executor from green to blue
- **THEN** the cue shows blue

#### Scenario: An owned cue color stays
- **WHEN** a cue is red and the user changes the executor color
- **THEN** the cue stays red

### Requirement: The marker color follows the shown color
The REAPER marker color MUST be the color the cue shows. Changing the shown color MUST update that marker and MUST keep the marker id and the marker name. The option use_marker_color_as_track_id MUST stay No.

#### Scenario: Downstream sees the cue color
- **WHEN** a cue shows red
- **THEN** its marker color is red and the marker id is unchanged

#### Scenario: The track-id option stays off
- **WHEN** a marker color is written
- **THEN** use_marker_color_as_track_id is still No

### Requirement: The list shows and sets the colors
The cue list MUST NOT show a Color column. A cue color MUST tint the row and MUST stay visible in the Name cell while the row is selected. The Executor column MUST show the executor color and the child track color by the split rule. The user MUST set the cue color from the row menu and the executor color from the Executor cell. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the Name cell shows red for that cue and the marker name is unchanged

#### Scenario: An empty cue color stays empty
- **WHEN** a cue has no color of its own and its executor is green
- **THEN** the row has no cue tint and the Executor cell shows that green

#### Scenario: The executor column sets the track color
- **WHEN** the user sets the Executor column of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

### Requirement: Live mode shows a running fade in Zeit
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST start empty at the cue time and MUST fill with the elapsed fraction of the fade after that. The bar MUST use the executor's track color when that color is set, and the loaded theme's play-cursor color when the executor has none. The cue time MUST stay readable in that cell.

#### Scenario: The fade has just started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 10 seconds
- **THEN** the Zeit cell of that cue shows an empty bar and the cue time

#### Scenario: Half of the fade remains
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** the Zeit cell shows a bar at half width and the cue time

#### Scenario: The fade has ended
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: The cue has not started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 9 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Sustain draws the bar in the accent
- **WHEN** the executor has no color, the loaded theme's play cursor is `#6CBB89`, and live mode shows a fade bar
- **THEN** the bar is `#6CBB89`

#### Scenario: Another theme does not force the bar to green
- **WHEN** the executor has no color, live mode shows a fade bar, and the loaded theme's play cursor is not `#6CBB89`
- **THEN** the bar uses that play-cursor color and is not `#6CBB89`

#### Scenario: The running bar uses the executor color
- **WHEN** the executor track color is set and live mode shows that cue's fade bar
- **THEN** the bar uses the executor track color

### Requirement: The countdown stays beside a running fade
A cue that has not reached the play position MUST keep its countdown in Delta while another cue's fade bar is showing. That cue's Zeit cell MUST show its cue time. The running cue MUST keep its cue time.

#### Scenario: The next cue still counts down
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, the play position is 12 seconds, and the next cue is at 20 seconds
- **THEN** the cue at 20 seconds shows -08:00 in Delta and 00:00:20:00 in Zeit, and the cue at 10 seconds shows its cue time

### Requirement: A fade bar needs a positive fade
A cue with an empty fade, a fade of zero, or a fade that is not a number MUST show no bar. Live mode off MUST show no bar. Delay MUST NOT move the start of the bar or change its length.

#### Scenario: No fade is stored
- **WHEN** live mode is on, a cue at 10 seconds has an empty fade, and the play position is 11 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Live mode is off during a fade
- **WHEN** live mode is off, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Delay does not shift the fade
- **WHEN** live mode is on, a cue at 10 seconds has delay 5 and fade 2, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

### Requirement: A fade bar does not rewrite the cue
Showing a fade bar MUST NOT change a marker name, a marker id, a cue time, or a fade.

#### Scenario: The bar leaves the marker
- **WHEN** live mode shows a fade bar for a cue whose marker name is `{Main}`
- **THEN** that marker name and that marker id stay unchanged

### Requirement: A search match uses the theme selection color
A search match in the cue list MUST be drawn in the loaded theme's selected-list color.

#### Scenario: Sustain draws the match in the accent
- **WHEN** the loaded theme's selected-list color is `#6CBB89` and a search match is shown
- **THEN** the match is `#6CBB89`

#### Scenario: Another theme does not force the hover green
- **WHEN** a search match is shown and the loaded theme's selected-list color is not `#7DD49B`
- **THEN** the match is that selected-list color and is not `#7DD49B`

### Requirement: Theme chrome does not replace a cue color
A stored cue color and a stored executor color MUST stay those colors when the loaded REAPER theme changes. A cue with no color of its own MUST keep showing the executor color.

#### Scenario: A red cue stays red
- **WHEN** a cue shows red and the loaded theme changes
- **THEN** the cue still shows red

### Requirement: A live Delta edit keeps the typed text
While the user is editing a Delta cell, the countdown MUST NOT replace the text in that cell.

#### Scenario: The countdown does not overwrite typing
- **WHEN** live mode is on, a Delta cell shows a countdown, and the user types into that cell
- **THEN** the cell shows the typed text

### Requirement: The delta heading states the direction
The delta heading MUST show `Δ prev` or `Δ next`. Hovering it in prev mode MUST show `Time after the previous cue`. Hovering it in next mode MUST show `Time before the next cue`. Activating the heading MUST switch the mode.

#### Scenario: Prev is labeled
- **WHEN** the cue list is open
- **THEN** the delta heading shows Δ prev, and hovering it shows Time after the previous cue

#### Scenario: Next is labeled
- **WHEN** the user activates the delta heading
- **THEN** the heading shows Δ next, and hovering it shows Time before the next cue

### Requirement: The cue list UI is English
Every visible label, heading, tooltip, and undo name in the cue list MUST be English.

#### Scenario: The command column is Command
- **WHEN** the cue list is open
- **THEN** the command heading is Command and the interval field is Interval

#### Scenario: The color action is English
- **WHEN** the user opens a cue color
- **THEN** clearing a cue color reads Clear

#### Scenario: Undo names are English
- **WHEN** the user changes a color, a time, or a rename from the cue list
- **THEN** the undo names are TCM Color, TCM Time, and TCM Rename

### Requirement: The user can reorder the columns
The user MUST be able to drag any column heading to another place. The list MUST leave that order in place. No column is pinned.

#### Scenario: A heading moves
- **WHEN** the user drags the Name heading to another place
- **THEN** Name sits in that place

### Requirement: A live countdown uses the executor color
While live mode shows a countdown, the Delta cell MUST show a bar that fills from the right. The bar MUST use the cue's track color, or the executor color when the track has none. The countdown text MUST use the normal text color.

#### Scenario: The countdown uses the executor color
- **WHEN** live mode shows a countdown and the track has no color and the executor color is set
- **THEN** the bar uses the executor color and the countdown text uses the normal text color

### Requirement: The executor column names the track
The Executor column MUST show the executor name. When the cue sits on a child track, that name MUST be the executor, a slash, and the track name. A cue on the executor track MUST show only the executor name.

#### Scenario: A child track is named beside the executor
- **WHEN** a cue sits on "Drums" under "Main"
- **THEN** the Executor cell reads "Main/Drums"

#### Scenario: A cue on the executor track has no slash
- **WHEN** a cue sits on the "Main" track
- **THEN** the Executor cell reads "Main"

### Requirement: The executor column splits the two colors
When both colors are set, the left edge MUST be the executor color and the right edge MUST be the track color. A centered band MUST blend from the executor color to the track color and MUST leave a solid run of each color. One set color MUST fill the cell. Neither color MUST leave the cell unfilled. A cue on the executor track MUST use that color for the whole cell. Setting the executor color MUST NOT rewrite the marker name.

#### Scenario: Both colors split the cell
- **WHEN** a cue sits on "Drums" under "Main", Main is blue, and Drums is red
- **THEN** the left edge is blue, the right edge is red, a solid blue run remains on the left, a solid red run remains on the right, and the blend between them is centered

#### Scenario: Only the executor color fills the cell
- **WHEN** a cue sits on "Drums" under "Main", Main is blue, and Drums has no color
- **THEN** the Executor cell is blue across its whole width

#### Scenario: Only the track color fills the cell
- **WHEN** a cue sits on "Drums" under "Main", Drums is red, and Main has no color
- **THEN** the Executor cell is red across its whole width

#### Scenario: The executor track uses one color
- **WHEN** a cue sits on the "Main" track and Main is blue
- **THEN** the Executor cell is blue across its whole width

#### Scenario: Neither color leaves the cell empty
- **WHEN** a cue sits on "Drums" under "Main" and neither track has a color
- **THEN** the Executor cell has no color fill

#### Scenario: The column still sets the executor color
- **WHEN** the user sets the Executor cell of Main to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

### Requirement: Search and layout stay icon-only
Search, List, Side by side, and Tabs MUST each show a line icon and no label. Hovering a control MUST show that English name. An idle icon MUST use the loaded theme's text color. The icon of an armed control MUST use the loaded theme's selection text on the selected-list fill.

#### Scenario: The layout control is an icon
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and no label, and hovering it shows Side by side

#### Scenario: The armed layout icon is dark
- **WHEN** Side by side is the selected layout
- **THEN** its icon uses the loaded theme's selection text on the selected-list fill

### Requirement: Labeled cue list controls stay readable
Live MUST be a button labeled Live with an icon beside the word and no checkbox, and MUST look armed while live mode is on. Activating it MUST toggle live mode. The toolbar MUST NOT show Rename.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open and live mode is off
- **THEN** the live control shows an icon and the word Live, shows no checkbox, and is not armed

#### Scenario: Live is the switch
- **WHEN** the user activates the Live control
- **THEN** live mode turns on and the control looks armed

#### Scenario: Rename keeps its word clear of the icon
- **WHEN** the cue list is open
- **THEN** the toolbar does not show Rename

### Requirement: The toolbar groups its controls
The toolbar MUST separate four groups with a vertical line: search with the filter, the layout icons, Live with Jump, and the transport buttons. It MUST NOT show a name field, Interval, or Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Jump and -1s, and no name field follows the transport buttons

#### Scenario: Transport is the last group
- **WHEN** the cue list is open
- **THEN** +1s is the last control of that group and no name field follows it

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, Live, Jump, -1s, -10f, -1f, +1f, +10f, and +1s. The toolbar MUST NOT show Select all, Clear selection, a name field, Interval, or Rename. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show a name field, Interval, or Rename

#### Scenario: Jump follows Live
- **WHEN** the cue list is open
- **THEN** Jump is immediately after Live

#### Scenario: Transport follows Jump
- **WHEN** the cue list is open
- **THEN** -1s is immediately after Jump

### Requirement: The Executor cell opens one color menu
Clicking an Executor cell MUST open one menu. That menu MUST contain one control for the executor color and MUST NOT contain a separate control for each cue of that executor. Setting the executor control MUST set the folder track color and MUST NOT rewrite a marker name.

#### Scenario: A hundred cues share one executor control
- **WHEN** Main has one hundred cues and the user opens the Executor menu of one of them
- **THEN** the menu contains one control for Main

#### Scenario: The executor control sets the folder
- **WHEN** the user sets the Main control in that menu to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

#### Scenario: A cue on the executor track has one control
- **WHEN** a cue sits on the Main track and the user opens its Executor menu
- **THEN** the menu contains the Main control and no child-track control

### Requirement: The menu sets the child track color
When the cue sits on a child track, the same menu MUST contain one control for that track's color. Setting it MUST change that track's color and MUST leave every marker name and every marker color unchanged. Two cues on the same child track MUST share that one control.

#### Scenario: Main and Drums are both in the menu
- **WHEN** a cue sits on Drums under Main and the user opens its Executor menu
- **THEN** the menu contains one control for Main and one control for Drums

#### Scenario: The track control does not touch markers
- **WHEN** the user sets the Drums control to red
- **THEN** the Drums track color is red and every marker name and marker color stays unchanged

#### Scenario: Two cues on Drums share the track control
- **WHEN** two cues sit on Drums under Main and the user opens either Executor menu
- **THEN** the menu contains one Drums control

### Requirement: Cue table headers stay while the table scrolls
While a cue table scrolls vertically, its column header row MUST stay visible at the top of that table. Activating the delta heading MUST still switch the delta mode. Each layout's table MUST keep its own header. The system MUST NOT freeze a column horizontally. The executor heading above a table and the toolbar MUST stay outside that table's scroll.

#### Scenario: Headers remain after a long scroll
- **WHEN** the cue list shows many rows and the user scrolls the table so later cues are in view
- **THEN** the column headings stay visible at the top of that table

#### Scenario: Delta still switches while frozen
- **WHEN** the header row is frozen and the user activates the delta heading
- **THEN** the heading switches between Δ prev and Δ next

#### Scenario: Side by side keeps one header per table
- **WHEN** the layout is Side by side and one column table scrolls
- **THEN** that table's headings stay at its top, and the other tables keep their own headings

### Requirement: The split cell blends across the middle
When both the executor color and the child track's color are set, the left edge of the Executor cell MUST be the executor color and the right edge MUST be the track color. A band centered on the middle MUST blend from the executor color to the track color. Outside that band each color MUST stay solid, and the band MUST leave a solid run of each color.

#### Scenario: The edges keep their colors
- **WHEN** a cue sits on Drums under Main, Main is blue, and Drums is red
- **THEN** the left edge of the Executor cell is blue and the right edge is red

#### Scenario: The blend stays in the middle
- **WHEN** a cue sits on Drums under Main, Main is blue, and Drums is red
- **THEN** a solid blue run remains on the left, a solid red run remains on the right, and the blend between them is centered

### Requirement: A click selects that cue
A click on a cue MUST select that cue and clear every other selection. The click MUST NOT change that cue's fields. The list MUST NOT show a checkbox column.

#### Scenario: A click replaces the selection
- **WHEN** two cues are selected and the user clicks a third cue
- **THEN** only the third cue is selected

#### Scenario: The list has no checkbox column
- **WHEN** the cue list is open
- **THEN** no column is a checkbox

### Requirement: Shift-click extends the selection
Shift-click MUST select every visible cue from the range start to the clicked cue, in the order shown, and MUST keep that range selected. The range start is the cue of the last plain click, or the first shown cue after Command-A. After the selection is cleared, the next shift-click MUST select only the clicked cue. When nothing is shown, the next shift-click MUST select only the clicked cue. Shift-click MUST NOT start editing a field.

#### Scenario: Shift-click takes the rows between
- **WHEN** the user clicks the cue at 2 seconds and shift-clicks the cue at 8 seconds
- **THEN** every visible cue from 2 seconds through 8 seconds is selected

#### Scenario: Shift-click after Command-A starts at the top
- **WHEN** the user presses Command-A and then shift-clicks the third shown cue
- **THEN** the selection is the first shown cue through that third cue

#### Scenario: Shift-click after a clear selects one cue
- **WHEN** the user presses Command-A, presses Escape, and then shift-clicks a cue
- **THEN** only that cue is selected

### Requirement: Command-click toggles one cue
Command-click MUST add the clicked cue when it is not selected and remove it when it is selected. Other selected cues MUST stay selected. It MUST NOT start editing a field.

#### Scenario: Command-click adds one cue
- **WHEN** one cue is selected and the user command-clicks another cue
- **THEN** both cues are selected

#### Scenario: Command-click removes one cue
- **WHEN** two cues are selected and the user command-clicks one of them
- **THEN** only the other cue stays selected

### Requirement: A right-click colors the row
A right-click on a cue MUST open one menu. The menu MUST show Color and MUST NOT show a color wheel or a Clear control. Choosing Color MUST open the Color modal and MUST NOT write a color. The color MUST tint every cell of that row except the Executor column. While the row is selected, the Name cell MUST show the same selection highlight as the Cue cell. Clearing the color from the Color modal MUST remove that tint. Setting or clearing the color MUST NOT rewrite the marker name.

#### Scenario: The menu shows Color
- **WHEN** the user right-clicks a cue
- **THEN** the menu shows Color and does not show a color wheel or Clear

#### Scenario: The row takes the cue color
- **WHEN** the user sets a cue's color to red from its Color modal
- **THEN** that row is tinted red, the Executor cell is not tinted red, and the marker name is unchanged

#### Scenario: A selected Name cell shows the highlight
- **WHEN** a cue's row is tinted red and that cue is selected
- **THEN** the Name cell shows the same selection highlight as the Cue cell

#### Scenario: An unselected Name cell shows the cue color
- **WHEN** a cue's row is tinted red and that cue is not selected
- **THEN** the Name cell is tinted red

#### Scenario: Clearing the color removes the tint
- **WHEN** a cue's row is tinted and the user clears the color from its Color modal
- **THEN** the row has no cue tint and the marker name is unchanged

### Requirement: A selection shares one color
When the clicked cue is selected and more than one cue is selected, the Color modal MUST apply to every selected cue in the open project. When the clicked cue is not selected, the Color modal MUST apply only to that cue. Those cues are fixed when Color is chosen.

#### Scenario: Three selected cues take one color
- **WHEN** three cues are selected and the user sets red from the Color modal of one of them
- **THEN** all three rows are tinted red

#### Scenario: A selected Name cell does not stay red
- **WHEN** three cues are tinted red and stay selected
- **THEN** each Name cell shows the selection highlight

#### Scenario: A cue outside the selection is colored alone
- **WHEN** two cues are selected and the user sets blue from the Color modal of a cue that is not selected
- **THEN** only that cue's row is tinted blue and the two selected cues are unchanged

#### Scenario: A later selection change stays out
- **WHEN** the Color modal is open for one cue and the user selects other cues before setting red
- **THEN** only the cue the modal was opened for is tinted red

### Requirement: The toolbar leaves rename off the row
The toolbar MUST NOT show Name, Interval, or Rename.

#### Scenario: The toolbar has no rename fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show Name, Interval, or Rename

### Requirement: Every column can move
The user MUST be able to drag any column heading to another place. The list MUST leave that order in place on the next draw.

#### Scenario: Name stays where it was dragged
- **WHEN** the user drags the Name heading to another place
- **THEN** Name remains in that place on the next draw

### Requirement: A cell rests as text
A cell MUST show its text without an input until that field is edited. A plain click on a cue that is not selected MUST only select it. A plain click on a field of a cue that is already selected MUST start editing that field. Shift-click and Command-click MUST NOT start editing a field.

#### Scenario: The first click only selects
- **WHEN** the user clicks a cue that is not selected
- **THEN** that cue is selected and no field is being edited

#### Scenario: The next click edits the field
- **WHEN** a cue is selected and the user clicks its name
- **THEN** the name field is being edited

### Requirement: The menu adds a cue above or below
The menu MUST offer Add above and Add below. Each MUST create one cue on the clicked cue's track, with one marker, using the executor numbering rules. Command, fade, and delay MUST be empty. Add above MUST place it halfway to the previous visible cue, or one second earlier when none is earlier. Add below MUST place it halfway to the next visible cue, or one second later. The new marker id MUST NOT be copied into the cue number. Other marker names MUST stay unchanged.

#### Scenario: Add above sits between two cues
- **WHEN** cues at 2 seconds and 8 seconds have no numbered cue number and the user adds above the cue at 8 seconds
- **THEN** a new cue is at 5 seconds on that same track, its cue number is 1, and its cue name is "Cue 1"

#### Scenario: Add below the last cue
- **WHEN** the last cue is at 8 seconds, the executor has no numbered cue, and the user adds below it
- **THEN** a new cue is at 9 seconds, its cue number is 1, and its cue name is "Cue 1"

#### Scenario: Add above takes the slot between 2 and 3
- **WHEN** one executor has cue 2 at 2 seconds and cue 3 at 8 seconds and the user adds above the cue at 8 seconds
- **THEN** the new cue is at 5 seconds, its cue number is 2.1, and its cue name is "Cue 2.1"

### Requirement: The menu deletes the cue
The menu MUST offer Delete. Delete MUST ask in English whether to delete this cue, or these cues when more than one would be removed, and MUST remove them only after confirmation. When the clicked cue is selected and more than one cue is selected, Delete MUST remove every selected cue. When the clicked cue is not selected, Delete MUST remove only that cue. Delete MUST NOT rewrite the names of the cues that remain. A marker MUST be removed only when no other cue item references its id.

#### Scenario: Delete asks before it removes a cue
- **WHEN** the user chooses Delete and declines the question
- **THEN** the cue stays

#### Scenario: Delete removes one cue
- **WHEN** the user deletes a cue that is not selected and confirms
- **THEN** that cue's item and marker are gone and the other cues keep their names

#### Scenario: Delete removes the selection
- **WHEN** three cues are selected and the user deletes from the menu of one of them and confirms
- **THEN** all three cues are gone

#### Scenario: A shared marker stays
- **WHEN** the user deletes the owner of a marker id that a second item still carries
- **THEN** the item is gone and the marker stays

### Requirement: The toolbar explains the syntax
The toolbar MUST show a Help icon immediately left of the settings gear, with a vertical line between them. The settings gear MUST stay the rightmost control. Opening Help MUST show that test 1 counts up, that test 1x2 repeats a block of names, that a slash sets the step, and that 11x2/0.5 and 11.2 x4/0.2 repeat a block of numbers. The row menu MUST NOT show Help.

#### Scenario: Help sits left of settings
- **WHEN** the cue list is open
- **THEN** Help is left of the settings gear and a vertical line separates them

#### Scenario: Help shows both syntaxes
- **WHEN** the user opens Help
- **THEN** it shows test 1, test 1x2, 11x2/0.5, and 11.2 x4/0.2

### Requirement: Renumber does not change a rename
A rename MUST keep its current rules. A renumber syntax MUST NOT change the names a rename writes.

#### Scenario: A renumber syntax still renames by one
- **WHEN** six cues are selected and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

### Requirement: Renumbering uses the same cues as rename
Renumber MUST apply to the same cues a rename from the Name cell of that cue would, and to no other cue.

#### Scenario: A cue outside the selection stays
- **WHEN** two cues are selected, a third cue is not, and the user renumbers from the Cue cell of one selected cue
- **THEN** the third cue number is unchanged

#### Scenario: A cue outside the selection is renumbered alone
- **WHEN** two cues are selected and the user renumbers from the Cue cell of a cue that is not selected
- **THEN** the two selected cue numbers are unchanged

### Requirement: Renumbering follows time
Renumber MUST take its cues in time order. The syntax MUST supply the start, and the earliest cue MUST receive that start.

#### Scenario: The earlier cue receives the start
- **WHEN** the selected cues are at 10 seconds and at 2 seconds and the user renumbers them with "11"
- **THEN** the cue at 2 seconds has cue number 11 and the cue at 10 seconds has cue number 12

### Requirement: Renumbering leaves the other fields
Renumber MUST NOT change a cue name, command, fade, delay, color, or marker id.

#### Scenario: The name stays while the number counts
- **WHEN** two selected cues are named "hit" and "lamp" and the user renumbers them with "11"
- **THEN** the names are still "hit" and "lamp", the marker ids are unchanged, and the cue numbers in time order are 11 and 12

### Requirement: A plain start counts by one
A renumber whose text is a whole or decimal number MUST count by 1 from that number. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Six cues count from 1
- **WHEN** six cues are selected and the user renumbers them with "1"
- **THEN** the cue numbers in time order are 1, 2, 3, 4, 5, and 6

### Requirement: A slash sets the step
A renumber whose text is a number, a slash, and a step of at least 0.01 MUST add that step for each following cue. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Hundredths from 1
- **WHEN** six cues are selected and the user renumbers them with "1/0.01"
- **THEN** the cue numbers in time order are 1, 1.01, 1.02, 1.03, 1.04, and 1.05

#### Scenario: Tenths cross a whole number
- **WHEN** three cues are selected and the user renumbers them with "1.5/0.5"
- **THEN** the cue numbers in time order are 1.5, 2, and 2.5

### Requirement: An x repeats a block of steps
A renumber whose text is a start, x, a whole number N of at least 1, a slash, and a step of at least 0.01 MUST write N values spaced by that step and then start again. Spaces around the x MUST be allowed. A missing step MUST count as 1. A whole result MUST be written with no decimal point. Any other result MUST be written as the exact decimal sum, with trailing zeros omitted.

#### Scenario: Two halves from 11
- **WHEN** two cues are selected and the user renumbers them with "11x2/0.5"
- **THEN** the cue numbers in time order are 11 and 11.5

#### Scenario: Four steps from 11.2
- **WHEN** four cues are selected and the user renumbers them with "11.2 x4/0.2"
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, and 11.8

#### Scenario: A block of four repeats
- **WHEN** six cues are selected and the user renumbers them with "11.2 x4/0.2"
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, 11.8, 11.2, and 11.4

### Requirement: A rejected renumber syntax changes nothing
A step below 0.01, a step of zero, a negative step, or a syntax that is not a number MUST leave every selected cue number unchanged.

#### Scenario: A thousandth is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/0.009"
- **THEN** every selected cue number is unchanged

#### Scenario: Zero is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/0"
- **THEN** every selected cue number is unchanged

#### Scenario: A negative step is rejected
- **WHEN** six cues are selected and the user renumbers them with "1/-1"
- **THEN** every selected cue number is unchanged

#### Scenario: A word is rejected
- **WHEN** six cues are selected and the user renumbers them with "abc"
- **THEN** every selected cue number is unchanged

### Requirement: The Cue column counts across the selection
When more than one cue is selected and the edited cue is among them, a Cue edit MUST number every selected cue from the typed syntax, including the first, in time order. A comma in a number MUST be read as a point. `X` MUST be read as `x`. The undo MUST be TCM Number. The row menu MUST NOT show Renumber.

#### Scenario: Four cues count from 1
- **WHEN** four cues are selected, the edited cue is among them, and the user types 1 into the Cue cell
- **THEN** the cue numbers in time order are 1, 2, 3, and 4

#### Scenario: Time order wins over click order
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, and the user types 1 into the Cue cell of either
- **THEN** the cue at 2 seconds has cue number 1 and the cue at 10 seconds has cue number 2

#### Scenario: A slash sets the step from the cell
- **WHEN** four cues are selected and the user types 1/0.5 into the Cue cell
- **THEN** the cue numbers in time order are 1, 1.5, 2, and 2.5

#### Scenario: A comma sets the same step
- **WHEN** four cues are selected and the user types 1/0,5 into the Cue cell
- **THEN** the cue numbers in time order are 1, 1.5, 2, and 2.5

#### Scenario: A step without a block counts straight through
- **WHEN** four cues are selected and the user types 5.2/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 5.4, 5.6, and 5.8

#### Scenario: A block without a step uses 1
- **WHEN** four cues are selected and the user types 5.2x2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 6.2, 5.2, and 6.2

#### Scenario: A capital X is the same block
- **WHEN** four cues are selected and the user types 5.2X2 into the Cue cell
- **THEN** the cue numbers in time order are 5.2, 6.2, 5.2, and 6.2

#### Scenario: A block repeats from the cell
- **WHEN** four cues are selected and the user types 11.2 x4/0.2 into the Cue cell
- **THEN** the cue numbers in time order are 11.2, 11.4, 11.6, and 11.8

#### Scenario: The row menu has no Renumber
- **WHEN** the user opens a cue menu
- **THEN** the menu does not show Renumber

### Requirement: A lone Cue edit keeps one cue
When only one cue is selected, or the edited cue is not selected, a Cue edit MUST change only that cue's number.

#### Scenario: One cue keeps its typed number
- **WHEN** one cue is selected and the user types 5 into its Cue cell
- **THEN** that cue number is 5 and no other cue number changes

### Requirement: A repeated cue number shows a warning
When a cue has a non-empty cue number that appears on at least one other cue of the same executor, the Cue cell MUST show a warning icon while that cell is not being edited. An empty cue number MUST NOT count as a repeated number. Cues on another executor with the same number MUST NOT count.

#### Scenario: Same number on one executor
- **WHEN** two cues on executor Main both have cue number 1
- **THEN** each Cue cell shows the warning icon

#### Scenario: Empty is not a duplicate
- **WHEN** two cues on executor Main both have an empty cue number
- **THEN** neither tooltip says that a cue number also appears on this executor

#### Scenario: Another executor does not count
- **WHEN** a cue on Main has cue number 1 and a cue on Wash has cue number 1
- **THEN** neither Cue cell shows the warning icon for that number alone

### Requirement: The warning lists the other times
Hovering the warning icon of a repeated cue number MUST say that this cue number also appears on this executor, and MUST list every other time of a cue on the same executor with the same cue number. The hovered cue's own time MUST NOT appear. Times MUST use the same hours, minutes, seconds, and frames form as the Time column.

#### Scenario: Two other calls
- **WHEN** three Main cues at 2.000, 5.000, and 8.000 all have cue number 1, and the user hovers the warning on the cue at 5.000
- **THEN** the tooltip is "Cue number 1 also appears on this executor at 00:00:02:00 and 00:00:08:00"

### Requirement: A duplicate cue lists other times as a clock
The duplicate-cue tooltip MUST name each other time as hours, minutes, seconds, and frames.

#### Scenario: Two other calls use the clock
- **WHEN** the other times are 2 seconds and 8 seconds
- **THEN** the tooltip includes 00:00:02:00 and 00:00:08:00

### Requirement: Executor headers show the executor color
Side by side and Tabs MUST show a Track column. A cue on a child track MUST name only that child track and MUST NOT include the executor name. A cue on the executor track MUST name that executor. The cell MUST use only the track color. Showing the name MUST NOT write a marker or add an undo step. Each executor header MUST use that executor's color. In side by side the header MUST fill the column width. A tab MUST use its executor's color.

#### Scenario: Side by side fills the header
- **WHEN** the layout is side by side, an executor has a color, and a cue sits on a child track
- **THEN** that column's header is filled with the executor color across its width and the Track cell names the child track without the executor name

#### Scenario: A tab uses the executor color
- **WHEN** the layout is tabs, an executor has a color, and a cue sits on a child track
- **THEN** that tab uses the executor color and the Track cell names the child track without the executor name

#### Scenario: Tabs name the executor track
- **WHEN** the layout is tabs and a cue sits on the Drums track with no child track
- **THEN** the Track cell reads Drums

#### Scenario: Side by side names the executor track
- **WHEN** the layout is side by side and a cue sits on the Drums track with no child track
- **THEN** the Track cell reads Drums

#### Scenario: The executor track keeps its color
- **WHEN** the layout is tabs, a cue sits on Drums with no child track, and Drums has a color
- **THEN** the Track cell is filled with that color and the text reads Drums

#### Scenario: A child track stays unqualified
- **WHEN** the layout is tabs and a cue sits on Hats under Drums
- **THEN** the Track cell reads Hats and does not read Drums or a slash

#### Scenario: An executor with no name stays blank
- **WHEN** the layout is tabs and a cue has no executor name and no child track
- **THEN** the Track cell is blank and the user sees no message

### Requirement: A row jumps to its cue
Every cue row MUST start with a Jump to cue triangle. Activating it MUST move the edit cursor to that cue's time and MUST seek playback there while playback is running. The cue itself MUST stay where it is. The triangle on the last played cue MUST use the playhead color. Every other triangle MUST keep the idle color.

#### Scenario: Jump seeks the cue
- **WHEN** the user activates Jump to cue on a cue at 10 seconds while playback is running
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: The last played triangle takes the playhead color
- **WHEN** a cue is the last played cue
- **THEN** its Jump to cue triangle uses the playhead color and the other triangles do not

### Requirement: A passed cue is muted
While live mode is on, a cue before the play position that is not the current cue MUST draw its text in the muted color. The current cue and later cues MUST keep the normal text color.

#### Scenario: An earlier cue is muted
- **WHEN** live mode is on, one cue is before the play position, and a later cue is the current cue
- **THEN** the earlier cue's text is muted and the current cue's text is not

### Requirement: The current cue is distinct from the selection
The last played cue MUST be drawn as a frame around its row in the playhead color. The row MUST NOT be filled with the playhead color. A selected row MUST keep the selection color. The Time cell and the Delta cell of the last played cue MUST use the play color whether or not live mode is on. A cue color MUST start at the Cue column and MUST NOT tint Time, Delta, or Executor.

#### Scenario: The playhead is not the selection
- **WHEN** the play cursor color is the same as the selection color and that cue is the last played cue
- **THEN** the row is outlined in a color that is not the selection color and the row fill is not the playhead color

#### Scenario: Live mode marks time and delta
- **WHEN** live mode is on and a colored cue is the last played cue
- **THEN** its Time and Delta cells use the play color and its Cue cell keeps the cue color

#### Scenario: Time and delta stay marked with live mode off
- **WHEN** live mode is off and a cue is the last played cue
- **THEN** its Time and Delta cells use the play color

### Requirement: Jump is an icon switch
Jump MUST show its icon and the word Jump, and MUST look armed while jump mode is on. Activating it MUST toggle jump mode. The cue list MUST open with jump mode off.

#### Scenario: Jump is an icon
- **WHEN** the cue list is open and jump mode is off
- **THEN** the Jump control shows an icon and the word Jump, shows no checkbox, and is not armed

#### Scenario: Jump is the switch
- **WHEN** the user activates the Jump control
- **THEN** jump mode turns on and the control looks armed

#### Scenario: Turning Jump on stays put
- **WHEN** playback is at 8 seconds and the user turns jump mode on
- **THEN** playback stays at 8 seconds

### Requirement: Jump mode follows one cue row
While jump mode is on, a left click on a cue row MUST move the edit cursor to that cue's time and MUST seek playback there while playback is running. A click MUST jump again when that row is already selected. The click MUST still perform its selection gesture. The cue MUST stay at that time. The marker name and the marker id MUST stay unchanged. A click inside a field that is already in edit mode MUST NOT jump.

#### Scenario: A row click seeks the cue
- **WHEN** jump mode is on, playback is running, and the user clicks the row of a cue at 10 seconds
- **THEN** playback seeks to 10 seconds, that cue is selected, and the cue stays at 10 seconds

#### Scenario: A second click seeks again
- **WHEN** jump mode is on, the row of the cue at 10 seconds is already selected, playback is running, and the user clicks it again
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: Shift-click seeks the clicked row
- **WHEN** jump mode is on, playback is running, and the user shift-clicks the row of a cue at 10 seconds
- **THEN** playback seeks to 10 seconds and the shifted range stays selected

#### Scenario: A field in edit mode stays put
- **WHEN** jump mode is on, playback is at 8 seconds, and the user clicks inside the Name field that is already in edit mode
- **THEN** playback stays at 8 seconds

### Requirement: Jump mode off leaves playback
While jump mode is off, a left click on a cue row MUST NOT move the play position and MUST NOT rewrite a marker name or a marker id.

#### Scenario: Playback stays
- **WHEN** jump mode is off, playback is at 8 seconds, and the user clicks the row of a cue at 30 seconds
- **THEN** playback stays at 8 seconds, that cue is selected, and that marker name and id stay unchanged

### Requirement: The row triangle ignores jump mode
The Jump to cue triangle MUST move the edit cursor to that cue and MUST seek playback there while playback is running, whether jump mode is on or off.

#### Scenario: The triangle jumps while jump mode is off
- **WHEN** jump mode is off and the user activates Jump to cue on a cue at 10 seconds while playback is running
- **THEN** playback seeks to 10 seconds and the cue stays at 10 seconds

#### Scenario: The triangle jumps while jump mode is on
- **WHEN** jump mode is on and the user activates Jump to cue on a cue at 4 seconds while playback is running
- **THEN** playback seeks to 4 seconds and the cue stays at 4 seconds

### Requirement: The selected track sets its own color
An action on the selected track MUST set that track's color. The folder track MUST set the executor color. A child track MUST set that child's color and MUST leave the folder color, the marker names, and the marker colors unchanged. A track outside a folder MUST set its own color and MUST NOT rewrite a marker name.

#### Scenario: The folder sets the executor color
- **WHEN** the selected track is the Main folder and the user sets the color to blue
- **THEN** the Main folder track color is blue and the marker names stay unchanged

#### Scenario: A child sets its own color
- **WHEN** the selected track is Drums under Main and the user sets the color to red
- **THEN** the Drums track color is red, the Main folder color is unchanged, and every marker name and marker color stays unchanged

#### Scenario: A track outside a folder keeps the markers
- **WHEN** the selected track is not an executor and the user sets its color
- **THEN** that track's color changes and every marker name stays unchanged

### Requirement: An idle cue window passes REAPER shortcuts
While the cue window is focused, no text field is being edited, and no menu is open, a REAPER main shortcut MUST run in REAPER, except the Escape that clears a cue selection. The cue list MUST NOT use space, Enter, or the arrow keys to move between its controls.

#### Scenario: Space starts and stops playback
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses space
- **THEN** REAPER starts or stops playback and no cue field changes

#### Scenario: Arrow keys stay with REAPER
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses an arrow key
- **THEN** the cue list does not move a highlight from one control to another

#### Scenario: The Escape that clears a selection stays in the window
- **WHEN** a cue is selected, the window is focused, no text field is being edited, no menu is open, and the user presses Escape
- **THEN** REAPER does not receive that Escape

### Requirement: A cue text field keeps keystrokes
While the search field or a cue cell is being edited, keystrokes MUST go to that field and MUST NOT run the REAPER shortcut for that key. Escape MUST leave the field.

#### Scenario: Space types into the search field
- **WHEN** the search field is being edited and the user presses space
- **THEN** the search text gains a space and playback does not start or stop

#### Scenario: Escape returns the next shortcut to REAPER
- **WHEN** a cue cell is being edited and the user presses Escape
- **THEN** the cell stops editing, and the next space press starts or stops playback

### Requirement: An open cue menu keeps keystrokes
While a cue-list menu is open, keystrokes MUST stay in the menu and MUST NOT run the REAPER shortcut for that key.

#### Scenario: Space does not play while a menu is open
- **WHEN** a cue-list menu is open and the user presses space
- **THEN** playback does not start or stop

### Requirement: Command-Backspace deletes the selection from the cue window
While the cue window is focused and no text field is being edited, Command-Backspace MUST start the same confirmation as the menu Delete action for the selected cues.

#### Scenario: Command-Backspace asks before it removes cues
- **WHEN** cues are selected, no text field is being edited, and the user presses Command-Backspace
- **THEN** REAPER asks whether to delete those cues

### Requirement: The same frame on one executor is an error
Two or more cues on one executor whose times show the same hours, minutes, seconds, and frames MUST be one error. The clock MUST use the project frame rate, and an unset rate MUST use 30. A different frame, another executor, or an empty executor MUST NOT be that error. The cues MUST stay stored and the window MUST stay open.

#### Scenario: Two cues share a frame
- **WHEN** two cues on executor Main are at 1.000 seconds and 1.020 seconds and the frame rate is 25
- **THEN** those cues are one time error at 00:00:01:00 and both cues stay stored

#### Scenario: The next frame is separate
- **WHEN** one Main cue is at 1.000 seconds, another Main cue is at 1.040 seconds, and the frame rate is 25
- **THEN** there is no time error

#### Scenario: Another executor does not count
- **WHEN** a Main cue and a Wash cue are both at 1.000 seconds
- **THEN** there is no time error

#### Scenario: An empty executor does not count
- **WHEN** two cues with an empty executor are both at 1.000 seconds
- **THEN** there is no time error

#### Scenario: Child tracks share the executor
- **WHEN** two cues on different child tracks of Main show the same clock
- **THEN** those cues are one time error

### Requirement: The toolbar shows a time clash
While at least one time error exists, the toolbar MUST show a warning control immediately left of Help. Hovering it MUST show Time clash. Help MUST stay immediately left of the settings gear, and the gear MUST stay the rightmost control. With no time error, that control MUST be absent. Search, either filter, and the layout MUST NOT hide a time error.

#### Scenario: The warning sits left of Help
- **WHEN** a time error exists and the cue list is open
- **THEN** the warning control is immediately left of Help, Help is immediately left of the settings gear, and the gear is the rightmost control

#### Scenario: No error hides the control
- **WHEN** no two cues on one executor share a frame
- **THEN** the toolbar does not show the time-clash control

#### Scenario: A hidden cue still counts
- **WHEN** search hides both cues of a time error
- **THEN** the toolbar still shows the time-clash control

### Requirement: Choosing a time clash jumps there
Opening the control MUST list each time error once, as the executor name, a space, and the clock. More than two cues on that frame MUST stay one entry. Entries MUST be in time order, and a shared time MUST be ordered by executor name. Choosing an entry MUST move the edit cursor to the earliest cue in that error and MUST seek playback there while playback is running. Every cue MUST stay at its time.

#### Scenario: Three cues are one entry
- **WHEN** three Main cues show 00:00:01:00 and the user opens the time-clash control
- **THEN** the list contains one entry, Main 00:00:01:00

#### Scenario: Two executors share a frame
- **WHEN** Wash and Main each have a time error at 00:00:02:00 and the user opens the control
- **THEN** the entries are Main 00:00:02:00 and then Wash 00:00:02:00

#### Scenario: Jump seeks the earliest cue
- **WHEN** the clashing cues are at 1.000 seconds and 1.020 seconds, playback is running, and the user chooses that entry
- **THEN** playback seeks to 1.000 seconds and both cues stay at their times

### Requirement: A lone Cue edit accepts only a number
When only one cue is selected, or the edited cue is not selected, the Cue cell MUST accept only an empty value, a non-negative number with at most three digits after the separator, or that number with a trailing separator and no further digits. A point or a comma is the separator. Any other character, a second separator, and a fourth decimal digit MUST NOT appear.

#### Scenario: Three decimal digits stay
- **WHEN** the user types 12.345 into a lone Cue cell
- **THEN** the cell shows 12.345

#### Scenario: A comma can be typed
- **WHEN** the user types 2,5 into a lone Cue cell
- **THEN** the cell shows 2,5 while it is being edited

#### Scenario: A trailing separator can be typed
- **WHEN** the user types 2. into an empty lone Cue cell
- **THEN** the cell shows 2.

#### Scenario: A letter does not appear
- **WHEN** the user types a into an empty lone Cue cell
- **THEN** the cell stays empty

#### Scenario: A fourth decimal digit does not appear
- **WHEN** a lone Cue cell shows 1.001 and the user types another digit
- **THEN** the cell still shows 1.001

#### Scenario: A slash does not appear on one cue
- **WHEN** one cue is selected and the user types a slash into its Cue cell
- **THEN** the slash does not appear

### Requirement: A lone Cue commit stores a point
A commit of a lone Cue edit MUST store an empty value as empty. A number MUST be stored with a point, with no leading zeros, no trailing separator, and no trailing zeros. A whole number MUST have no decimal point. A commit that is not empty and not a number MUST leave the stored cue number unchanged, and the cell MUST then show that stored value.

#### Scenario: A comma is stored as a point
- **WHEN** the user commits 2,50 in a lone Cue cell
- **THEN** the stored cue number is 2.5

#### Scenario: A trailing separator stores the whole number
- **WHEN** the user commits 2. in a lone Cue cell
- **THEN** the stored cue number is 2

#### Scenario: Leading zeros are dropped
- **WHEN** the user commits 02 in a lone Cue cell
- **THEN** the stored cue number is 2

#### Scenario: A lone separator leaves the stored number
- **WHEN** the stored cue number is 4 and the user commits a lone separator
- **THEN** the stored cue number is still 4 and the cell shows 4

### Requirement: Fade and Delay accept only a number
The Fade cell and the Delay cell MUST accept only an empty value, a non-negative number with at most two digits after the separator, or that number with a trailing separator and no further digits. This MUST hold when one cue is edited and when several cues are selected. A point or a comma is the separator. Any other character, a second separator, and a third decimal digit MUST NOT appear.

#### Scenario: Two decimal digits stay in Fade
- **WHEN** the user types 1.25 into Fade
- **THEN** the cell shows 1.25

#### Scenario: A third decimal digit does not appear
- **WHEN** Fade shows 1.25 and the user types another digit
- **THEN** the cell still shows 1.25

#### Scenario: Fade rejects a letter
- **WHEN** the user types a into an empty Fade cell
- **THEN** the cell stays empty

#### Scenario: Fade rejects a minus
- **WHEN** the user types a minus into an empty Fade cell
- **THEN** the cell stays empty

#### Scenario: A second separator does not appear
- **WHEN** Fade shows 1.2 and the user types another point
- **THEN** the cell still shows 1.2

#### Scenario: Delay uses the same rule
- **WHEN** the user types 0,5 into Delay
- **THEN** the cell shows 0,5 while it is being edited

### Requirement: A fade or delay commit stores a point
A commit of Fade or Delay MUST store an empty value as empty and MUST clear that field. A number MUST be stored with a point, with no leading zeros, no trailing separator, and no trailing zeros. A whole number MUST have no decimal point. A commit that is not empty and not a number MUST leave the stored value unchanged, and the cell MUST then show that stored value. The same value MUST be written to every selected cue when several cues are selected.

#### Scenario: Fade 2,50 is stored as 2.5
- **WHEN** the user commits 2,50 in Fade on a cue whose marker name is `{Main}`
- **THEN** that marker name includes `[fade=2.5]`

#### Scenario: A whole fade has no point
- **WHEN** the user commits 2.00 in Fade on a cue whose marker name is `{Main}`
- **THEN** that marker name includes `[fade=2]`

#### Scenario: An empty fade clears it
- **WHEN** the user clears Fade on a cue whose marker name is `{Main} [fade=2]`
- **THEN** the marker name is `{Main}`

#### Scenario: asdf stays until a number replaces it
- **WHEN** Fade shows asdf and the user leaves the cell without a number
- **THEN** the stored fade is still asdf and the cell shows asdf

#### Scenario: Clearing asdf removes it
- **WHEN** Fade shows asdf and the user clears Fade
- **THEN** the stored fade is empty

#### Scenario: One delay for two cues
- **WHEN** two cues are selected and the user commits 0,5 in Delay
- **THEN** both markers include `[delay=0.5]`

### Requirement: A selection Cue edit accepts numbering syntax
When more than one cue is selected and the edited cue is among them, the Cue cell MUST accept empty or numbering syntax: a number of at most three decimal digits, an optional `x` or `X` with a whole block, and an optional slash with a step of that same form. Spaces around `x`, `X`, and the slash are part of that syntax. A trailing separator MUST be accepted while editing. A point or a comma is the separator. Any other character MUST NOT appear.

#### Scenario: A slash step can be typed
- **WHEN** four cues are selected and the user types 1/0.5 into the Cue cell
- **THEN** the cell shows 1/0.5

#### Scenario: A comma step can be typed
- **WHEN** four cues are selected and the user types 1/0,5 into the Cue cell
- **THEN** the cell shows 1/0,5 while it is being edited

#### Scenario: A block can be typed
- **WHEN** four cues are selected and the user types 5.2x2 into the Cue cell
- **THEN** the cell shows 5.2x2

#### Scenario: A letter does not appear in a selection
- **WHEN** four cues are selected and the user types H into the Cue cell
- **THEN** the cell does not show H

#### Scenario: A fourth decimal digit does not appear in a selection
- **WHEN** several cues are selected, the Cue cell shows 1.001, and the user types another digit
- **THEN** the cell still shows 1.001

### Requirement: A non-number Cue edit changes nothing
When more than one cue is selected and the edited cue is among them, a Cue edit that is not empty and is not a number or numbering syntax MUST leave every selected cue number unchanged. An empty edit MUST clear those cue numbers.

#### Scenario: Empty clears the selection
- **WHEN** four cues are selected and the user clears the Cue cell
- **THEN** every selected cue number is empty

#### Scenario: Letters leave the numbers unchanged
- **WHEN** four cues are selected, their cue numbers are 1, 2, 3, and 4, and the user types Hit
- **THEN** the cue numbers stay 1, 2, 3, and 4

### Requirement: A new cue takes the next free whole number
A cue created on an executor, with no numbered cue on that executor at a later time, MUST get the smallest whole number that is greater than every earlier numbered cue on that executor and is not already used there. With no earlier numbered cue, that number MUST be 1. Numbered cues on every sub-track of the executor count. A numbered cue is one whose cue number is a whole number or a decimal with at most three digits after the point. The stored text MUST have no decimal point.

#### Scenario: The first cue on Main is 1
- **WHEN** a cue is created on Main and Main has no numbered cue
- **THEN** the new cue number is 1

#### Scenario: A cue after 4 is 5
- **WHEN** Main has cue 4 and a cue is created after it
- **THEN** the new cue number is 5 and cue 4 is unchanged

#### Scenario: A cue after 2.4 is 3
- **WHEN** the last numbered cue on Main is 2.4 and a cue is created after it
- **THEN** the new cue number is 3

#### Scenario: A used whole number is skipped
- **WHEN** Main has cue 3 at 1 second and cue 2.4 at 5 seconds, and a cue is created after 2.4
- **THEN** the new cue number is 4

#### Scenario: A sub-track shares the executor
- **WHEN** Main has cue 2 on its Drums sub-track and a cue is created later on its Other sub-track
- **THEN** the new cue number is 3

#### Scenario: Another executor starts at 1
- **WHEN** Main has cue 4 and a cue is created on Wash
- **THEN** the Wash cue number is 1

#### Scenario: A non-numeric cue number is ignored
- **WHEN** the only cue on Main has cue number Hit and a cue is created after it
- **THEN** the new cue number is 1

### Requirement: A cue between two numbers takes the first free slot
A created cue between two numbered cues on the same executor MUST get the smallest free number at the coarsest step that fits strictly between the previous and next number. The steps are 1, then 0.1, then 0.01, then 0.001. The previous number is the greatest numbered value at the latest earlier time. The next number is the smallest numbered value at the earliest later time. When none fits, the cue number MUST stay empty.

#### Scenario: A whole number fits between 2 and 5
- **WHEN** Main has cue 2 and cue 5 and a cue is created between them
- **THEN** the new cue number is 3

#### Scenario: The first insert between 2 and 3 is 2.1
- **WHEN** Main has cue 2 and cue 3 and a cue is created between them
- **THEN** the new cue number is 2.1

#### Scenario: The next tenth is 2.2
- **WHEN** Main has cues 2, 2.1, and 3, and a cue is created between 2.1 and 3
- **THEN** the new cue number is 2.2

#### Scenario: A hundredth fits before 2.1
- **WHEN** Main has cues 2, 2.1, and 3, and a cue is created between 2 and 2.1
- **THEN** the new cue number is 2.01

#### Scenario: A thousandth fits before 2.01
- **WHEN** Main has cues 2, 2.01, and 3, and a cue is created between 2 and 2.01
- **THEN** the new cue number is 2.001

#### Scenario: The next thousandth is 2.002
- **WHEN** Main has cue 2 at 3.11 seconds, cue 2.001 at 3.15 seconds, cue 2.01 at 3.20 seconds, cue 2.1 at 3.29 seconds, and cue 3 at 5 seconds, and a cue is created at 3.17 seconds
- **THEN** the new cue number is 2.002

#### Scenario: No grandMA number fits before 2.001
- **WHEN** Main has cue 2 and cue 2.001 and a cue is created between them
- **THEN** the new cue number is empty

#### Scenario: The same earlier time uses its greatest number
- **WHEN** two Main cues at 2 seconds are numbered 2 and 2.5, the next numbered cue is 4, and a cue is created between those times
- **THEN** the new cue number is 3

#### Scenario: An out-of-order gap has no number
- **WHEN** the previous numbered cue is 5, the next numbered cue is 3, and a cue is created between them
- **THEN** the new cue number is empty

#### Scenario: Another executor does not block the slot
- **WHEN** Main has cues 2 and 3, Wash has cue 2.1, and a cue is created on Main between 2 and 3
- **THEN** the new cue number is 2.1

### Requirement: A new numbered cue with no name is named from the number
When a created cue receives a number and its cue name is empty, the name MUST be the word Cue, one space, and that number. A created cue that receives no number MUST keep an empty name. A whole number MUST be written with no decimal point, and trailing zeros MUST be omitted.

#### Scenario: The first cue is named Cue 1
- **WHEN** a cue is created on Main and Main has no numbered cue
- **THEN** the cue name is "Cue 1" and the marker name is `{Main} 1 Cue 1`

#### Scenario: A thousandth keeps three places
- **WHEN** the assigned number is 2.001 and the new cue has no name
- **THEN** the cue number is 2.001 and the cue name is "Cue 2.001"

#### Scenario: Trailing zeros are omitted
- **WHEN** the assigned number falls on 2.1 and the new cue has no name
- **THEN** the cue number is 2.1 and the cue name is "Cue 2.1"

#### Scenario: No number leaves the name empty
- **WHEN** a created cue stays without a number
- **THEN** the cue name is empty

### Requirement: A missing cue number shows its own warning
A cue with an empty cue number, whose command is neither Off nor Kill, MUST show the warning icon on the Cue cell while that cell is not being edited. The tooltip MUST be exactly "Cue number is missing". Off and Kill with an empty cue number MUST NOT show that icon.

#### Scenario: One empty number warns
- **WHEN** one Main cue has an empty cue number and an empty command
- **THEN** its Cue cell shows the warning icon and the tooltip is "Cue number is missing"

#### Scenario: Two empty numbers are not duplicates
- **WHEN** two Main cues both have an empty cue number and an empty command, and the user hovers either warning
- **THEN** the tooltip is "Cue number is missing"

#### Scenario: Off stays quiet
- **WHEN** a Main cue has command Off and an empty cue number
- **THEN** its Cue cell shows no warning icon

#### Scenario: Kill stays quiet
- **WHEN** a Main cue has command Kill and an empty cue number
- **THEN** its Cue cell shows no warning icon

### Requirement: Command-A selects the shown cues
While the cue window is focused, no text field is being edited, and no menu is open, Command-A MUST select every cue that window is showing and MUST leave every other cue unselected. The window owns that selection, keyed by marker id. Command-A MUST NOT change a marker, a cue field, the play position, or the last-played mark, and MUST NOT add an undo step.

#### Scenario: A filtered list selects the shown cues
- **WHEN** the list shows two of three cues and the user presses Command-A
- **THEN** those two cues are selected and the hidden cue is not

#### Scenario: Another tab stays unselected
- **WHEN** Tabs shows one executor and another executor has cues, and the user presses Command-A
- **THEN** only the open tab's cues are selected

#### Scenario: An empty list clears the selection
- **WHEN** the list shows no cues, one cue was selected, and the user presses Command-A
- **THEN** nothing is selected

#### Scenario: A second press stays selected
- **WHEN** the shown cues are already selected and the user presses Command-A again
- **THEN** those same cues stay selected

#### Scenario: A deleted marker is not restored
- **WHEN** a selected cue's marker was removed outside the window and the user presses Command-A
- **THEN** that cue is not selected and no marker is recreated

#### Scenario: A row without a marker id is skipped
- **WHEN** a shown row has no marker id and the user presses Command-A
- **THEN** that row is not selected and no message is shown

#### Scenario: A negative marker id is selected
- **WHEN** a shown cue's marker id is negative and the user presses Command-A
- **THEN** that cue is selected and no message is shown

#### Scenario: Another project is left alone
- **WHEN** the cue window shows one project and another project tab is open, and the user presses Command-A
- **THEN** only the shown project's shown cues change selection

#### Scenario: A missing key query does nothing
- **WHEN** the window cannot query keys and the user presses Command-A
- **THEN** the selection is unchanged and no message is shown

### Requirement: Command-A leaves a text field alone
While a text field in the cue window is being edited, Command-A MUST select that field's text and MUST NOT change which cues are selected.

#### Scenario: A name field keeps the cue selection
- **WHEN** one cue is selected, its name is being edited, and the user presses Command-A
- **THEN** the name text is selected and that cue stays the only selected cue

### Requirement: Command-A stays in the cue window
Command-A that selects the shown cues MUST NOT be sent to the REAPER main window. While the cue window is not focused, or a cue menu is open, Command-A MUST NOT change the cue selection.

#### Scenario: Arrange items stay as they were
- **WHEN** the cue window is focused, no text field is being edited, no menu is open, and the user presses Command-A
- **THEN** the shown cues are selected and the arrange item selection is unchanged

#### Scenario: A menu ignores Command-A
- **WHEN** a cue menu is open and the user presses Command-A
- **THEN** the cue selection is unchanged

#### Scenario: An unfocused window ignores Command-A
- **WHEN** the cue window is not focused and the user presses Command-A
- **THEN** the cue selection is unchanged

### Requirement: The Name cell renames the selection
A cue is keyed by its marker id, and the cue list owns the edit. When more than one cue in the open project is selected and the edited cue is among them, Enter or leaving the Name cell MUST rename every selected cue. Otherwise that edit MUST change only that cue. The row menu MUST NOT show a text field, and opening it MUST NOT write a name. A selection rename is one undo named TCM Rename.

#### Scenario: One cue has no menu field
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show a text field and that cue's name is unchanged

#### Scenario: Rename from the Name cell counts up
- **WHEN** six cues are selected and the user enters "Bump 1" in the Name cell of one of them
- **THEN** the cue names in time order are "Bump 1" through "Bump 6" and the undo is TCM Rename

#### Scenario: A selection menu has no text field
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** the menu does not show a text field and no cue name changes

#### Scenario: A cue without a marker is skipped
- **WHEN** a rename includes a cue whose marker id is missing, nil, or negative
- **THEN** that cue is skipped, the other selected cues are renamed, and the user sees no error

#### Scenario: A name edited outside the window is what the cell shows
- **WHEN** a cue's marker name is changed outside the cue list
- **THEN** the next draw shows that name, and a later rename starts from it

#### Scenario: Another project stays
- **WHEN** cues are renamed in the open project
- **THEN** cues in another project keep their names

#### Scenario: Duplicate names stay
- **WHEN** three cues are selected and the user renames them to "Hit" from the Name cell
- **THEN** every selected cue is named "Hit"

### Requirement: The menu separates add, delete, and color
The menu MUST draw a horizontal separator between adding a cue and Delete, and between Delete and the color controls. The menu MUST NOT draw a separator for a rename group.

#### Scenario: A selection shows two separators
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** a separator sits between Add below and Delete, and between Delete and the color controls

### Requirement: A selected arrange cue item is shown
Selecting exactly one cue item in the arrange view MUST scroll that cue into view and MUST select that cue alone. Other selections in the list MUST be cleared. The cue's fields MUST stay unchanged.

#### Scenario: A click shows that cue
- **WHEN** the user selects one cue item in the arrange view and that cue is outside the visible part of the list
- **THEN** the list shows that cue and that cue is the only selected cue

#### Scenario: The fields stay
- **WHEN** the user selects one cue item in the arrange view
- **THEN** that cue's fields are unchanged

### Requirement: A non-cue item leaves the list
Selecting an arrange item that is not a cue MUST NOT scroll the list and MUST NOT change which cues are selected.

#### Scenario: A video item stays put
- **WHEN** a cue is selected in the list and the user selects an arrange item that is not a cue
- **THEN** the list stays at its scroll position and that cue stays selected

### Requirement: Several cue items leave the list
Selecting more than one cue item MUST NOT scroll the list and MUST NOT change which cues are selected.

#### Scenario: Two cue items stay put
- **WHEN** one cue is selected in the list and the user selects two cue items in the arrange view
- **THEN** the list stays at its scroll position and the original cue stays selected

### Requirement: A hidden cue is not revealed
When search or the executor or track filter hides the selected cue item, the list MUST NOT scroll to it and MUST NOT clear the search or the filter.

#### Scenario: A filtered cue stays hidden
- **WHEN** the search hides a cue and the user selects that cue's item in the arrange view
- **THEN** the list does not show that cue and the search text stays

### Requirement: Each layout shows the selected cue
The list layout MUST scroll its table to the selected cue item. Side by side MUST scroll the column that contains that cue. Tabs MUST show that cue's executor tab and scroll that table.

#### Scenario: Tabs opens the executor
- **WHEN** the layout is tabs, another executor's tab is shown, and the user selects one cue item of a different executor
- **THEN** that executor's tab is shown and that cue is in view

#### Scenario: Side by side scrolls one column
- **WHEN** the layout is side by side and the user selects one cue item in one column
- **THEN** that column shows the cue

#### Scenario: Live mode still opens the clicked executor
- **WHEN** the layout is tabs, live mode is on, the marked cue is on Spot, and the user selects one cue item on Wash
- **THEN** the Wash tab is shown and that cue is in view

#### Scenario: Live mode off opens the clicked executor
- **WHEN** the layout is tabs, live mode is off, Spot is the open tab, and the user selects one cue item on Wash
- **THEN** the Wash tab is shown and that cue is in view

### Requirement: An arrange click does not move playback
Selecting a cue item MUST NOT move the play position and MUST NOT rewrite a marker name or a marker id.

#### Scenario: Playback stays
- **WHEN** playback is at 8 seconds and the user selects a cue item at 30 seconds
- **THEN** playback stays at 8 seconds and that marker name and id stay unchanged

### Requirement: The cue list stays responsive with large shows
With 1000 cues and 40 executors, the cue list MUST stay interactive. Scrolling, live follow, and a row edit MUST NOT become slower as the number of cues outside the viewport grows. A frame MUST do the same order of work as a frame in a 40-cue project, plus the visible rows.

#### Scenario: Scrolling a large show
- **WHEN** the project has 1000 cues and 40 executors and the user scrolls the list
- **THEN** rows follow without a visible stall and the sticky header stays in place

#### Scenario: Live follow in a large show
- **WHEN** live mode is on and the marked cue changes
- **THEN** the list scrolls that cue into view on that frame

#### Scenario: Editing a row in a large show
- **WHEN** the user edits a cue field with 1000 cues loaded
- **THEN** the row shows the new value on the next frame without a whole-list pause

#### Scenario: A repeated cue number
- **WHEN** the list draws the Cue column for many rows
- **THEN** the warning for a repeated number appears with the row and does not lag behind the list

### Requirement: A collapsed frame keeps the list alive
Collapsing, expanding, or clipping the cue window MUST NOT stop the deferred loop or raise an ImGui stack error. After the window is expanded again the list MUST draw the current cues.

#### Scenario: Collapse and expand
- **WHEN** the user collapses the cue window and expands it again
- **THEN** the list draws again with the current cues and no ImGui error is shown

#### Scenario: A frame that draws nothing
- **WHEN** a frame returns before it can draw the window body
- **THEN** the next frame still draws and no frame is left open

### Requirement: A frame error keeps the list recoverable
When a frame raises an error, the system MUST close the open ImGui frame, show one readable message, and draw again on the next frame. After three consecutive failed frames the system MUST stop the loop and report that the list stopped.

#### Scenario: One transient error
- **WHEN** one frame raises an error
- **THEN** the error is shown once and the following frame draws the list again

#### Scenario: Repeated errors
- **WHEN** three frames in a row raise an error
- **THEN** the loop stops and a message says that the cue list stopped

### Requirement: Undo records only real changes
An undo step MUST exist only when a user change wrote something. Entering a cell and leaving it with unchanged text MUST NOT add a step. A fade-handle drag MUST become one undo step. An edit that raises an error MUST close its undo block and MUST NOT leave a half-applied change. An action that finds nothing to change MUST NOT add a step.

#### Scenario: A cell is opened and left
- **WHEN** the user clicks into a cue cell and clicks out without changing the text
- **THEN** no undo step is added and the marker and item are not rewritten

#### Scenario: A fade handle is dragged
- **WHEN** the user drags a cue item's fade handle in the arrange
- **THEN** the whole drag is one undo step whose name is English

#### Scenario: An edit fails
- **WHEN** an edit raises an error after it began
- **THEN** the undo block is closed and the project shows no half-applied edit

#### Scenario: An action has nothing to do
- **WHEN** the new-cue, color, mode, or arrange action finds no selected track or no change
- **THEN** no undo step is added

### Requirement: A typed edit is never discarded
A text the user typed into a cue cell MUST be written, or the field MUST stay open. Leaving the field, opening another field, switching layout, tab, search, filter, or live mode, and closing the window MUST NOT drop a changed value.

#### Scenario: Click from one field into another
- **WHEN** the user types a cue name, then clicks another field of the same row
- **THEN** the cue name is written and the other field opens for editing

#### Scenario: View change while a field is open
- **WHEN** the user switches layout, tab, search, filter, or live mode while a field holds changed text
- **THEN** the changed value is written before the new view draws

#### Scenario: Close the window while a field is open
- **WHEN** the user closes the cue window while a field holds changed text
- **THEN** the changed value is written before the window closes

#### Scenario: An unchanged field
- **WHEN** the user opens a field and leaves it without changing the text
- **THEN** no write and no undo step happen

### Requirement: An unparseable time stays editable
When a Time or Delta cell holds text the parser cannot read, the field MUST stay open with that text and MUST show an English message that names the accepted form. The cue MUST NOT move and the text MUST NOT be replaced by the stored value.

#### Scenario: An invalid time
- **WHEN** the user types `99:99` into a Time cell and leaves the field
- **THEN** the cue does not move, the cell still shows `99:99`, and an English message names the accepted form

#### Scenario: A valid time after a rejection
- **WHEN** the user replaces `99:99` with a valid time and leaves the field
- **THEN** the cue moves and the message clears

### Requirement: The window edits one project
The cue window MUST edit only the REAPER project it shows, which is the project at index 0. When another project tab becomes active, the window MUST NOT change that project and MUST state which project it edits. Returning to the bound project MUST restore editing.

#### Scenario: Another project tab becomes active
- **WHEN** the user activates a different project tab while the cue window is open
- **THEN** the window shows that it edits the first project and refuses edits

#### Scenario: The bound project returns
- **WHEN** the user activates the project the window was opened in
- **THEN** the cue list edits that project again

### Requirement: A cue whose marker is gone stays visible as unlinked
When a cue item stores a marker id that no project marker has, the row MUST stay visible and MUST be marked unlinked. Editing its fields, time, or color from the cue list MUST be refused with an English message. Saving the owning item's notes MUST update the stored fields from the saved lines and MUST NOT create a marker. The row MUST stay unlinked.

#### Scenario: The marker was deleted in REAPER
- **WHEN** a cue item stores marker id 19 and no project marker has id 19
- **THEN** the row says it is unlinked and no marker is created

#### Scenario: An edit on an unlinked row
- **WHEN** the user edits the cue name of an unlinked row in the cue list
- **THEN** nothing is written and the row reports that the marker is missing

#### Scenario: A notes save on an unlinked cue
- **WHEN** the user saves the owning item's notes with a new cue name and marker 19 is gone
- **THEN** the row shows that cue name, the row stays unlinked, and no marker is created

### Requirement: Re-create marker restores the link
The row menu MUST offer Re-create marker for an unlinked row. Re-create MUST create a project marker at the item time with the canonical name from the stored fields, link the new marker id to the item, and use one undo step.

#### Scenario: Re-create the marker
- **WHEN** the user chooses Re-create marker on an unlinked row
- **THEN** a marker exists at the item time with the canonical name from the stored fields and the item links it

#### Scenario: Undo the re-creation
- **WHEN** the user undoes a Re-create marker step
- **THEN** the item is unlinked again and the created marker is gone

### Requirement: An item without a marker id is not a cue
An item that carries cue fields but no marker id MUST NOT be drawn as a cue and MUST NOT take part in the timeline plan.

#### Scenario: The marker line is missing
- **WHEN** an item carries cue fields but no marker id
- **THEN** the cue list does not draw it and the timeline plan does not use it

### Requirement: One marker belongs to one cue
The first cue item that carries a marker id MUST own that marker. A later item with the same id MUST NOT become a second row. The window MUST report how many such duplicate items it ignored. Deleting the owner MUST keep the marker while another item still references its id; that item MUST own the marker on the next scan.

#### Scenario: A copied cue item
- **WHEN** two items carry marker id 19
- **THEN** one row shows cue 19 and the window reports one ignored duplicate

#### Scenario: The owner is deleted
- **WHEN** the owner of a shared marker id is deleted and the other item still carries that id
- **THEN** the marker stays and the other item owns it on the next scan

### Requirement: A failed marker write is reported
When adding or updating a project marker fails, the system MUST NOT cache a marker that does not exist. The row MUST be marked unlinked and the user MUST see that the write failed. A new cue MUST NOT look linked when its marker could not be created.

#### Scenario: The marker cannot be added
- **WHEN** the marker add returns a failure while creating a cue
- **THEN** the item is reported as unlinked and no marker id is stored

### Requirement: Escape clears the cue selection
While the cue window is focused, no text field is being edited, no menu is open, and at least one cue is selected, Escape MUST clear that selection. The window owns the selection, keyed by marker id. That Escape MUST NOT run in REAPER. When no cue is selected, Escape MUST run in REAPER and the selection MUST stay empty.

#### Scenario: Escape clears every selected cue
- **WHEN** the shown cues are selected and the user presses Escape
- **THEN** no cue is selected and REAPER does not receive that Escape

#### Scenario: Escape with nothing selected runs in REAPER
- **WHEN** no cue is selected and the user presses Escape
- **THEN** no cue is selected and REAPER receives that Escape

#### Scenario: Escape leaves an edited field without clearing
- **WHEN** a cue is selected, its name is being edited, and the user presses Escape
- **THEN** the field stops editing and that cue stays selected

#### Scenario: An open menu keeps the selection
- **WHEN** a cue menu is open, cues are selected, and the user presses Escape
- **THEN** those cues stay selected

#### Scenario: An unfocused window ignores Escape
- **WHEN** the cue window is not focused, a cue is selected, and the user presses Escape
- **THEN** that cue stays selected

#### Scenario: A missing key query does nothing
- **WHEN** the window cannot query keys, a cue is selected, and the user presses Escape
- **THEN** that cue stays selected and no message is shown

### Requirement: A plain toolbar click clears the cue selection
A plain click on the toolbar row that lands on no control MUST clear the window's cue selection. A click on Search, the filter, a layout icon, Live, Jump, Time clash, Help, or Settings MUST leave the selection unchanged. A click that closes an open menu MUST leave it unchanged. Command-click and shift-click on the empty toolbar MUST leave it unchanged.

#### Scenario: The empty toolbar clears the selection
- **WHEN** cues are selected and the user plain-clicks the toolbar row between its controls
- **THEN** no cue is selected

#### Scenario: A toolbar control keeps the selection
- **WHEN** cues are selected and the user clicks Live
- **THEN** those cues stay selected

#### Scenario: Dismissing a menu keeps the selection
- **WHEN** a cue menu is open, cues are selected, and the user clicks the empty toolbar
- **THEN** those cues stay selected

#### Scenario: Command-click on the empty toolbar keeps the selection
- **WHEN** cues are selected and the user command-clicks the empty toolbar
- **THEN** those cues stay selected

### Requirement: A clear drops every selected cue
The window owns the selection, keyed by marker id. A clear MUST remove every selected id, from one through many, including an id that is not shown, a negative id, and an id whose marker was removed outside the window. Two items that share one id are one entry. A missing marker MUST NOT be recreated. The user MUST see no message. Cues in another open project MUST stay unchanged.

#### Scenario: A hidden cue is cleared too
- **WHEN** two shown cues and one cue hidden by search are selected and the user presses Escape
- **THEN** none of the three is selected

#### Scenario: A negative id is cleared quietly
- **WHEN** a selected cue's marker id is negative and the user presses Escape
- **THEN** that cue is not selected and no message is shown

#### Scenario: A deleted marker is not restored
- **WHEN** a selected cue's marker was removed outside the window and the user presses Escape
- **THEN** that cue is not selected, the marker is not recreated, and no message is shown

#### Scenario: A shared marker id is one entry
- **WHEN** two cue items share one selected marker id and the user presses Escape
- **THEN** that id is not selected and both items stay

#### Scenario: Another project stays
- **WHEN** the cue window shows one project, another project tab is open, and the user presses Escape
- **THEN** only the shown project's selection is cleared

### Requirement: A clear leaves the show untouched
Clearing the selection MUST NOT change a marker, a cue field, the play position, or the last-played mark, MUST NOT change the arrange item selection, and MUST NOT add an undo step. It MUST clear the shift-click range start. A read of the selection MUST NOT write to the project.

#### Scenario: Markers and playback stay
- **WHEN** cues are selected and the user presses Escape
- **THEN** every marker name and cue field is unchanged, the play position and the last-played mark are unchanged, and no undo step is added

#### Scenario: Arrange items stay selected
- **WHEN** arrange cue items are selected, cues in the window are selected, and the user presses Escape
- **THEN** the arrange item selection is unchanged and the window selection is empty

#### Scenario: The range start is gone
- **WHEN** the user presses Command-A and then Escape
- **THEN** the shift-click range start is clear

### Requirement: The Color modal shows the old and the new color
A cue is keyed by its marker id, and the cue list owns that cue's color. The modal is closed or open. Choosing Color opens it. Closing it returns it to closed. Opening it MUST NOT write. Old is that cue's own color when the modal opens and stays fixed while it is open. New starts equal to Old.

#### Scenario: Old and New start on the cue color
- **WHEN** a cue's own color is red and the user opens its Color modal
- **THEN** Old and New both show red, and the cue stays red

#### Scenario: No own color starts empty
- **WHEN** a cue has no color of its own and the user opens its Color modal
- **THEN** Old and New are empty, not black, and not the executor color

#### Scenario: The first change writes New
- **WHEN** Old is red and the user chooses blue in the open modal
- **THEN** New shows blue, the cue's own color is blue, and Old still shows red

#### Scenario: Closing without a change writes nothing
- **WHEN** the user opens the Color modal and closes it without choosing a color
- **THEN** the cue's own color is unchanged

#### Scenario: A color edited outside stays out of Old
- **WHEN** the modal is open and the marker color is changed outside the cue list
- **THEN** Old stays the color from when the modal opened

#### Scenario: The modal has no number fields
- **WHEN** the Color modal is open
- **THEN** it does not show red, green, and blue number fields

### Requirement: One color drag is one undo
A picker change while the modal is open MUST be one undo named TCM Color. That undo MUST end when the modal closes. Clear MUST end that undo when one is open, write no own color as its own TCM Color undo, and leave the modal open. Opening the menu MUST NOT write.

#### Scenario: A drag is one undo
- **WHEN** the user sets blue and then green in one open modal and then closes it
- **THEN** one undo named TCM Color restores the color from before that modal

#### Scenario: Clear is its own undo
- **WHEN** the user sets blue in the modal and then clears it
- **THEN** New is empty, the cue has no own color, the modal stays open, and a separate TCM Color undo restores blue

#### Scenario: The menu writes nothing
- **WHEN** the user opens the menu and does not choose Color
- **THEN** no cue color changes and no TCM Color undo is added

### Requirement: A missing marker is skipped
A cue is keyed by its marker id. A nil id, a false id, a negative id, and a marker that is gone MUST be skipped. The user MUST see no error. The modal MUST stay open. Other cues chosen with it MUST still take the color. A write in the open project MUST leave every other project unchanged.

#### Scenario: A deleted marker is skipped
- **WHEN** the modal was opened for two cues and one marker is deleted before the user sets red
- **THEN** the remaining cue is red, the modal stays open, and the user sees no error

#### Scenario: A bad id is skipped
- **WHEN** a chosen cue has a nil, false, or negative marker id and the user sets red
- **THEN** that cue is skipped, any other chosen cue is red, and the user sees no error

#### Scenario: Another project stays
- **WHEN** the user sets a cue color in the open project
- **THEN** cues in another project keep their colors

### Requirement: The toolbar shows six transport buttons
The toolbar MUST show six buttons labeled -1s, -10f, -1f, +1f, +10f, and +1s, in that order, immediately after Jump.

#### Scenario: The labels are the deltas
- **WHEN** the cue list is open
- **THEN** the transport buttons read -1s, -10f, -1f, +1f, +10f, and +1s, in that order

### Requirement: A transport button shifts every selected cue
Activating a transport button MUST add its delta to every cue selected in the list and MUST leave every other cue at its time. The cue item and its marker MUST move to the new time. The marker id and the marker name MUST stay unchanged. The selection and the play position MUST stay. The undo MUST be one TCM Time block. With no cue selected, every cue MUST stay at its time.

#### Scenario: Two selected cues move by one frame
- **WHEN** the frame rate is 25, cues at 1 second and 3 seconds are selected, another cue is not, and the user activates +1f
- **THEN** the selected cues are at 1.04 seconds and 3.04 seconds, the other cue stays, and both marker ids and names stay unchanged

#### Scenario: No selection changes nothing
- **WHEN** no cue is selected and the user activates -10f
- **THEN** every cue stays at its time

#### Scenario: Playback stays
- **WHEN** playback is at 8 seconds, a cue at 2 seconds is selected, and the user activates +1s
- **THEN** playback stays at 8 seconds and that cue is at 3 seconds

#### Scenario: A nudge may pass zero
- **WHEN** a selected cue is at 0.5 seconds and the user activates -1s
- **THEN** that cue is at -0.5 seconds

### Requirement: Transport deltas use frames and seconds
-1f and +1f MUST be one project frame. -10f and +10f MUST be ten project frames. -1s and +1s MUST be one second. An unset or non-positive frame rate MUST use 30.

#### Scenario: Ten frames at 25
- **WHEN** the frame rate is 25, a selected cue is at 1 second, and the user activates -10f
- **THEN** that cue is at 0.6 seconds

#### Scenario: One second
- **WHEN** a selected cue is at 1 second and the user activates +1s
- **THEN** that cue is at 2 seconds

#### Scenario: An unset rate uses 30
- **WHEN** the frame rate is unset, a selected cue is at 0, and the user activates +1f
- **THEN** that cue is at 1/30 second

### Requirement: The owning item notes carry the cue block
A cue is keyed by its marker id. The first item that carries that id owns the notes. Those notes MUST list the command, cue number, cue name, fade, and delay, one field on each line. A value MAY be empty. The notes MUST NOT list the marker id or the cue command. Lines that are not these fields MUST stay in their existing order.

#### Scenario: The notes show the stored fields
- **WHEN** a cue's marker id is 19, its command is Go, its cue number is 4, its cue name is hit, its fade is 2, and its delay is 0.5
- **THEN** the owning item's notes list `command=Go`, `cue_number=4`, `cue_name=hit`, `fade=2`, and `delay=0.5`, and do not list `marker=` or `cue_command=`

#### Scenario: Other note text stays
- **WHEN** the owning item's notes also contain the line "keep this"
- **THEN** that line stays, and the cue block stays

#### Scenario: A copied item is not a second editor
- **WHEN** a later item carries the same marker id and its notes are saved with another cue name
- **THEN** the cue name is unchanged and the owning item's notes are unchanged

#### Scenario: A plain item is left alone
- **WHEN** an item's notes are "just a note" and it carries no marker id
- **THEN** the notes stay "just a note" and the cue list does not show it

#### Scenario: Two cues stay independent
- **WHEN** two cues are in the open project and the user saves a new fade on one owning item
- **THEN** the other cue's notes and fade are unchanged

### Requirement: A cue-list edit updates that notes line
Editing a cue's command, cue number, cue name, fade, or delay from the cue list MUST update that field's line on the owning item. Editing the cue command MUST NOT add a cue command line. Every other line MUST stay. A missing line MUST be added. The write MUST be part of that edit's undo and MUST NOT add a second step. The edit MUST NOT move the item or change the marker id.

#### Scenario: Fade becomes 2
- **WHEN** the user sets the fade to 2 in the cue list and the notes contain "keep this"
- **THEN** the notes contain `fade=2` and "keep this", and the marker id is unchanged

#### Scenario: The same undo covers the line
- **WHEN** the user renames one cue from the Name cell
- **THEN** the notes show the new cue name and the only new undo step is the rename

### Requirement: A saved notes edit updates the cue
The cue list MUST apply notes after they have been saved onto the owning item. Text that is still only in the notes window, and cancelling that window, MUST leave the cue unchanged. A saved field line MUST update that stored field, the cue list, the marker name, and the item line. The item time and the marker id MUST stay. A save that changes no stored field MUST NOT add an undo step.

#### Scenario: Saving the fade updates the list
- **WHEN** the owning item's saved notes set `fade=2` on a `{Main}` cue whose command is Go, whose cue number is 4, and whose cue name is hit
- **THEN** the cue list shows fade 2 and the marker name is `{Main} <Go> 4 hit [fade=2]`

#### Scenario: Typing is not applied
- **WHEN** the notes window shows a new fade and the item notes have not been saved
- **THEN** the cue list still shows the stored fade

#### Scenario: Cancel leaves the cue
- **WHEN** the user cancels the notes window
- **THEN** the stored fields, the marker name, and the item time are unchanged

#### Scenario: The same save twice adds one step
- **WHEN** the saved notes already match the stored fields and the cue list refreshes
- **THEN** no undo step is added and the notes are not rewritten

### Requirement: An empty line clears and a missing line comes back
An empty saved field line MUST clear that stored field. A field line that is absent while another field line is present MUST keep the stored field, and that line MUST be written back. A marker line in the notes MUST be removed and MUST NOT change which marker the cue owns.

#### Scenario: An empty fade clears it
- **WHEN** the user saves `fade=` on a cue whose marker name is `{Main} [fade=2]`
- **THEN** the stored fade is empty and the marker name is `{Main}`

#### Scenario: A deleted fade line comes back
- **WHEN** the user saves the notes without a fade line and the stored fade is 2
- **THEN** the stored fade is 2 and the notes contain `fade=2`

#### Scenario: A marker line is left out
- **WHEN** the owning marker id is 19 and the user saves `marker=4`
- **THEN** the notes do not list `marker=`, the cue still owns marker 19, and no marker is created or deleted

### Requirement: Saving the notes is one undo
A saved notes edit that changes a stored field MUST be one undo step named TCM Notes. That step MUST cover the stored fields, the marker name, the item line, and the notes. Undoing it MUST restore the previous notes and the previous fields together. A later refresh MUST NOT apply the undone edit again.

#### Scenario: One step covers the save
- **WHEN** the user saves a new cue name in the notes
- **THEN** one undo step named TCM Notes exists

#### Scenario: Undo restores the notes and the name
- **WHEN** the user undoes that TCM Notes step
- **THEN** the notes and the cue name are the previous values, and a refresh leaves them there

### Requirement: Notes with no field lines keep the cue
When the owning notes contain none of the command, cue number, cue name, fade, or delay lines, a refresh MUST write the block from the stored fields and MUST keep the other text. The stored fields, the marker name, the marker id, and the item time MUST stay. The write MUST be one undo step named TCM Notes. A refresh that still finds none of the field lines MUST write the block again.

#### Scenario: Empty notes get the block back
- **WHEN** a cue's notes are "keep this" and the cue list refreshes
- **THEN** the notes contain the cue block and "keep this", and the cue fields are unchanged

#### Scenario: Undo does not leave the block missing
- **WHEN** the user undoes that restore and the cue list refreshes
- **THEN** the notes contain the cue block again and the cue fields are unchanged

### Requirement: A saved line uses the same field rules
A saved cue number, fade, or delay MUST be stored with the same rules as a commit in that cell. A saved command MUST be empty or one of Go, Goto, Top, On, Off, and Kill. A cue name the marker syntax rejects MUST be left unchanged. A refused line MUST be written back, and every accepted line in that save MUST still be stored. No extra error is shown for a refused line. A cue command line MUST be removed and MUST NOT change the stored cue command.

#### Scenario: A comma fade is stored as a point
- **WHEN** the user saves `fade=2,50` on a cue whose marker name is `{Main}`
- **THEN** the stored fade is 2.5 and the notes contain `fade=2.5`

#### Scenario: A bad command is put back
- **WHEN** the stored command is Go and the user saves `command=Bump` together with `fade=2`
- **THEN** the stored command is Go, the stored fade is 2, and the notes contain `command=Go`

#### Scenario: A rejected cue name is put back
- **WHEN** the stored cue name is hit and the user saves a cue name that contains `{`
- **THEN** the stored cue name is hit and the notes contain `cue_name=hit`

#### Scenario: A cue command line is left out
- **WHEN** the stored cue command is Top and the user saves `cue_command=Other`
- **THEN** the stored cue command is Top and the notes do not list `cue_command=`

### Requirement: A failed marker write is not retried
When the marker exists and its name cannot be written, the stored fields MUST stay unchanged, the saved notes MUST stay, and the row MUST be marked unlinked. The user MUST see that the marker write failed. A later refresh MUST NOT write again while the notes text is unchanged. A marker line MUST NOT create a marker, and the user sees no error for that line.

#### Scenario: The marker name cannot be written
- **WHEN** the user saves a new fade and the marker name cannot be written
- **THEN** the stored fade is unchanged, the row is unlinked, and the user sees that the marker write failed

#### Scenario: The same notes do not retry
- **WHEN** the cue list refreshes again and the notes text is unchanged
- **THEN** no further marker write is attempted and no undo step is added

#### Scenario: A negative marker line creates nothing
- **WHEN** the owning marker id is 19 and the user saves `marker=-1`
- **THEN** the notes do not list `marker=`, the cue still owns marker 19, and no marker is created

### Requirement: Opening the cue window docks it at the bottom
The cue window is one window, and its placement belongs to that window. Each time that window opens, the first frame that draws MUST dock it in the lowest docker whose position is the bottom and MUST leave the arrange view open. A placement saved by an earlier open MUST NOT keep the window out of that docker. A later frame of the same open MUST NOT move the window, so a move or an undock during that open stays until the window is opened again. Reading docker positions MUST NOT write a cue, a marker, the play position, or an undo step. The user sees no message.

#### Scenario: Open docks at the bottom
- **WHEN** the user opens the cue window and one docker is at the bottom
- **THEN** the window is docked in that docker, the arrange view is still open, and no cue, marker, play position, or undo step changes

#### Scenario: The bottom docker is not the first docker
- **WHEN** the docker at the bottom is not the first docker and the user opens the cue window
- **THEN** the window docks in the docker that is at the bottom

#### Scenario: Two dockers report the bottom
- **WHEN** more than one docker reports the bottom and the user opens the cue window
- **THEN** the window docks in the lowest of those dockers

#### Scenario: A saved placement does not keep the window away
- **WHEN** the window was last left in another docker or undocked and the user opens it again
- **THEN** the window docks in the bottom docker

#### Scenario: A later frame leaves a move in place
- **WHEN** the cue window has stayed open past its first drawn frame and the user moves or undocks it
- **THEN** that frame does not move it back to the bottom docker

#### Scenario: An empty project still docks
- **WHEN** the shown project has no cues and the user opens the cue window
- **THEN** the window docks in the bottom docker and no undo step is added

#### Scenario: Another project tab is open
- **WHEN** another project tab is open and the user opens the cue window
- **THEN** the window docks in the bottom docker and the other project is unchanged

### Requirement: A missing bottom docker uses the first docker
When no docker reports the bottom, or the host cannot report positions, the window MUST dock in the first docker and still open. A position reported as unknown MUST NOT count as the bottom. The user sees no message.

#### Scenario: No docker is at the bottom
- **WHEN** every reported position is something other than the bottom and the user opens the cue window
- **THEN** the window docks in the first docker and the user sees no message

#### Scenario: The host cannot report positions
- **WHEN** the host cannot report docker positions and the user opens the cue window
- **THEN** the window docks in the first docker and the user sees no message

#### Scenario: An unknown position is not the bottom
- **WHEN** one docker reports an unknown position, another reports the bottom, and the user opens the cue window
- **THEN** the window docks in the docker that reports the bottom

### Requirement: The cue window takes focus once when it opens
Opening the cue window MUST give that window keyboard focus once, including when its docker is already showing another tab. A later frame of the same open MUST NOT take focus again. After that open, a click in the arrange view MUST leave focus there. When focus cannot be requested, the window MUST still open and the user sees no message.

#### Scenario: Open focuses the cue window
- **WHEN** the user opens the cue window
- **THEN** the cue window has keyboard focus and the user sees no message

#### Scenario: The docker already shows another tab
- **WHEN** the docker the window opens in is showing another tab and the user opens the cue window
- **THEN** the cue window's tab is selected and the cue window has keyboard focus

#### Scenario: A later frame does not take focus
- **WHEN** the cue window has stayed open past its first frame
- **THEN** that frame does not give the cue window keyboard focus

#### Scenario: A click in the arrange view keeps focus
- **WHEN** the cue window is open and the user clicks the arrange view
- **THEN** focus stays in the arrange view

#### Scenario: Focus cannot be requested
- **WHEN** the host cannot give the window keyboard focus and the user opens it
- **THEN** the window still opens and the user sees no message

### Requirement: The user can drag a side-by-side boundary
Side by side MUST show a boundary between each pair of neighboring executor columns. Dragging a boundary MUST move width from one of those columns to the other. While the pointer is over a boundary, or while that boundary is being dragged, the pointer MUST show the horizontal resize cursor. Every other visible column MUST keep its share. The columns MUST stay in executor order.

#### Scenario: The pointer shows the resize cursor
- **WHEN** the pointer is over a side-by-side boundary, or that boundary is being dragged
- **THEN** the pointer shows the horizontal resize cursor

#### Scenario: The left column grows
- **WHEN** side by side shows Main and Wash at equal width and the user drags their boundary so Main gains 40 pixels
- **THEN** Main is 40 pixels wider and Wash is 40 pixels narrower

#### Scenario: A third column stays
- **WHEN** side by side shows Main, Wash, and Spot and the user drags the boundary between Main and Wash
- **THEN** Spot keeps its width

#### Scenario: The order stays
- **WHEN** the executors are Main then Wash and the user drags their boundary
- **THEN** Main stays left of Wash

#### Scenario: A filtered column comes back
- **WHEN** the user has made Wash wider, search hides Wash, and the user clears the search
- **THEN** Wash returns at that wider share

### Requirement: Side by side keeps every column on screen
Every visible executor column MUST stay inside the row. A column MUST stay at least 96 pixels wide unless the row is narrower than 96 pixels for each visible column, in which case the visible columns MUST share the row. One visible column MUST fill the row and MUST show no boundary. No visible column MUST show no boundary and no message.

#### Scenario: A drag stops at the minimum
- **WHEN** side by side shows Main and Wash in a row wide enough for both to be 96 pixels, and the user drags Wash down toward nothing
- **THEN** Wash stays at least 96 pixels wide and Main stays on screen

#### Scenario: A narrow row shares
- **WHEN** side by side shows Main and Wash and the row is 100 pixels wide
- **THEN** each column is 47 pixels wide, the boundary between them is 6 pixels, and both stay on screen

#### Scenario: One column fills the row
- **WHEN** side by side shows only Main
- **THEN** Main fills the row and no boundary is shown

#### Scenario: No executor shows nothing
- **WHEN** side by side has no visible executor
- **THEN** no boundary is shown and the user sees no message

### Requirement: Side-by-side widths belong to the open window
The cue window owns one width weight per executor name while it is open. A name with no weight MUST start as an equal share. Closing the window MUST drop the weights. The project MUST NOT store them. Dragging MUST NOT write a marker, move the play position, or add an undo step. The list layout and tabs MUST show no such boundary.

#### Scenario: The window opens even
- **WHEN** the user opens the cue window and chooses side by side for Main and Wash
- **THEN** Main and Wash have equal width

#### Scenario: Closing drops the widths
- **WHEN** the user makes Wash wider, closes the cue window, and opens it again
- **THEN** Main and Wash have equal width

#### Scenario: A drag writes nothing
- **WHEN** the user drags a side-by-side boundary
- **THEN** every marker name and every marker id stays unchanged and the play position stays

#### Scenario: Tabs have no boundary
- **WHEN** the user chooses the tab layout
- **THEN** no side-by-side boundary is shown

#### Scenario: A renamed executor starts even
- **WHEN** the user has made Drums wider and the folder track is renamed to Kit outside the window
- **THEN** Kit starts at an equal share and no marker changes

#### Scenario: Another project tab leaves the widths
- **WHEN** the cue window shows one project, the user has made Wash wider, and another project tab becomes active
- **THEN** the weights stay and no marker in either project changes

### Requirement: Tab chase is a window switch
The cue window owns one tab-chase switch, shown in the tab layout and labeled Chase. It MUST start on when the window opens and MUST end when the window closes. The project MUST NOT store it. Changing layout or live mode MUST NOT reset it. Turning it MUST NOT write a marker, move the play position, change the marked cue, or add an undo step.

#### Scenario: The window starts chasing
- **WHEN** the user opens the cue window, chooses the tab layout, and turns live mode on
- **THEN** the Chase switch is on and the marked cue's executor tab is shown

#### Scenario: Turning chase off leaves the tab
- **WHEN** live mode is on, the open tab is Wash, and the user turns Chase off while the marked cue is on Spot
- **THEN** Wash stays open

#### Scenario: Turning chase on catches the marked cue
- **WHEN** the open tab is Wash, the marked cue is on Spot, and the user turns Chase on
- **THEN** the Spot tab is shown

#### Scenario: The switch survives the layout
- **WHEN** the user turns Chase off and then chooses the list layout and the tab layout again
- **THEN** Chase stays off

#### Scenario: Closing drops the switch
- **WHEN** the user turns Chase off, closes the cue window, and opens it again
- **THEN** Chase is on

#### Scenario: No marked cue leaves the tab
- **WHEN** live mode is on, Chase is on, and no cue is marked
- **THEN** the open tab stays and the user sees no message

#### Scenario: A cue with no executor tab
- **WHEN** live mode is on, Chase is on, and the marked cue has no executor tab
- **THEN** the open tab stays and the user sees no message

#### Scenario: No executor tabs
- **WHEN** the tab layout has no tabs and the user turns Chase off and on
- **THEN** the user sees no message and no marker changes

#### Scenario: A hidden cue does not open a tab
- **WHEN** search hides the marked cue, live mode is on, and Chase is on
- **THEN** the open tab stays and the search text stays

#### Scenario: Another project tab leaves the switch
- **WHEN** the cue window shows one project, the user turns Chase off, and another project tab becomes active
- **THEN** Chase stays off and no marker in either project changes

### Requirement: Settings offers Land markers
The settings menu MUST contain a Land markers control below a separator, with Framerate above that separator. The menu MUST NOT show Syntax. Activating Land markers MUST close the menu. The window's project owns the markers that control acts on, from none to many.

#### Scenario: The gear shows Land markers
- **WHEN** the user opens the settings gear
- **THEN** Framerate is above a separator, Land markers is below it, and the menu does not show Syntax

#### Scenario: Land markers closes the menu
- **WHEN** the user activates Land markers
- **THEN** the settings menu closes

### Requirement: Land markers runs the landing again
Activating Land markers while the window's project is the active project MUST land that project's unlinked markers and MUST hide the ruler marker lane. The marker id is the key, and that project owns the marker. A pass that creates items MUST be one undo step named TCM Show markers. A pass that creates nothing MUST add no undo step and MUST show no error.

#### Scenario: The button places markers that are still on the ruler
- **WHEN** the window's project is active, it has unlinked markers and no executor, and the user activates Land markers
- **THEN** one plain track named Main holds one item per marker, the ruler marker lane is hidden, and one undo step named TCM Show markers covers the pass

#### Scenario: The button does nothing when every marker is linked
- **WHEN** the window's project is active, every marker is already stored on a cue item, and the user activates Land markers
- **THEN** no track is created, no item is created, no undo step is added, the ruler marker lane is hidden, and the user sees no error

#### Scenario: A marker whose item was deleted
- **WHEN** a cue item that stored a marker id is gone, the marker remains, and the user activates Land markers on the active project
- **THEN** one new item stores that same marker id

### Requirement: Land markers ignores another project tab
While a project tab other than the one the window shows is active, activating Land markers MUST change neither project, MUST leave the ruler marker lane as it was, and MUST show no error.

#### Scenario: The button is used on another tab
- **WHEN** another project tab is active and the user activates Land markers
- **THEN** neither project changes, the ruler marker lane stays as it was, and the user sees no error

### Requirement: A settings gear opens Framerate
The toolbar MUST show a settings gear and MUST NOT show Framerate or Syntax. The gear MUST show no label. Hovering it MUST show Settings. Opening it MUST show Framerate and MUST NOT show Syntax. The project owns the frame rate and the syntax choice. Opening or closing the menu MUST NOT write either and MUST add no undo step.

#### Scenario: Settings opens on the gear
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Framerate, does not show Syntax, and the toolbar shows neither

#### Scenario: Closing the menu writes nothing
- **WHEN** the user opens the settings menu and closes it without a choice
- **THEN** the frame rate and the syntax choice are unchanged and no undo step is added
