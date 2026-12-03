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
A cue created by the action MUST start with an empty cue number, cue name, command, fade, and delay. The system MUST NOT copy the new marker id into the cue number.

#### Scenario: Empty fields under Main
- **WHEN** the action creates a cue on a track under "Main"
- **THEN** the marker name is `{Main}` and the cue number is empty

### Requirement: The cue list shows the cue fields
The system MUST show one row per cue item with the time, the executor folder name, the cue number, the cue name, the command, the fade, and the delay. The sub-track name MUST NOT appear as the executor. The list MUST open without the waveform window.

#### Scenario: Hero under Main
- **WHEN** a cue item on the "Marker" sub-track of "Main" has the cue name "Hero" and the user opens the cue list
- **THEN** that row shows the executor "Main" and the cue name "Hero", and the waveform window is not required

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

### Requirement: The waveform window stays parked
This change MUST NOT add the action or the cue list to the waveform window.

#### Scenario: The waveform script is untouched
- **WHEN** this change is applied
- **THEN** the waveform window script has no cue-list action and no new-cue action

### Requirement: Headings sit on their columns
The cue list MUST place each heading in the same column as its field. The columns MUST be time, delta, Executor, Cue, Name, Command, Fade, and Delay. The list MUST NOT show a Color column or a checkbox column. The time heading MUST read `Time (s)`. The delta heading MUST show Δ and either `prev` or `next`, and MUST NOT be the word Delta. The command heading MUST read Command.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** Time (s) is in the time column, the delta symbol is in the next column, Executor is in the executor column, and Command is in the command column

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
With no interval, a rename whose text does not end in a number MUST give every selected cue that exact cue name.

#### Scenario: Six cues named Bump
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump"
- **THEN** every selected cue is named "Bump"

### Requirement: Rename counts up from a trailing number
With no interval, a rename whose text ends in a whole number MUST give the selected cues that text, then the same words with the number increased by one for each following cue. The cues MUST be taken in time order.

#### Scenario: Bump 1 through Bump 6
- **WHEN** six cues are selected, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", and "Bump 6"

#### Scenario: Earlier cue gets the first number
- **WHEN** the selected cues are at 10 seconds and at 2 seconds, the interval is empty, and the user renames them to "Bump 1"
- **THEN** the cue at 2 seconds is named "Bump 1" and the cue at 10 seconds is named "Bump 2"

### Requirement: An interval without a number adds nothing
With an interval set, a rename whose text does not end in a whole number MUST give every selected cue that exact cue name.

#### Scenario: Hit with interval 2
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Hit"
- **THEN** every selected cue is named "Hit"

### Requirement: An interval repeats from the typed number
With an interval of N, a rename whose text ends in a whole number MUST start at that number, use the next N numbers, and then start at that number again. The cues MUST be taken in time order.

#### Scenario: One and two
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", and "Bump 2"

#### Scenario: Bump 3 repeats with the next number
- **WHEN** six cues are selected, the interval is 2, and the user renames them to "Bump 3"
- **THEN** the cue names in time order are "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", and "Bump 4"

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
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include the delta column directly after time. The one-table layout MUST keep the columns color, time, delta, Executor, Cue, Name, Command, Fade, and Delay. The time heading MUST read `Time (s)` and the delta heading MUST show Δ with `prev` or `next` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Color, Time (s), the delta symbol, Executor, Cue, Name, Command, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the delta column is immediately after Time (s)

### Requirement: The last played cue is marked
The cue list MUST mark the cue with the latest time at or before the play position. A cue after the play position MUST NOT be marked. When every cue is after the play position, no cue is marked. The mark MUST stay separate from the checkbox selection.

#### Scenario: The play position is between two cues
- **WHEN** one cue is at 2 seconds, another cue is at 10 seconds, and the play position is 5 seconds
- **THEN** the cue at 2 seconds is marked and the cue at 10 seconds is not

#### Scenario: Playback has not reached a cue
- **WHEN** every cue is after the play position
- **THEN** no cue is marked

