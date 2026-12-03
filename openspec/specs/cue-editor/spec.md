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
The cue list MUST place each heading in the same column as its field. The columns MUST be Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay. The Zeit heading MUST read `Zeit (s)` and the Delta heading MUST read `Delta (s)`. The unit is seconds. The other headings MUST stay Executor, Cue, Name, Befehl, Fade, and Delay.

#### Scenario: Zeit is above the time
- **WHEN** the cue list is open
- **THEN** the heading Zeit (s) is in the time column, Delta (s) is in the next column, Executor is in the executor column, and Befehl is in the command column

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
The cue list MUST be able to show only the executor of the track selected in REAPER. The executor of a track inside a folder MUST be that folder. While the filter is off, or the selected track is not inside an executor, every executor MUST stay visible.

#### Scenario: Drums selects Main
- **WHEN** the filter is on and the selected track is "Drums" under "Main"
- **THEN** the list shows cues of "Main" and hides cues of other executors

#### Scenario: The filter is off
- **WHEN** the filter is off
- **THEN** cues of every executor stay visible

### Requirement: The user can choose the layout
The user MUST be able to show the visible cues as one table, as one column per executor side by side, or as one tab per executor. A column and an open tab MUST list only that executor's visible cues. Every layout's table MUST include Delta directly after Zeit. The one-table layout MUST keep the columns Zeit, Delta, Executor, Cue, Name, Befehl, Fade, and Delay. The Zeit and Delta headings MUST read `Zeit (s)` and `Delta (s)` in every layout.

#### Scenario: Two executors side by side
- **WHEN** the user chooses the side-by-side layout and the visible executors are "Main" and "Wash"
- **THEN** "Main" and "Wash" are shown next to each other, and each column lists only its own cues

#### Scenario: One executor in a tab
- **WHEN** the user chooses the tab layout and opens the "Wash" tab
- **THEN** the list shows the cues of "Wash" and does not show the cues of "Main"

#### Scenario: The table layout keeps the columns
- **WHEN** the user chooses the one-table layout
- **THEN** the headings Zeit (s), Delta (s), Executor, Cue, Name, Befehl, Fade, and Delay are the columns of those fields

#### Scenario: A tab still has Delta
- **WHEN** the user chooses the tab layout
- **THEN** the heading Delta (s) is the column immediately after Zeit (s)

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

### Requirement: The list can select and clear the visible cues
The cue list MUST offer select all and deselect all. Select all MUST select exactly the cues that are visible. Deselect all MUST clear every checkbox. Select all and deselect all MUST NOT change the last-played mark or a marker.

#### Scenario: Select all takes the visible cues
- **WHEN** the search shows two cues, other cues are hidden, and the user chooses select all
- **THEN** those two cues are selected and the hidden cues are not selected

#### Scenario: Deselect all clears the checkboxes
- **WHEN** three cues are selected and the user chooses deselect all
- **THEN** no cue is selected

#### Scenario: Select all writes nothing
- **WHEN** the user chooses select all
- **THEN** every marker name and every marker id stays unchanged

### Requirement: These views do not rewrite markers
Changing the search, the executor filter, the layout, or live mode MUST NOT rewrite a marker name or a marker id.

#### Scenario: A search writes nothing
- **WHEN** the user searches for "hit"
- **THEN** every marker name and every marker id stays unchanged

### Requirement: Delta is the gap to the previous cue
Cues are ordered by time, and a shared time is ordered by marker id. Delta MUST be this cue's time minus the preceding cue's time in that order. The value MUST be seconds with three decimal places and MUST NOT add a project offset. Search and the executor filter MUST NOT change the preceding cue. That gap is what Delta shows while live mode is off, and while live mode is on for a cue at or before the play position.

#### Scenario: Two seconds later
- **WHEN** live mode is off, the preceding cue is at 5 seconds, and this cue is at 7 seconds
- **THEN** this cue's delta is 2.000

#### Scenario: The same time
- **WHEN** live mode is off and two cues share the time 5 seconds
- **THEN** the cue with the greater marker id has the delta 0.000

