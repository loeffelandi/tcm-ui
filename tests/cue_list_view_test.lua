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
eq(view.row_tint("Executor", 4), false, "a cue color skips the executor cell")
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
if not cues_script:find("Mod_Super() | reaper.ImGui_Key_Backspace()", 1, true) or not cues_script:find("confirm_delete(selected_ids(list_rows))", 1, true) then
	fail("command backspace does not delete the selection")
end
if not cues_script:find("SetNextFrameWantCaptureKeyboard", 1, true) or not cues_script:find("ConfigFlags_NavEnableKeyboard", 1, true) or not cues_script:find("WindowFlags_NoNavInputs", 1, true) or not cues_script:find("CF_SendActionShortcut", 1, true) then
	fail("cue window keeps REAPER shortcuts")
end
if not cues_script:find('icon_button("Live", "live", live, true, false)', 1, true) then
	fail("live has no icon beside its word")
end
if cues_script:find('Name##rename"', 1, true) or cues_script:find('icon_button("Rename"', 1, true) then
	fail("rename still sits on the toolbar")
end
if cues_script:find("BeginPopupContextItem", 1, true) then
	fail("the row menu opens once per cell")
end
if not cues_script:find('show_text(marker_id, value or "", token, key == "cue_name")', 1, true) then
	fail("the name cell hides its color under the selection")
end
if not cues_script:find('host.rename_cues(chosen, name_text, "")', 1, true) then
	fail("the name cell does not count up across the selection")
end
if not cues_script:find("if #ids > 1 then", 1, true) or not cues_script:find('BeginPopup(ctx, "cue-row")', 1, true) or not cues_script:find("view.menu_targets", 1, true) or not cues_script:find("view.row_tint", 1, true) then
	fail("the row menu does not set the color")
end
local menu_at = cues_script:find("function row_menu_body", 1, true)
local loop_at = cues_script:find("local function loop()", 1, true)
local toolbar_end = loop_at and cues_script:find('if layout == "neben"', loop_at, true)
if not menu_at or not loop_at or not toolbar_end or menu_at > loop_at then
	fail("the row menu and the toolbar could not be split")
else
	local menu_body = cues_script:sub(menu_at, loop_at - 1)
	local toolbar = cues_script:sub(loop_at, toolbar_end - 1)
	if menu_body:find('MenuItem(ctx, "Rename"', 1, true) or menu_body:find("Name##", 1, true) or menu_body:find("Interval##", 1, true) then
		fail("rename fields still sit in the row menu")
	end
	if not menu_body:find("##rename-syntax", 1, true) or not menu_body:find('host.rename_cues(chosen, rename_text, "")', 1, true) then
		fail("the row menu has no rename syntax")
	end
	if menu_body:find('MenuItem(ctx, "Renumber"', 1, true) or menu_body:find("Renumber###", 1, true) then
		fail("renumber still sits in the row menu")
	end
	if not menu_body:find('BeginMenu(ctx, "Help")', 1, true) or not menu_body:find("test 1x2 repeats", 1, true) or not menu_body:find("11x2/0.5 repeats two", 1, true) or not menu_body:find("11.2 x4/0.2 repeats four", 1, true) then
		fail("the row menu has no syntax help")
	end
	if toolbar:find("Step", 1, true) or toolbar:find("Number", 1, true) or toolbar:find("Rename", 1, true) then
		fail("rename or numbering sits on the toolbar")
	end
end
if cues_script:find('BeginPopupModal(ctx, "Rename###tcm-rename"', 1, true) or cues_script:find("Name##rename-modal", 1, true) then
	fail("the rename modal is still there")
end
if not cues_script:find('commit("TCM Number"', 1, true) or not cues_script:find("host.number_cues(chosen, cue_text)", 1, true) then
	fail("the cue cell does not number the selection")
end
if not cues_script:find("editor.accept_edit(previous, new_value, kind)", 1, true) or not cues_script:find('field_cell(marker_id, "fade", row.fade or "", nil, "duration")', 1, true) or not cues_script:find('field_cell(marker_id, "delay", row.delay or "", nil, "duration")', 1, true) or not cues_script:find('cue_kind = "syntax"', 1, true) or not cues_script:find('cue_kind = "cue"', 1, true) then
	fail("cue, fade, or delay keeps a character that is not a number")
end
if not cues_script:find("editor.canonical_number(text, places)", 1, true) or not cues_script:find("take_number(cue_token, cue_text, 3, row.cue_number)", 1, true) or not cues_script:find("take_number(fade_token, fade_text, 2, row.fade)", 1, true) or not cues_script:find("take_number(delay_token, delay_text, 2, row.delay)", 1, true) then
	fail("cue, fade, or delay stores the typed text")