### Requirement: Live mode shows the countdown
Live mode MUST be a switch. While it is on, every cue after the play position MUST show the remaining time until that cue in Delta, with one decimal place, a leading minus, and a trailing s. Zeit MUST show that cue's time with three decimal places. A cue at or before the play position MUST show its cue time in Zeit and its gap in Delta. While live mode is off, Zeit MUST show the cue time and Delta MUST show the gap. Live mode MUST NOT add a project offset.

#### Scenario: Two seconds remain
- **WHEN** live mode is on, the play position is 8 seconds, and a cue is at 10.2 seconds
- **THEN** that cue's Delta shows -2.2s and its Zeit shows 10.200

#### Scenario: Every later cue counts down
- **WHEN** live mode is on, the play position is 8 seconds, and later cues are at 10.2 seconds and 12 seconds
- **THEN** those Delta cells show -2.2s and -4.0s

#### Scenario: The marked cue keeps its time
- **WHEN** live mode is on, the preceding cue is at 2 seconds, the marked cue is at 5 seconds, and the play position is 8 seconds
- **THEN** the marked cue shows 5.000 in Zeit and 3.000 in Delta

#### Scenario: A passed cue keeps its gap
- **WHEN** live mode is on, cues are at 2 seconds and 5 seconds, and the play position is 8 seconds
- **THEN** the cue at 2 seconds shows an empty Delta and the cue at 5 seconds shows 3.000

#### Scenario: Live mode is off
- **WHEN** live mode is off, the preceding cue is at 5 seconds, and this cue is at 10.2 seconds
- **THEN** Zeit shows 10.200 and Delta shows 5.200

#### Scenario: A tab counts down too
- **WHEN** live mode is on, the tab layout is open, the play position is 8 seconds, and a cue in that tab is at 10.2 seconds
- **THEN** that cue's Delta shows -2.2s and its Zeit shows 10.200

### Requirement: Live mode keeps the marked cue in view
While live mode is on and a cue is marked, the list MUST keep that cue visible.

#### Scenario: The marked cue moves on
- **WHEN** live mode is on and the marked cue changes to a cue that was outside the visible part of the list
- **THEN** that cue is shown

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, or live mode MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. In prev mode, delta MUST be this cue's time minus the preceding cue's time. In next mode, delta MUST be the following cue's time minus this cue's time. The value MUST be seconds with three decimal places and MUST NOT add a project offset. Search and the executor filter MUST NOT change the neighbor. Opening the list MUST start in prev mode. Switching mode MUST NOT move a cue.

#### Scenario: Two seconds later
- **WHEN** the preceding cue is at 5 seconds and this cue is at 7 seconds
- **THEN** this cue's delta is 2.000

#### Scenario: The same time
- **WHEN** two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 0.000

#### Scenario: A hidden cue still counts
- **WHEN** a cue at 5 seconds is hidden by search and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

#### Scenario: Next is the following cue
- **WHEN** next mode is on, this cue is at 7 seconds, and the following cue is at 10 seconds
- **THEN** this cue's delta is 3.000

#### Scenario: Switching mode moves nothing
- **WHEN** the user switches between prev and next
- **THEN** every cue stays at its time

### Requirement: The first cue has an empty delta
In prev mode the earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue. In next mode the latest cue MUST show an empty delta. Editing an empty delta MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** a cue is the earliest cue in the song and the mode is prev
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -3.0s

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
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST be full at the cue time and MUST show the remaining fraction of the fade after that. The bar MUST use the executor's track color when that color is set, and the loaded theme's play-cursor color when the executor has none. The cue time MUST stay readable in that cell.

#### Scenario: The fade has just started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 10 seconds
- **THEN** the Zeit cell of that cue shows a full bar and the cue time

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
- **THEN** the cue at 20 seconds shows -8.0s in Delta and 20.000 in Zeit, and the cue at 10 seconds shows its cue time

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

