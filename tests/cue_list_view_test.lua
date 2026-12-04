local view = require("cue_list")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq

eq(view.edit_changed("Go", "Go"), false, "identical text is not a change")
eq(view.edit_changed("", ""), false, "empty text is not a change")
eq(view.edit_changed("1", "1 "), true, "whitespace is a change")
eq(view.edit_changed("", " "), true, "a space is not the empty text")
eq(view.edit_changed("Hero", "Villain"), true, "a different text is a change")
eq(view.nudge_delta(1, 0, 25), 0.04, "one frame at 25")
eq(view.nudge_delta(-10, 0, 25), -0.4, "ten frames back at 25")
eq(view.nudge_delta(0, 1, 25), 1, "one second forward")
eq(view.nudge_delta(0, -1, 25), -1, "one second back")
eq(view.nudge_delta(1, 0, 0), 1 / 30, "an unset rate uses 30")


local source = assert(io.open("src/cue_list.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local cues = {
	{ marker_id = 2, time = 2, folder = "Main", cue_number = "", cue_name = "hit", command = "" },
	{ marker_id = 8, time = 10, folder = "Wash", cue_number = "4", cue_name = "lamp", command = "Go" },
	{ marker_id = 9, time = 10.2, folder = "Main", cue_number = "", cue_name = "later", command = "" },
}

local found = view.visible(cues, "hi", false, nil)
eq(#found, 1, "search keeps hit")
eq(found[1].marker_id, 2, "search cue")
eq(found[1].hit and found[1].hit.field, "cue_name", "highlight field")
eq(found[1].hit and found[1].hit.start, 1, "highlight start")
eq(found[1].hit and found[1].hit.length, 2, "highlight length")

eq(#view.visible(cues, "", false, nil), 3, "empty search hides nothing")

local wash = view.visible(cues, "wa", false, nil)
eq(#wash, 1, "executor search count")
eq(wash[1].marker_id, 8, "executor search cue")
eq(wash[1].hit and wash[1].hit.field, "folder", "executor highlight field")
eq(wash[1].hit and wash[1].hit.start, 1, "executor highlight start")
eq(wash[1].hit and wash[1].hit.length, 2, "executor highlight length")

local wash_only = view.visible(cues, "wash", false, nil)
eq(#wash_only, 1, "wash hides Main")
eq(wash_only[1].folder, "Wash", "wash cue stays")

local both = {
	{ marker_id = 3, time = 1, folder = "Main", cue_number = "", cue_name = "Main lamp", command = "" },
}
local both_hit = view.visible(both, "main", false, nil)
eq(#both_hit, 1, "shared text stays")
eq(both_hit[1].hit and both_hit[1].hit.field, "folder", "leftmost highlight")
eq(both_hit[1].hit and both_hit[1].hit.start, 1, "executor match start")
eq(both_hit[1].hit and both_hit[1].hit.length, 4, "executor match length")

local main_only = view.visible(cues, "", true, "Main")
eq(#main_only, 2, "Main filter count")
eq(main_only[1].folder, "Main", "Main filter first")
eq(main_only[2].folder, "Main", "Main filter second")
eq(#view.visible(cues, "", false, "Main"), 3, "filter off shows Wash")

local placed = {
	{ marker_id = 1, folder = "Main", subtrack = "Drums" },
	{ marker_id = 2, folder = "Main", subtrack = "" },
	{ marker_id = 3, folder = "Wash", subtrack = "" },
}
local drums = view.visible(placed, "", false, "Main", true, "Drums")
eq(#drums, 1, "selected track keeps Drums")
eq(drums[1].marker_id, 1, "Drums cue")
local on_main = view.visible(placed, "", false, nil, true, "Main")
eq(#on_main, 1, "selected track keeps the folder track")
eq(on_main[1].marker_id, 2, "cue on Main")
local both = view.visible(placed, "", true, "Main", true, "Drums")
eq(#both, 1, "both filters meet on Drums")
eq(#view.visible(placed, "", true, "", true, ""), 3, "no selection hides nothing")

local function same_names(actual, expected, message)
	eq(#actual, #expected, message .. " count")
	for index, name in ipairs(expected) do
		eq(actual[index], name, message .. " " .. index)
	end
end

same_names(view.color_menu("", ""), {}, "empty folder")
same_names(view.color_menu("Main", ""), { "Main" }, "cue on Main")
same_names(view.color_menu("Main", "Drums"), { "Main", "Drums" }, "Drums under Main")

eq(view.executor_label("Main", "Drums"), "Main/Drums", "child track is named beside the executor")
eq(view.executor_label("Main", ""), "Main", "executor track has no slash")
eq(view.track_label("Drums", ""), "Drums", "the executor track names the executor")
eq(view.track_label("Drums", "Hats"), "Hats", "a child track names only the child")
eq(view.track_label("", ""), "", "an empty executor stays blank")

local function shares(names, weights, total)
	return view.column_shares(names, weights, total, 96, 6)
end
local even = shares({ "Main", "Wash" }, nil, 406)
eq(even[1], 200, "equal columns split the usable width")
eq(even[2], 200, "the last equal column takes the remainder")
eq(even[1] + even[2] + 6, 406, "two columns and the gap fill the row")
local moved = view.drag_shares({ "Main", "Wash" }, nil, "Main", 40, 406, 96, 6)
local wider = shares({ "Main", "Wash" }, moved, 406)
eq(wider[1], 240, "a 40 pixel drag widens the left column")
eq(wider[2], 160, "a 40 pixel drag narrows the right column")
local held = { Main = 1, Wash = 1, Spot = 1, Hidden = 4 }
local dragged = view.drag_shares({ "Main", "Wash", "Spot" }, held, "Main", 40, 600, 96, 6)
eq(dragged.Spot, 1, "a drag leaves the other column weight")
eq(dragged.Hidden, 4, "a drag leaves a hidden executor weight")
local three = shares({ "Main", "Wash", "Spot" }, dragged, 600)
eq(three[1], 236, "the dragged column grows")
eq(three[2], 156, "the neighbor shrinks")
eq(three[3], 196, "the third column keeps its width")
local clamped = view.drag_shares({ "Main", "Wash" }, nil, "Main", 200, 406, 96, 6)
local wide = shares({ "Main", "Wash" }, clamped, 406)
eq(wide[2], 96, "a drag stops at 96 pixels")
eq(wide[1], 304, "the other column keeps the rest")
local narrow = shares({ "Main", "Wash" }, nil, 100)
eq(narrow[1], 47, "a narrow row shares the usable width")
eq(narrow[2], 47, "a narrow row keeps the other column")
local one = shares({ "Main" }, nil, 500)
eq(#one, 1, "one column is one width")
eq(one[1], 500, "one column fills the row")
local none = shares({}, nil, 500)
eq(#none, 0, "no columns have no widths")
eq(view.executor_fill(1, 2, "Drums"), "split", "both colors split the cell")
eq(view.executor_fill(1, 0, "Drums"), "executor", "only the executor color fills the cell")
eq(view.executor_fill(0, 2, "Drums"), "track", "only the track color fills the cell")
eq(view.executor_fill(1, 1, ""), "executor", "the executor track uses one color")
eq(view.executor_fill(0, 0, "Drums"), "none", "neither color leaves the cell empty")
local band_left, band_right = view.gradient_band(100)
eq(band_left, 37.5, "the left solid ends at 37.5")
eq(band_right, 62.5, "the right solid starts at 62.5")
eq(band_right - band_left, 25, "the blend is a quarter of the width")
eq(band_left, 100 - band_right, "the blend is centered")
eq(band_left > 0 and 100 - band_right > 0, true, "each side keeps a solid run")

eq(view.last_played(cues, 5), 2, "cue at 2 is marked")
eq(view.last_played(cues, 5) == 8, false, "cue at 10 is not marked")
eq(view.last_played(cues, 1), nil, "before every cue")

eq(view.time_text({ marker_id = 9, time = 10.2 }), "00:00:10:06", "zeit stays the cue time")
eq(view.time_text({ marker_id = 2, time = 5 }), "00:00:05:00", "marked cue keeps its time")
eq(view.time_text({ marker_id = 9, time = 10.2 }), "00:00:10:06", "live off shows the cue time")

local countdown = {
	{ marker_id = 2, time = 2 },
	{ marker_id = 5, time = 5 },
	{ marker_id = 9, time = 10.2 },
	{ marker_id = 4, time = 12 },
}
eq(view.delta_text(countdown, 9, 8, true), "-02:06", "countdown at 10.2")
eq(view.delta_text(countdown, 4, 8, true), "-04:00", "countdown at 12")
eq(view.delta_text(countdown, 5, 8, true), "03:00", "reached cue keeps the gap")
eq(view.delta_text(countdown, 2, 8, true), "", "passed earliest cue")
eq(view.delta_text(countdown, 5, 5, true), "03:00", "cue at the play position keeps the gap")
eq(view.delta_text(countdown, 9, 8, false), "05:06", "live off shows the gap")

local earliest = { { marker_id = 1, time = 4 } }
eq(view.delta_text(earliest, 1, 1, true), "-03:00", "earliest cue counts down")
eq(view.delta_text(earliest, 1, 4, true), "", "earliest cue reached")

local visible_rows = view.visible(cues, "", true, "Main")
local chosen = view.select_all(visible_rows)
eq(chosen[2], true, "select all keeps the first visible cue")
eq(chosen[9], true, "select all keeps the second visible cue")
eq(chosen[8], nil, "select all skips the hidden cue")
eq(view.first_shown({}), nil, "an empty list has no first cue")
eq(view.first_shown({ { cue_name = "open" }, { marker_id = 4 } }), 4, "the first marker id skips a row without one")
eq(view.first_shown({ { marker_id = -3 } }), -3, "a negative marker id is the first cue")

eq(view.follow_marker(1, { 7 }), 7, "one selected cue item is followed")
eq(view.follow_marker(1, {}), nil, "one selected non-cue item does not move the list")
eq(view.follow_marker(2, { 7 }), nil, "a cue with another selected item is not followed")
eq(view.follow_marker(1, { 7, 8 }), nil, "two cue items do not move the list")

local click_rows = {
	{ marker_id = 1, time = 2 },
	{ marker_id = 2, time = 5 },
	{ marker_id = 3, time = 8 },
}
local clicked, click_anchor = view.apply_click(click_rows, { [2] = true, [3] = true }, nil, 1, "click")
eq(clicked[1], true, "a click selects that cue")
eq(clicked[2], nil, "a click clears the previous cue")
eq(click_anchor, 1, "a click sets the anchor")
local ranged, range_anchor = view.apply_click(click_rows, clicked, click_anchor, 3, "shift")
eq(ranged[1], true, "shift-click keeps the anchor cue")
eq(ranged[2], true, "shift-click takes the cue between")
eq(ranged[3], true, "shift-click keeps the clicked cue")
eq(range_anchor, 1, "shift-click keeps the anchor")
local added, added_anchor = view.apply_click(click_rows, { [1] = true }, 1, 3, "command")
eq(added[1], true, "command-click keeps the other cue")
eq(added[3], true, "command-click adds the cue")
eq(added_anchor, 1, "command-click keeps the anchor")
local removed = view.apply_click(click_rows, added, added_anchor, 1, "command")
eq(removed[1], nil, "command-click removes the cue")
eq(removed[3], true, "command-click leaves the other cue")
eq(view.row_tint("Name", 4), true, "a cue color tints the name cell")
eq(view.row_tint("Cue", 4), true, "a cue color starts at the cue cell")
eq(view.row_tint("Executor", 4), false, "a cue color skips the executor cell")
eq(view.row_tint("Time", 4), false, "a cue color skips the time cell")
eq(view.row_tint("Delta", 4), false, "a cue color skips the delta cell")
eq(view.row_tint("Name", 0), false, "no cue color leaves the row untinted")
local lone = view.menu_targets(click_rows, { [2] = true, [3] = true }, 1)
eq(lone[1], 1, "a cue outside the selection is alone")
eq(lone[2], nil, "a lone cue does not take the selection")
local shared = view.menu_targets(click_rows, { [1] = true, [2] = true, [3] = true }, 2)
eq(shared[1], 1, "a shared menu starts at the first selected cue")
eq(shared[3], 3, "a shared menu includes every selected cue")
local pair = { { marker_id = 1, time = 2 }, { marker_id = 2, time = 8 } }
eq(view.insert_time(pair, 2, "above"), 5, "add above sits halfway to the previous cue")
eq(view.insert_time(click_rows, 3, "below"), 9, "add below the last cue is one second later")
eq(view.insert_time(click_rows, 1, "above"), 1, "add above the first cue is one second earlier")
local same_time = {
	{ marker_id = 1, time = 2 },
	{ marker_id = 2, time = 2 },
	{ marker_id = 3, time = 8 },
}
eq(view.insert_time(same_time, 2, "above"), 2, "add above a shared time stays at that time")
eq(view.insert_time({ { marker_id = 1, time = 0 } }, 1, "above"), -1, "add above zero may pass zero")
eq(view.parse_clock("1::30", 25), nil, "an empty clock field is rejected")
eq(view.parse_clock(":30", 25), nil, "a leading empty clock field is rejected")
eq(view.parse_clock("1:30:", 25), nil, "a trailing empty clock field is rejected")

local same = {
	{ marker_id = 1, time = 2, folder = "Main", cue_number = "1" },
	{ marker_id = 2, time = 5, folder = "Main", cue_number = "1" },
	{ marker_id = 3, time = 8, folder = "Main", cue_number = "1" },
	{ marker_id = 4, time = 3, folder = "Wash", cue_number = "1" },
	{ marker_id = 5, time = 4, folder = "Main", cue_number = "" },
	{ marker_id = 6, time = 6, folder = "Main", cue_number = "" },
}
local dup = view.duplicate_times(same, 2)
eq(#dup, 2, "same executor shares two other times")
eq(dup[1], 2, "earlier duplicate time")
eq(dup[2], 8, "later duplicate time")
eq(view.duplicate_tip("1", dup), "Cue number 1 also appears on this executor at 00:00:02:00 and 00:00:08:00", "duplicate tip names the other times")
eq(#view.duplicate_times(same, 4), 0, "another executor is not a duplicate")
eq(#view.duplicate_times(same, 5), 0, "an empty number is not a duplicate")
eq(view.missing_number({ cue_number = "", command = "" }), true, "one empty number warns")
eq(view.missing_tip(), "Cue number is missing", "missing tooltip")
local empty_pair = {
	{ marker_id = 1, time = 2, folder = "Main", cue_number = "", command = "" },
	{ marker_id = 2, time = 5, folder = "Main", cue_number = "", command = "" },
}
eq(#view.duplicate_times(empty_pair, 1), 0, "two empty numbers are not duplicates")
eq(#view.duplicate_times(empty_pair, 2), 0, "the other empty number is not a duplicate")
eq(view.missing_number(empty_pair[1]) and view.missing_number(empty_pair[2]), true, "both empty numbers warn")
eq(view.missing_number({ cue_number = "", command = "Off" }), false, "off stays quiet")
eq(view.missing_number({ cue_number = "", command = "Kill" }), false, "kill stays quiet")
eq(view.missing_number({ cue_number = "1", command = "" }), false, "a repeated number is not a missing number")
local shared = view.time_clashes({
	{ time = 1.020, folder = "Main", track = "B" },
	{ time = 1.000, folder = "Main", track = "A" },
}, 25)
eq(#shared, 1, "same frame is one time error")
eq(shared[1].executor, "Main", "shared frame executor")
eq(shared[1].clock, "00:00:01:00", "shared frame clock")
eq(shared[1].time, 1, "shared frame uses the earliest time")
eq(#view.time_clashes({
	{ time = 1.000, folder = "Main" },
	{ time = 1.040, folder = "Main" },
}, 25), 0, "the next frame is separate")
eq(#view.time_clashes({
	{ time = 1, folder = "Main" },
	{ time = 1, folder = "Wash" },
}, 25), 0, "another executor is not a time error")
eq(#view.time_clashes({
	{ time = 1, folder = "" },
	{ time = 1, folder = "" },
	{ time = 1 },
}, 25), 0, "an empty executor is not a time error")
local three = view.time_clashes({
	{ time = 1.020, folder = "Main" },
	{ time = 1.010, folder = "Main" },
	{ time = 1.000, folder = "Main" },
}, 25)
eq(#three, 1, "three cues are one entry")
eq(three[1].clock, "00:00:01:00", "three cues keep the clock")
eq(three[1].time, 1, "three cues jump to the earliest")
local ordered = view.time_clashes({
	{ time = 2, folder = "Wash" },
	{ time = 2, folder = "Main" },
	{ time = 2, folder = "Wash" },
	{ time = 2, folder = "Main" },
}, 25)
eq(#ordered, 2, "two executors at one clock")
eq(ordered[1].executor .. " " .. ordered[1].clock, "Main 00:00:02:00", "Main comes first")
eq(ordered[2].executor .. " " .. ordered[2].clock, "Wash 00:00:02:00", "Wash follows Main")
eq(#view.time_clashes({
	{ time = 0, folder = "Main" },
	{ time = 0.035, folder = "Main" },
}, nil), 0, "an unset frame rate uses 30")
local function calls(body, needle, message)
	if not body:find(needle, 1, true) then
		fail(message)
	end
end

local function slice(body, start_text, stop_text)
	local start_at = body:find(start_text, 1, true)
	if not start_at then
		return nil
	end
	local stop_at = body:find(stop_text, start_at + #start_text, true)
	if not stop_at then
		return body:sub(start_at)
	end
	return body:sub(start_at, stop_at - 1)
end

local cues_script = ""
for _, path in ipairs({
	"scripts/tcm-cues.lua",
	"src/cue_window/editing.lua",
	"src/cue_window/toolbar.lua",
	"src/cue_window/table.lua",
	"src/cue_window/row.lua",
	"src/cue_window/executor.lua",
	"src/cue_window/menus.lua",
}) do
	local script = assert(io.open(path, "r"))
	cues_script = cues_script .. script:read("*a")
	script:close()
end
for _, needle in ipairs({ "Search", "Filter", "Live", "Settings", "Help", "Jump" }) do
	calls(cues_script, needle, "cue list is missing " .. needle)
end
local settings_menu = slice(cues_script, "local function settings_menu", "local function right_tools")
calls(settings_menu, "Land markers", "settings is missing Land markers")
calls(settings_menu, "place_unlinked_markers", "Land markers does not place markers")
calls(settings_menu, "frame_control(ui)", "settings dropped Framerate")
local frame_at = settings_menu:find("frame_control(ui)", 1, true)
local separator_at = settings_menu:find("ImGui_Separator", 1, true)
local land_at = settings_menu:find("Land markers", 1, true)
local place_at = settings_menu:find("place_unlinked_markers", 1, true)
if not (frame_at and separator_at and land_at and place_at and frame_at < separator_at and separator_at < land_at and land_at < place_at) then
	fail("settings does not separate Framerate from Land markers")
end
if settings_menu:find("syntax_control", 1, true) or settings_menu:find("set_syntax", 1, true) then
	fail("settings still switches syntax")
end
local right_tools = slice(cues_script, "local function right_tools", "local function draw")
calls(right_tools, "export_button(ui)\n\tsettings_menu(ui)", "Export markers is not immediately before the settings gear")
calls(right_tools, "local width = 22 + spacing + 12 + spacing + 22 + spacing + 22", "the export icon is missing from the right cluster width")
if right_tools:find("local width = 22 + spacing + 12 + spacing + 22\n", 1, true) then
	fail("the right cluster width ignores the export icon")
end
local gear_at = right_tools:find("settings_menu(ui)", 1, true)
local after_gear = gear_at and right_tools:sub(gear_at + #"settings_menu(ui)") or ""
if after_gear:find("icon_button", 1, true) or after_gear:find("help_button", 1, true) or after_gear:find("export_button", 1, true) then
	fail("the settings gear is not the last control")
end
local export_button = slice(cues_script, "local function export_button", "local function settings_menu")
calls(export_button, 'icon_button(ui, "Export markers", "export", false, true, true)', "Export markers is not an idle icon")
local theme = assert(io.open("src/cue_window/theme.lua", "r"))
local theme_body = theme:read("*a")
theme:close()
calls(theme_body, 'kind == "export"', "the export icon is not drawn")
calls(cues_script, "view.select_all(displayed)", "command a does not select the drawn rows")
calls(cues_script, "state.active_rows = active", "side by side does not gather every column")
calls(cues_script, "state.active_rows = shown.filtered", "the list layout does not set its rows")
if cues_script:find("ui.state.active_rows = drawn", 1, true) then
	fail("a column overwrites the active rows")
end
calls(cues_script, "menu_targets(ui.list_rows or all_rows", "the delete and color menu does not use the full selection")
local exec_modal = slice(cues_script, "local function exec_config_modal", "local function settings_menu")
calls(exec_modal, "menus.end_color_undo(ui)", "closing ExecConfig leaves the color undo open")
if exec_modal:find('ImGui_RadioButton(ui.ctx, "status##" .. name, mode == "status") then', 1, true) then
	fail("an unchanged status radio opens an undo step")
end
if exec_modal:find('ImGui_RadioButton(ui.ctx, "bump##" .. name, mode == "bump") then', 1, true) then
	fail("an unchanged bump radio opens an undo step")
end
if not cues_script:find("elseif focused and not hold_keys and not was_holding then", 1, true) then
	fail("a focused idle window does not forward REAPER shortcuts")
end
if cues_script:find("elseif state.edits_allowed and focused and not hold_keys", 1, true) then
	fail("the shortcut passthrough is gated on edits")
end
if not cues_script:find("host.close_fade_undo", 1, true) or not cues_script:find("reaper.atexit", 1, true) then
	fail("a fade drag undo block is not closed on exit")
end
local dock = slice(cues_script, "if not dock_latched then", "if not focus_requested then")
calls(dock, "ImGui_Cond_Always", "open does not force the bottom docker")
calls(dock, "bottom_dock_id(reaper.DockGetPosition)", "placement does not ask for the bottom docker")
calls(dock, "dock_latched = true", "the dock is forced on later frames")
if dock:find("Cond_FirstUseEver", 1, true) or dock:find("Cond_Once", 1, true) or dock:find("SetNextWindowPos", 1, true) then
	fail("position fights the docker")
end
local place = slice(cues_script, "if not focus_requested then", "ImGui_Begin")
calls(place, "SetNextWindowFocus", "focus is not requested before begin")
calls(place, "focus_requested = true", "the focus flag is not set on the open path")
local after_begin = slice(cues_script, "ImGui_Begin", "reaper.defer(guarded)")
if after_begin:find("SetNextWindowFocus", 1, true) then
	fail("focus is requested again after begin")
end
if after_begin:find("SetNextWindowDockID", 1, true) then
	fail("the docker is forced after begin")
end
local field_cell = slice(cues_script, "local function field_cell", "function take_number")
if not field_cell or field_cell:find('key == "cue_name"', 1, true) then
	fail("the name cell opts out of the selection highlight")
end
calls(cues_script, "editing.show_text(ui, marker_id, time_label, time_token, played)", "time does not pass the current cue")
calls(cues_script, 'editing.show_text(ui, marker_id, delta_value or "", delta_token, played)', "delta does not pass the current cue")
local escape_branch = slice(cues_script, "menus.escape_chord(ui)", "input.forward(ui)")
if not escape_branch or not escape_branch:find("window_state.clear(state)", 1, true) then
	fail("escape does not clear the selection before forwarding")
end
local escape_chord = slice(cues_script, "local function escape_chord", "local function row_menu_body")
if not escape_chord or not escape_chord:find("not chord_ready(ui) or not ui.reaper.ImGui_Key_Escape", 1, true) then
	fail("escape runs when the key query is missing")
end
if not escape_chord:find("window_state.selection_count(ui.state) < 1", 1, true) then
	fail("escape clears an empty selection")
end
local held = slice(cues_script, "ui.popup_held = menu_keys", "grid.layout")
if not held or not held:find("toolbar.draw(ui)", 1, true) then
	fail("the menu flag is not set before the toolbar")
end
local gap = slice(cues_script, "local function place_at_right", "local function help_button")
calls(gap, "window_state.clear(ui.state)", "the toolbar gap does not clear the selection")
calls(gap, "ui.input.plain(ui)", "the toolbar gap accepts a modified click")
calls(gap, "not ui.popup_held", "the toolbar gap ignores an open menu")
calls(gap, "not ui.block_shortcuts", "the toolbar gap ignores a shortcut block")
local live = slice(cues_script, "local function live_button", "local function jump_button")
if not live or live:find("clear", 1, true) then
	fail("a click on live clears the selection")
end
calls(cues_script, "menus.confirm_delete(ui, menus.selected_ids(ui, ui.list_rows))", "command backspace does not delete the selection")
calls(cues_script, "IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Backspace(), false)", "command backspace does not read the backspace key")
calls(cues_script, 'ui.host.rename_cues(chosen, name_text, "")', "the name cell does not rename the selection")
calls(cues_script, "ui.host.number_cues(chosen, cue_text)", "the cue cell does not number the selection")
calls(cues_script, "insert_cue_at", "the row menu does not add a cue")
calls(cues_script, "delete_cue", "the row menu does not delete a cue")
calls(cues_script, "ui.editor.accept_edit(previous, new_value, kind)", "cue fields do not use accept_edit")
calls(cues_script, "ui.editor.canonical_number(text, places)", "cue fields do not store the canonical number")
calls(cues_script, "ui.view.duplicate_times", "the cue cell does not warn on a duplicate number")
calls(cues_script, "ui.clashes", "the toolbar does not read the clash cache")
calls(cues_script, "view.time_clashes(rows, rate, state_count, state.live)", "the loop does not cache time clashes")
calls(cues_script, "ui.host.jump_to", "jump mode does not move the edit cursor")
local transport = slice(cues_script, "jump_button(ui)\n\ttoolbar_split(ui)", "right_tools(ui)")
local at = 1
for _, label in ipairs({ "-1s", "-10f", "-1f", "+1f", "+10f", "+1s" }) do
	local found = transport and transport:find(label, at, true)
	if not found then
		fail("transport buttons are not in order after Jump")
		break
	end
	at = found + #label
end
local nudge = slice(cues_script, "local function transport_nudge", "local function place_at_right")
calls(nudge, 'commit("TCM Time"', "transport does not commit TCM Time")
calls(nudge, "ui.host.apply_cue_time", "transport does not move the cue time")
calls(nudge, "ui.view.nudge_delta", "transport does not use the frame delta")
calls(nudge, "menus.selected_ids(ui, ui.list_rows)", "transport does not use the list selection")
if not nudge or nudge:find("jump_to", 1, true) or nudge:find("state.selected", 1, true) then
	fail("transport moves the playhead or the selection")
end
local draw_body = slice(cues_script, "local function draw(ui)", "local function status")
local splits = 0
local from = 1
while draw_body do
	local found = draw_body:find("\n\ttoolbar_split(ui)", from, true)
	if not found then
		break
	end
	splits = splits + 1
	from = found + 1
end
if splits ~= 4 then
	fail("the toolbar draw does not split four times")
end
calls(cues_script, "ui.view.apply_click", "row selection is not wired")
calls(cues_script, "host.selected_cue_markers()", "the window does not read the arrange selection")
calls(cues_script, "view.follow_marker(selected_count, follow_ids)", "the window does not follow one cue item")
calls(cues_script, "grid.rows_have(ui, filtered, follow_id)", "a hidden cue still moves the list")
calls(cues_script, "state.selected = { [follow_id] = true }", "the followed cue is not selected alone")
calls(cues_script, "state.yielded_mark = marked", "live mode does not yield after a followed cue")
calls(cues_script, "window_state.forced_tab", "the tabs layout does not choose the forced executor")
calls(cues_script, "state.tab_name = forced", "the tabs layout does not open the forced executor")
if cues_script:find("state.live and name == shown.marked_folder", 1, true) then
	fail("live mode selects the firing tab on its own")
end
calls(cues_script, "name == shown.forced_tab", "the tab bar does not select the forced tab")
calls(cues_script, "scroll_target = follow_scroll", "the followed cue is not scrolled into view")
local follow_body = slice(cues_script, "local follow_id = nil", "\n\t\tif state.live and marked ~= nil then")
if not follow_body then
	fail("the window does not read the arrange selection")
end
for _, forbidden in ipairs({ "host.jump_to", "host.apply_cue", "host.set_marker", "SetEditCurPos" }) do
	if follow_body:find(forbidden, 1, true) then
		fail("the arrange follow changes playback or a marker")
	end
end
calls(cues_script, "ui.view.gradient_band", "the executor split does not use the band")
local row_menu = slice(cues_script, "local function row_menu_body", "local function color_swatch")
if not row_menu or row_menu:find("ColorPicker3", 1, true) or row_menu:find('ImGui_Button(ui.ctx, "Clear")', 1, true) then
	fail("the row menu draws a color wheel or a clear button")
end
calls(row_menu, 'ImGui_MenuItem(ui.ctx, "Color"', "the row menu has no color item")
calls(row_menu, 'ImGui_MenuItem(ui.ctx, "Move exec"', "the row menu has no Move exec item")
calls(row_menu, 'ImGui_MenuItem(ui.ctx, "Move track"', "the row menu has no Move track item")
calls(row_menu, '(menu_row.folder or "") ~= ""', "Move track opens a list for a cue with no executor")
if row_menu:find("move_cues", 1, true) or row_menu:find("OpenPopup", 1, true) or row_menu:find("Undo_BeginBlock", 1, true) then
	fail("the row menu moves a cue while it is drawn")
end
local move_exec = slice(cues_script, "local function move_exec_column", "local function move_track_column")
if not move_exec or move_exec:find("New track", 1, true) or move_exec:find("move_cues", 1, true) then
	fail("Move exec offers a new executor or moves while listing")
end
local move_track = slice(cues_script, "local function move_track_column", "local function scroll_column")
calls(move_track, '"New track##move-track"', "the track list has no New track entry")
local move_modal = slice(cues_script, "local function move_modal", "local function move_frame")
calls(move_modal, "ImGui_BeginPopupModal", "Move exec does not open a modal")
local move_frame = slice(cues_script, "local function move_frame", "\nreturn {")
calls(move_frame, "move.queued == move.pending", "the move popup does not wait for the following frame")
calls(cues_script, "menus.move_frame(ui)", "the window does not draw the move popup")
local color_modal = slice(cues_script, "local function color_modal", "\nreturn {")
calls(color_modal, "ColorPicker3", "the color modal has no wheel")
calls(color_modal, "Old", "the color modal has no old swatch")
calls(color_modal, "New", "the color modal has no new swatch")
calls(color_modal, "Clear", "the color modal has no clear")
calls(color_modal, 'begin_color_undo(ui, "cue-color")', "the color modal does not own its undo")
if not color_modal:find('not ui.color_modal_open and ui.color_undo == "cue-color"', 1, true) or not color_modal:find("end_color_undo(ui)", 1, true) then
	fail("closing the color modal does not end its undo")
end
local drawn = slice(cues_script, "local function draw_rows", "local function layout")
if not drawn or drawn:find("ColorPicker3", 1, true) then
	fail("the cue table draws a color wheel")
end
local executor_menu = slice(cues_script, "local function executor_cell_menu", "local function executor_cell(")
if not executor_menu or executor_menu:find("ColorPicker3", 1, true) then
	fail("the executor cell menu draws a color wheel")
end
if executor_menu:find("Move exec", 1, true) or executor_menu:find("Move track", 1, true) then
	fail("the executor cell menu offers a move")
end
calls(cues_script, "ui.host.set_child_track_color", "the executor menu does not color a child track")
calls(cues_script, "set_executor_color", "the executor menu does not color the folder")
local track_script = assert(io.open("scripts/tcm-track-color.lua", "r"))
local track_body = track_script:read("*a")
track_script:close()
calls(track_body, "set_selected_track_color", "the track color action does not set the selected track")
local executor_cell = slice(cues_script, "local function executor_cell(ui, row, track_only)", "local function executor_color_of")
calls(executor_cell, "track_only and ui.view.track_label(folder, subtrack)", "the track column does not name the child or the executor")
calls(executor_cell, "ui.view.executor_label(folder, subtrack)", "the list column does not name the executor")
if executor_cell and executor_cell:find("track_only and subtrack", 1, true) then
	fail("the track column uses the child name alone")
end
local neben = slice(cues_script, 'if state.layout == "neben" then', 'elseif state.layout == "tabs" then')
calls(neben, "column_shares", "side by side does not size columns from their shares")
calls(neben, "drag_shares", "side by side does not drag a boundary")
local splitter = slice(cues_script, "local function column_splitter", "local function layout")
calls(splitter, "ImGui_MouseCursor_ResizeEW", "the boundary does not show the resize cursor")
if not neben or neben:find("width / count", 1, true) then
	fail("side by side divides the row by the executor count")
end
local tabs = slice(cues_script, 'elseif state.layout == "tabs" then', "else")
if tabs and tabs:find("drag_shares", 1, true) then
	fail("tabs draw a side-by-side boundary")
end
local chase = slice(cues_script, "local function chase_button", "local function jump_button")
calls(chase, '"Chase"', "the chase button has no label")
if not chase or chase:find("ui.host", 1, true) or chase:find("undo", 1, true) then
	fail("the chase button calls the host or adds an undo step")
end
local live_to_jump = slice(cues_script, "\tlive_button(ui)\n", "\tjump_button(ui)")
calls(live_to_jump, 'layout == "tabs"', "chase is not limited to the tab layout")
calls(live_to_jump, "chase_button(ui)", "chase is not drawn with the tab layout")

harness.ok()