end
if not cues_script:find('kind == "warn"', 1, true) or not cues_script:find("view.duplicate_times", 1, true) or not cues_script:find("view.duplicate_tip", 1, true) then
	fail("the cue cell has no duplicate warning")
end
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
eq(view.duplicate_tip(dup), "2.000, 8.000", "duplicate times use three decimals")
eq(#view.duplicate_times(same, 4), 0, "another executor is not a duplicate")
eq(#view.duplicate_times(same, 5), 0, "an empty number is not a duplicate")
local host_file = assert(io.open("src/reaper_host.lua", "r"))
local host_src = host_file:read("*a")
host_file:close()
local number_at = host_src:find("function host.number_cues", 1, true)
local number_next = number_at and host_src:find("\n\tfunction host.", number_at + 1, true)
local number_body = number_at and number_next and host_src:sub(number_at, number_next - 1) or ""
if number_body:find("index > 1", 1, true) or not number_body:find("{ cue_number = row.cue_number }", 1, true) then
	fail("renumber skips the first cue or writes another field")
end
if not cues_script:find('MenuItem(ctx, "Add above"', 1, true) or not cues_script:find('MenuItem(ctx, "Add below"', 1, true) or not cues_script:find('MenuItem(ctx, "Delete"', 1, true) or not cues_script:find("insert_cue_at", 1, true) or not cues_script:find("delete_cue", 1, true) then
	fail("the row menu does not add or delete")
end
if not cues_script:find("Are you sure you want to delete this cue?", 1, true) or not cues_script:find("Are you sure you want to delete these ", 1, true) then
	fail("delete does not ask")
end
local _, menu_rules = cues_script:gsub("ImGui_Separator%(ctx%)", "")
if menu_rules < 3 then
	fail("the row menu has no separators")
end
if cues_script:find('"  " .. label', 1, true) or not cues_script:find("DrawList_AddText", 1, true) then
	fail("an icon is painted over its label")
end
local _, splits = cues_script:gsub("\n\t\ttoolbar_split%(%)", "")
if splits ~= 2 then
	fail("toolbar groups have no separator")
end
if not cues_script:find("view.apply_click", 1, true) or not cues_script:find("SetCursorPosX", 1, true) then
	fail("row selection or right-hand gear is missing")
end
if cues_script:find('##sel', 1, true) or cues_script:find('##head', 1, true) or cues_script:find('TableSetupColumn(ctx, "Color"', 1, true) then
	fail("checkbox or color column remains")
end
if cues_script:find("TableSetColumnWidth", 1, true) then
	fail("a column width is forced every frame")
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
if not cues_script:find("view.gradient_band", 1, true) or not cues_script:find("AddRectFilledMultiColor", 1, true) or not cues_script:find("width / 2", 1, true) then
	fail("the executor split does not blend from the band")
end
if not cues_script:find("row.track_color", 1, true) or not cues_script:find("executor_label", 1, true) or not cues_script:find("executor_fill", 1, true) then
	fail("executor cell does not show the track")
end
if cues_script:find('TableSetupColumn(ctx, "Track"', 1, true) then
	fail("a separate track column was added")
end
local track_script = assert(io.open("scripts/tcm-track-color.lua", "r"))
local track_body = track_script:read("*a")
track_script:close()
if not track_body:find("set_selected_track_color", 1, true) then
	fail("track color action does not set the executor")
end
local host_script = assert(io.open("src/reaper_host.lua", "r"))
local host_body = host_script:read("*a")
host_script:close()
if host_body:lower():find("track_color = track_color", 1, true) == nil then
	fail("the cue row does not keep the item track color")
end
if not cues_script:find("view.color_menu", 1, true) or not cues_script:find("host.set_child_track_color", 1, true) then
	fail("executor menu is not drawn once from color_menu")
end
if not cues_script:find("cell_menu.marker_id == row.marker_id", 1, true) or not cues_script:find('OpenPopup(ctx, "exec-cell")', 1, true) then
	fail("executor menu is not opened on the clicked row")
end
if cues_script:find("executor_cell_menu(rows)", 1, true) then
	fail("executor menu is drawn outside the row")
end
if cues_script:find("executor_popup(folder, executor_color)", 1, true) then
	fail("executor menu is still built inside the row")
end
local child_start = host_body:find("function host.set_child_track_color", 1, true)
local child_next = child_start and host_body:find("\n\tfunction host.", child_start + 1)
if not child_start or not child_next or host_body:sub(child_start, child_next - 1):find("set_marker", 1, true) then
	fail("child track color writes a marker")
end
if not cues_script:find("ImGui_TableSetupScrollFreeze(ctx, 0, 1)", 1, true) then
	fail("cue table headers are not frozen")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