#### Scenario: A hidden cue still counts
- **WHEN** live mode is off, a cue at 5 seconds is hidden by search, and the next cue is at 7 seconds
- **THEN** the cue at 7 seconds shows the gap from the cue at 5 seconds

### Requirement: The first cue has an empty delta
The earliest cue MUST show an empty delta while live mode is off, and while live mode is on and that cue is at or before the play position. While live mode is on and the earliest cue is after the play position, Delta MUST show the remaining time until that cue. Editing that cell MUST NOT move the cue.

#### Scenario: The first cue
- **WHEN** live mode is off and a cue is the earliest cue in the song
- **THEN** its delta cell is empty

#### Scenario: The earliest cue counts down
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 1 second
- **THEN** its Delta shows -3.0s

#### Scenario: The earliest cue has been reached
- **WHEN** live mode is on, the earliest cue is at 4 seconds, and the play position is 4 seconds
- **THEN** its delta cell is empty

#### Scenario: Editing the first delta does nothing
- **WHEN** the user types 2 into the earliest cue's delta
- **THEN** that cue stays at its time

### Requirement: Editing a delta moves that cue
Editing a later cue's delta to a number MUST move that cue item and its marker to the preceding cue's time plus that number, and MUST keep the marker id and the marker name. Other cues MUST stay at their times.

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
The cue list MUST show each cue's color. The user MUST be able to set the executor color and a cue's own color from the list. Setting a color MUST NOT rewrite the marker name.

#### Scenario: Set a cue color
- **WHEN** the user sets a cue's own color to red
- **THEN** the list shows red for that cue and the marker name is unchanged

### Requirement: Live mode shows a running fade in Zeit
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST be full at the cue time and MUST show the remaining fraction of the fade after that. The bar MUST use the loaded theme's play-cursor color. The cue time MUST stay readable in that cell.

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
- **WHEN** the loaded theme's play cursor is `#6CBB89` and live mode shows a fade bar
- **THEN** the bar is `#6CBB89`

#### Scenario: Another theme does not force the bar to green
- **WHEN** live mode shows a fade bar and the loaded theme's play cursor is not `#6CBB89`
- **THEN** the bar uses that play-cursor color and is not `#6CBB89`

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

### Requirement: Icon-only cue list controls
Search, List, Side by side, Tabs, Select all, and Clear selection MUST each show a line icon and no label. Hovering a control MUST show that English name. An idle icon MUST use the loaded theme's text color. The icon of an armed control MUST use the loaded theme's selection text on the selected-list fill.

#### Scenario: The layout control is an icon
- **WHEN** the cue list is open
- **THEN** the side-by-side control shows an icon and no label, and hovering it shows Side by side

#### Scenario: Select all is an icon
- **WHEN** the cue list is open
- **THEN** Select all shows an icon and no label, and hovering it shows Select all

#### Scenario: Clear selection is an icon
- **WHEN** the cue list is open
- **THEN** Clear selection shows an icon and no label, and hovering it shows Clear selection

#### Scenario: The armed layout icon is dark
- **WHEN** Side by side is the selected layout
- **THEN** its icon uses the loaded theme's selection text on the selected-list fill

### Requirement: Labeled cue list controls
Selected executor, Live, and Rename MUST each show a line icon and MUST keep that English label. An idle icon MUST use the loaded theme's text color.

#### Scenario: Live keeps its label
- **WHEN** the cue list is open
- **THEN** the live control shows an icon and the label Live

### Requirement: A settings gear opens Framerate and Syntax
The toolbar MUST show a settings gear and MUST NOT show Framerate or Syntax. The gear MUST show no label. Hovering it MUST show Settings. Opening it MUST show a menu that contains Framerate and Syntax. Choosing either value MUST keep the behavior those controls have today. Closing the menu without a choice MUST NOT change the frame rate or the syntax.

#### Scenario: Settings opens on the gear
- **WHEN** the user opens the settings gear
- **THEN** the menu shows Framerate and Syntax, and the toolbar shows neither

#### Scenario: Syntax stays put until chosen
- **WHEN** the user opens the settings menu and closes it without a choice
- **THEN** the project syntax is unchanged