### Requirement: A settings gear opens Framerate and Syntax
The toolbar MUST show a settings gear and MUST NOT show Framerate or Syntax. The gear MUST show no label. Hovering it MUST show Settings. Opening it MUST show a menu that contains Framerate and Syntax. Choosing either value MUST keep the behavior those controls have today. Closing the menu without a choice MUST NOT change the frame rate or the syntax.

#### Scenario: Settings opens on the gear
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Framerate and Syntax, and the toolbar shows neither

#### Scenario: Syntax stays put until chosen
- **WHEN** the user opens the settings menu and closes it without a choice
- **THEN** the project syntax is unchanged

### Requirement: The delta heading states the direction
The delta heading MUST show `Δ prev` or `Δ next`. Hovering it in prev mode MUST show `Seconds after the previous cue`. Hovering it in next mode MUST show `Seconds before the next cue`. Activating the heading MUST switch the mode.

#### Scenario: Prev is labeled
- **WHEN** the cue list is open
- **THEN** the delta heading shows Δ prev, and hovering it shows Seconds after the previous cue

#### Scenario: Next is labeled
- **WHEN** the user activates the delta heading
- **THEN** the heading shows Δ next, and hovering it shows Seconds before the next cue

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
While live mode shows a countdown, that text MUST use the executor's track color when the color is set.

#### Scenario: The countdown uses the executor color
- **WHEN** live mode shows a countdown and the executor track color is set
- **THEN** the countdown text uses that color

### Requirement: The selected track sets the executor color
An action on the selected track MUST set the executor color. A track inside a folder MUST set that folder's track color. The folder track MUST set its own color. A track outside a folder MUST set its own track color and MUST NOT rewrite a marker name.

#### Scenario: A child track sets the folder
- **WHEN** the selected track is "Drums" under "Main" and the user sets the color to blue
- **THEN** the Main folder track color is blue

#### Scenario: A track outside a folder keeps the markers
- **WHEN** the selected track is not an executor and the user sets its color
- **THEN** that track's color changes and every marker name stays unchanged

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
The toolbar MUST separate three groups with a vertical line: search with the filter, the layout icons, and Live. It MUST NOT show a name field, Interval, or Rename.

#### Scenario: A line follows the filter
- **WHEN** the cue list is open
- **THEN** a vertical line sits between the filter and List

#### Scenario: A line follows the layout
- **WHEN** the cue list is open
- **THEN** a vertical line sits between Tabs and Live

#### Scenario: A line follows Live
- **WHEN** the cue list is open
- **THEN** Live is the last group and no name field follows it

### Requirement: The cue list toolbar stays on one row
From the left, the toolbar MUST show Search, the filter icon, List, Side by side, Tabs, and Live. The toolbar MUST NOT show Select all, Clear selection, a name field, Interval, or Rename. The settings gear MUST be the last control and MUST sit at the right edge of that row.

#### Scenario: The gear sits at the right edge
- **WHEN** the cue list is open
- **THEN** the settings gear is the rightmost control and sits at the right edge of the toolbar

#### Scenario: Rename sits with the name fields
- **WHEN** the cue list is open
- **THEN** the toolbar does not show a name field, Interval, or Rename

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
Shift-click MUST select every visible cue from the last plain click to the clicked cue, in the order shown, and MUST keep that range selected. It MUST NOT start editing a field.

#### Scenario: Shift-click takes the rows between
- **WHEN** the user clicks the cue at 2 seconds and shift-clicks the cue at 8 seconds
- **THEN** every visible cue from 2 seconds through 8 seconds is selected

### Requirement: Command-click toggles one cue
Command-click MUST add the clicked cue when it is not selected and remove it when it is selected. Other selected cues MUST stay selected. It MUST NOT start editing a field.

#### Scenario: Command-click adds one cue
- **WHEN** one cue is selected and the user command-clicks another cue
- **THEN** both cues are selected

#### Scenario: Command-click removes one cue
- **WHEN** two cues are selected and the user command-clicks one of them
- **THEN** only the other cue stays selected

