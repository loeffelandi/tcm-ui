package.path = "src/?.lua;" .. package.path

local view = require("cue_list")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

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

eq(view.last_played(cues, 5), 2, "cue at 2 is marked")
eq(view.last_played(cues, 5) == 8, false, "cue at 10 is not marked")
eq(view.last_played(cues, 1), nil, "before every cue")

eq(view.time_text({ marker_id = 9, time = 10.2 }, 8, true, 2), "10.200", "zeit stays the cue time")
eq(view.time_text({ marker_id = 2, time = 5 }, 8, true, 2), "5.000", "marked cue keeps its time")
eq(view.time_text({ marker_id = 9, time = 10.2 }, 8, false, nil), "10.200", "live off shows the cue time")

local countdown = {
	{ marker_id = 2, time = 2 },
	{ marker_id = 5, time = 5 },
	{ marker_id = 9, time = 10.2 },
	{ marker_id = 4, time = 12 },
}
eq(view.delta_text(countdown, 9, 8, true), "-2.2s", "countdown at 10.2")
eq(view.delta_text(countdown, 4, 8, true), "-4.0s", "countdown at 12")
eq(view.delta_text(countdown, 5, 8, true), "3.000", "reached cue keeps the gap")
eq(view.delta_text(countdown, 2, 8, true), "", "passed earliest cue")
eq(view.delta_text(countdown, 5, 5, true), "3.000", "cue at the play position keeps the gap")
eq(view.delta_text(countdown, 9, 8, false), "5.200", "live off shows the gap")

local earliest = { { marker_id = 1, time = 4 } }
eq(view.delta_text(earliest, 1, 1, true), "-3.0s", "earliest cue counts down")
eq(view.delta_text(earliest, 1, 4, true), "", "earliest cue reached")

local visible_rows = view.visible(cues, "", true, "Main")
local chosen = view.select_all(visible_rows)
eq(chosen[2], true, "select all keeps the first visible cue")
eq(chosen[9], true, "select all keeps the second visible cue")
eq(chosen[8], nil, "select all skips the hidden cue")
local cleared = view.deselect_all()
eq(next(cleared), nil, "deselect all")

local table_rows = { { marker_id = 2 }, { marker_id = 9 } }
eq(view.header_state(table_rows, { [2] = true }), "mixed", "partial header")
local filled = view.header_toggle(table_rows, { [2] = true, [8] = true })
eq(filled[2], true, "header select keeps the first")
eq(filled[9], true, "header select adds the second")
eq(filled[8], true, "header select keeps a cue outside the table")
local emptied = view.header_toggle(table_rows, filled)
eq(emptied[2], nil, "header clear drops the first")
eq(emptied[9], nil, "header clear drops the second")
eq(emptied[8], true, "header clear keeps a cue outside the table")
eq(view.header_state(table_rows, filled), "all", "full header")

local script = assert(io.open("scripts/tcm-cues.lua", "r"))
local cues_script = script:read("*a")
script:close()
for _, needle in ipairs({
	"SetItemTooltip",
	"##Search",
	"Search",
	"List",
	"Side by side",
	"Tabs",
	"Filter",
	"Selected Executor",
	"Selected Track",
	"Live",
	"Rename",
	"Settings",
	"Framerate",
	"Syntax",
}) do
	if not cues_script:find(needle, 1, true) then
		fail("cue list is missing " .. needle)
	end
end
if cues_script:find('icon_button("Select all"', 1, true) or cues_script:find('icon_button("Clear selection"', 1, true) then
	fail("select all still sits on the toolbar")
end
if not cues_script:find('ImGui_Button(ctx, "Live")', 1, true) or not cues_script:find('ImGui_Button(ctx, "Rename")', 1, true) then
	fail("live or rename is not a plain button")
end
if not cues_script:find("header_state", 1, true) or not cues_script:find("SetCursorPosX", 1, true) then
	fail("header checkbox or right-hand gear is missing")
end
if not cues_script:find('icon_button("Settings", "gear", false, false, true)', 1, true) then
	fail("the gear keeps the cue table on the toolbar row")
end
if not cues_script:find("local armed = filter_executor or filter_track", 1, true) or not cues_script:find('icon_button("Filter", "filter", armed, true, true)', 1, true) then
	fail("filter icon is not armed from the menu")
end
if not cues_script:find("filter_track = false", 1, true) or not cues_script:find("filter_executor = false", 1, true) then
	fail("filter is not a single choice")
end
if cues_script:find('Checkbox(ctx, "Selected executor"', 1, true) then
	fail("selected executor is still a toolbar checkbox")
end
if not cues_script:find("Color", 1, true) or not cues_script:find("ImGui_TableFlags_Reorderable", 1, true) or not cues_script:find("set_executor_color", 1, true) then
	fail("color column or reorder is missing")
end
if not cues_script:find("imgui_color(row.executor_color)", 1, true) then
	fail("live color does not follow the executor")
end
local track_script = assert(io.open("scripts/tcm-track-color.lua", "r"))
local track_body = track_script:read("*a")
track_script:close()
if not track_body:find("set_selected_track_color", 1, true) then
	fail("track color action does not set the executor")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
