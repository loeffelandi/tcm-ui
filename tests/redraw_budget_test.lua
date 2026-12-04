local harness = require("harness")
local eq = harness.eq
local view = require("cue_list")
local window_state = require("cue_window.state")
local editing = require("cue_window.editing")
local grid = require("cue_window.table")
local profile = require("cue_window.profile")

local function rows_of(count, folders)
	local rows = {}
	local folder_count = folders or 2
	for index = 1, count do
		rows[index] = {
			marker_id = index,
			time = index,
			folder = "Exec " .. ((index - 1) % folder_count + 1),
			cue_number = tostring(index),
			cue_name = "Cue " .. index,
			fade = "1",
			delay = "0",
			executor_color = 1,
		}
	end
	return rows
end

local rows = rows_of(6)
local sorts = 0
local real_sort = table.sort
table.sort = function(list, compare)
	sorts = sorts + 1
	return real_sort(list, compare)
end
local index = view.frame_index(rows, 25, 1)
local after_build = sorts
view.frame_index(rows, 25, 1)
table.sort = real_sort
eq(sorts, after_build, "an unchanged frame does not sort")
eq(index.ordered == rows, true, "the index uses the snapshot table")
eq(index.at[1], 1, "the first cue stays first")
eq(index.at[6], 6, "the last cue stays last")
eq(#index.by_folder["Exec 1"], 3, "folder rows stay grouped")
eq(index.colors["Exec 1"], 1, "the executor colour is stored")
eq(#view.duplicate_times(index, 1), 0, "a unique number has no duplicates")

rows[1].cue_number = "9"
rows[3].cue_number = "9"
local shared = view.frame_index(rows, 25, 2)
local first_times = view.duplicate_times(shared, 1)
local second_times = view.duplicate_times(shared, 1)
eq(first_times == second_times, true, "duplicate times stay cached")
eq(#first_times, 1, "the repeated number still warns")
eq(view.duplicate_tip("9", first_times, 25):find("9", 1, true) ~= nil, true, "the warning names the number")

local filtered = view.visible(rows, "Cue 2", false, "", false, "", 2)
local shown = view.shown_index(shared, filtered, 25, 2)
local filtered_count = 0
for _, list in pairs(shown.by_folder) do
	filtered_count = filtered_count + #list
end
eq(filtered_count, #filtered, "a search filter indexes only the filtered rows")
eq(shown.ordered == filtered, true, "the filtered index is the filtered list")

local clashes = {
	{ marker_id = 1, folder = "Main", time = 1 },
	{ marker_id = 2, folder = "Main", time = 1 },
}
local indicator = view.time_clashes(clashes, 25, 3, false)
local again = view.time_clashes(clashes, 25, 3, false)
eq(indicator == again, true, "an unchanged project keeps the clash indicator")
eq(#indicator, 1, "the clash indicator names the pair")
local added = {
	clashes[1],
	clashes[2],
	{ marker_id = 3, folder = "Side", time = 4 },
	{ marker_id = 4, folder = "Side", time = 4 },
}
local next_indicator = view.time_clashes(added, 25, 4, false)
eq(next_indicator == indicator, false, "adding a cue invalidates the clash cache")
eq(#next_indicator, 2, "the new cue joins the indicator")

view.reset_display()
local row = rows[2]
view.display_time(row, 25, 7)
view.display_time(row, 25, 7)
eq(view.format_count(), 1, "a row is formatted once across two frames")
view.display_time(row, 25, 8)
eq(view.format_count(), 2, "a write formats the row again")
view.display_time(row, 30, 8)
eq(view.format_count(), 3, "a frame-rate change formats the row again")
view.display_plain(row, "fade", 8, 30)
view.display_plain(row, "fade", 8, 30)
view.display_plain(row, "delay", 8, 30)
view.display_plain(row, "delay", 8, 30)
eq(view.format_count(), 5, "fade and delay are formatted once")

local selected = window_state.new()
selected.selected = { [1] = true, [2] = true }
local targets = window_state.frame_targets(selected, shared)
eq(#targets, 2, "the frame computes the selection once")
eq(window_state.ids_for(selected, targets, 1) == targets, true, "a selected row uses the frame list")
eq(window_state.ids_for(selected, targets, 6)[1], 6, "an unselected row stays alone")

local patches = {}
local ui = {
	field_apply = {},
	edit_field = {},
	buffers = {},
	state = window_state.new(),
	view = view,
	editor = require("cue_editor"),
	frame_targets = nil,
	host = {
		apply_cue_fields = function(_, patch)
			patches[#patches + 1] = patch
			return { accepted = true }
		end,
		number_cues = function(_, text)
			patches.number = text
		end,
		rename_cues = function(_, text)
			patches.rename = text
		end,
	},
	commit = function(_, fn)
		fn()
	end,
}
ui.state.selected = { [2] = true }
local scope = { all_rows = shared, cue_rows = rows, rate = 25 }
local closed = editing.closure_count()
editing.install(ui, row, scope, row.marker_id, "2")
eq(editing.closure_count(), closed, "a frame with no open field creates no field closures")
ui.edit_field["2cue_number"] = true
editing.install(ui, row, scope, row.marker_id, "2")
eq(editing.closure_count() - closed, 4, "an open field creates the four closures")
ui.field_apply["2cue_number"]("4")
ui.field_apply["2cue_name"]("Spot")
ui.field_apply["2fade"]("2")
ui.field_apply["2delay"]("1")
eq(patches.number, nil, "one selected number is a field edit")
eq(patches[1].cue_number, "4", "the cue number is edited")
eq(patches[2].cue_name, "Spot", "the name is edited")
eq(patches[3].fade, "2", "the fade is edited")
eq(patches[4].delay, "1", "the delay is edited")

local many = window_state.new()
many.selected = { [1] = true, [2] = true }
local many_targets = window_state.frame_targets(many, shared)
ui.frame_targets = many_targets
ui.state = many
ui.field_apply["2cue_number"]("11")
ui.field_apply["2cue_name"]("Hit")
eq(patches.number, "11", "a selection shares the cue number")
eq(patches.rename, "Hit", "a selection shares the name")

local drawn = {}
for index = 1, 20 do
	drawn[index] = { marker_id = index + 100 }
end
local at = grid.row_map(drawn)
eq(at[112], 12, "the scroll target is a lookup")
eq(at[104], 4, "the open command menu is a lookup")

local samples = profile.new()
for index = 1, 300 do
	local cost = index / 1000
	profile.push(samples, "liste", {
		index = cost,
		clashes = cost,
		draw = cost,
		tail = cost,
		total = cost * 5,
	})
end
local stats = profile.summary(samples, "liste")
eq(stats.index.p50, 0.150, "p50 is the middle sample")
eq(stats.index.p95, 0.285, "p95 is the high sample")
local text = profile.report(samples)
for _, name in ipairs({ "index", "clashes", "draw", "tail", "total" }) do
	if not text:find("liste " .. name .. " p50", 1, true) then
		harness.fail("the dump is missing " .. name)
	end
end

local layout_source = assert(io.open("src/cue_window/table.lua", "r"))
local layout_body = layout_source:read("*a")
layout_source:close()
local neben_at = layout_body:find('if state.layout == "neben" then', 1, true)
local neben_stop = layout_body:find('elseif state.layout == "tabs" then', neben_at or 1, true)
local neben_body = neben_at and layout_body:sub(neben_at, neben_stop)
if not neben_body or not neben_body:find("column_shares", 1, true) or neben_body:find("HorizontalScrollbar", 1, true) then
	harness.fail("side by side does not share the width across every executor")
end

local source = assert(io.open("src/cue_window/table.lua", "r"))
local table_body = source:read("*a")
source:close()
local include_at = table_body:find("local function include_row", 1, true)
local include_stop = table_body:find("local scope", include_at or 1, true)
local include_body = include_at and table_body:sub(include_at, include_stop)
if not include_body or include_body:find("ipairs", 1, true) then
	harness.fail("include_row still scans the row list")
end

local loop = assert(io.open("scripts/tcm-cues.lua", "r"))
local loop_body = loop:read("*a")
loop:close()
local clock_at = loop_body:find("local read_clock", 1, true)
local clock_stop = loop_body:find("redraw.observe", clock_at or 1, true)
local clock_body = clock_at and loop_body:sub(clock_at, clock_stop)
if not clock_body or not clock_body:find("host.play_position()", 1, true) or not clock_body:find("view.last_played", 1, true) then
	harness.fail("the playhead is read outside playback and live mode")
end

harness.ok()