### Requirement: A right-click colors the row
A right-click on a cue MUST open one menu that can set that cue's own color or clear it. The color MUST tint every cell of that row except the Executor column. While the row is selected, the Name cell MUST keep that color visible. Clearing the color MUST remove that tint. Setting or clearing the color MUST NOT rewrite the marker name.

#### Scenario: The row takes the cue color
- **WHEN** the user sets a cue's color to red from its menu
- **THEN** that row is tinted red, the Executor cell is not tinted red, and the marker name is unchanged

#### Scenario: Clearing the color removes the tint
- **WHEN** a cue's row is tinted and the user clears the color from its menu
- **THEN** the row has no cue tint and the marker name is unchanged

### Requirement: A selection shares one color
When the clicked cue is selected and more than one cue is selected, the menu color MUST apply to every selected cue. When the clicked cue is not selected, the menu color MUST apply only to that cue.

#### Scenario: Three selected cues take one color
- **WHEN** three cues are selected and the user sets red from the menu of one of them
- **THEN** all three rows are tinted red and each Name cell shows red while those cues stay selected

#### Scenario: A cue outside the selection is colored alone
- **WHEN** two cues are selected and the user sets blue from the menu of a cue that is not selected
- **THEN** only that cue's row is tinted blue and the two selected cues are unchanged

### Requirement: The menu renames the same cues
When more than one cue is selected and the clicked cue is among them, the menu MUST show Name, Interval, and Rename. Otherwise the menu MUST NOT show those fields. Rename MUST use the existing rename rules and MUST apply to every selected cue.

#### Scenario: One cue has no rename fields
- **WHEN** one cue is selected and the user opens its menu
- **THEN** the menu does not show Name, Interval, or Rename

#### Scenario: Rename from the menu counts up
- **WHEN** six cues are selected, the interval in the menu is empty, and the user renames them to "Bump 1"
- **THEN** the cue names in time order are "Bump 1" through "Bump 6"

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
The menu MUST offer Add above and Add below. Each MUST create one cue on the clicked cue's track with an empty cue number, cue name, command, fade, and delay, and MUST create one marker for it. Add above MUST place it halfway to the previous visible cue, or one second earlier when none is earlier. Add below MUST place it halfway to the next visible cue, or one second later. The new marker id MUST NOT be copied into the cue number. Other marker names MUST stay unchanged.

#### Scenario: Add above sits between two cues
- **WHEN** cues are at 2 seconds and 8 seconds and the user adds above the cue at 8 seconds
- **THEN** a new empty cue is at 5 seconds on that same track

#### Scenario: Add below the last cue
- **WHEN** the last cue is at 8 seconds and the user adds below it
- **THEN** a new empty cue is at 9 seconds

### Requirement: The menu deletes the cue
The menu MUST offer Delete. Delete MUST ask in English whether to delete this cue, or these cues when more than one would be removed, and MUST remove them only after confirmation. When the clicked cue is selected and more than one cue is selected, Delete MUST remove every selected cue. When the clicked cue is not selected, Delete MUST remove only that cue. Delete MUST NOT rewrite the names of the cues that remain.

#### Scenario: Delete asks before it removes a cue
- **WHEN** the user chooses Delete and declines the question
- **THEN** the cue stays

#### Scenario: Delete removes one cue
- **WHEN** the user deletes a cue that is not selected and confirms
- **THEN** that cue's item and marker are gone and the other cues keep their names

#### Scenario: Delete removes the selection
- **WHEN** three cues are selected and the user deletes from the menu of one of them and confirms
- **THEN** all three cues are gone

### Requirement: The menu separates its groups
The menu MUST draw a horizontal separator between adding a cue and Delete, between Delete and the color controls, and between the color controls and the rename fields when those fields are shown.

#### Scenario: A multi-selection shows three separators
- **WHEN** several cues are selected and the user opens the menu of one of them
- **THEN** a separator sits between Add below and Delete, between Delete and the color, and between Clear and Name
