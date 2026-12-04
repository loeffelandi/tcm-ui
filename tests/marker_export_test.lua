local toolbar = require("cue_window.toolbar")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq

local ACTION = "Markers/Regions: Export markers/regions to file"
local FOUND = 40368

local function box()
	return { n = 0 }
end

local function api_with(rows, counted)
	local runs = {}
	local undos = {}
	local files = {}
	local api = {
		CF_EnumerateActions = function(_, index)
			counted.n = counted.n + 1
			local row = rows[index + 1]
			if not row then
				return nil
			end
			return row[1], row[2]
		end,
		Main_OnCommand = function(command)
			runs[#runs + 1] = command
		end,
		Undo_BeginBlock = function()
			undos[#undos + 1] = "begin"
		end,
		Undo_EndBlock = function(_, name)
			undos[#undos + 1] = name
		end,
	}
	return api, runs, undos, files
end

local function copy_markers(list)
	local out = {}
	for index, marker in ipairs(list) do
		out[index] = { id = marker.id, name = marker.name, pos = marker.pos }
	end
	return out
end

local function same_markers(actual, expected)
	if #actual ~= #expected then
		return false
	end
	for index, marker in ipairs(expected) do
		local got = actual[index]
		if got.id ~= marker.id or got.name ~= marker.name or got.pos ~= marker.pos then
			return false
		end
	end
	return true
end

local function selection_intact(selected)
	local count = 0
	for id, on in pairs(selected) do
		count = count + 1
		if id ~= 7 or on ~= true then
			return false
		end
	end
	return count == 1
end

local function activate(markers, rows, counted)
	local api, runs, undos, files = api_with(rows, counted)
	local selected = { [7] = true }
	local ui = {
		state = {
			edits_allowed = true,
			notice = nil,
			selected = selected,
		},
		reaper = api,
		markers = markers,
	}
	toolbar.export_markers(ui)
	return ui, runs, undos, files
end

local found_rows = {
	{ 100, "Other" },
	{ FOUND, ACTION },
}

local cases = {
	{},
	{ { id = 1, name = "Hero", pos = 1.5 } },
	{
		{ id = 1, name = "Hero", pos = 1 },
		{ id = 2, name = "Hit", pos = 2 },
		{ id = 3, name = "End", pos = 3 },
	},
	{
		{ id = 4, name = "Hit", pos = 2 },
		{ id = 5, name = "Hit", pos = 4 },
	},
	{ { id = 9, name = "Chorus", pos = 8 } },
}

for _, markers in ipairs(cases) do
	local counted = box()
	local kept = copy_markers(markers)
	local ui, runs, undos, files = activate(markers, found_rows, counted)
	eq(#runs, 1, "one export runs")
	eq(runs[1], FOUND, "the export action runs")
	eq(#undos, 0, "export adds no undo step")
	eq(#files, 0, "cancel writes no file")
	eq(ui.state.notice, nil, "a found export shows no notice")
	eq(ui.export_command, FOUND, "a found command id is remembered")
	if not same_markers(markers, kept) then
		fail("export changes the markers")
	end
	if not selection_intact(ui.state.selected) then
		fail("export changes the selection")
	end
	local before = counted.n
	toolbar.export_markers(ui)
	eq(counted.n, before, "a remembered command is not looked up again")
	eq(#runs, 2, "the remembered command still runs")
end

local missing = box()
local missing_markers = { { id = 1, name = "Hero", pos = 1 } }
local missing_kept = copy_markers(missing_markers)
local missing_ui, missing_runs, missing_undos, missing_files = activate(missing_markers, {}, missing)
eq(#missing_runs, 0, "a missing export runs nothing")
eq(#missing_undos, 0, "a missing export adds no undo step")
eq(#missing_files, 0, "a missing export writes no file")
eq(missing_ui.state.notice, "Marker export is not available.", "a missing export is visible")
eq(missing_ui.export_command, nil, "a miss is not remembered")
if not same_markers(missing_markers, missing_kept) then
	fail("a missing export changes the markers")
end
local missed = missing.n
toolbar.export_markers(missing_ui)
if missing.n <= missed then
	fail("a miss is remembered")
end
eq(missing_ui.export_command, nil, "a second miss is not remembered")

local false_count = box()
local false_ui, false_runs = activate({ { id = 1, name = "Hero", pos = 1 } }, {
	{ false, ACTION },
}, false_count)
eq(#false_runs, 0, "false is not a command")
eq(false_ui.state.notice, "Marker export is not available.", "false shows the notice")
eq(false_ui.export_command, nil, "false is not remembered")

local negative_count = box()
local negative_ui, negative_runs = activate({ { id = 1, name = "Hero", pos = 1 } }, {
	{ -1, ACTION },
}, negative_count)
eq(#negative_runs, 0, "a negative id is not a command")
eq(negative_ui.state.notice, "Marker export is not available.", "a negative id shows the notice")
eq(negative_ui.export_command, nil, "a negative id is not remembered")

local bare = box()
local bare_ui = {
	state = { edits_allowed = true, notice = nil, selected = {} },
	reaper = {},
	markers = {},
}
toolbar.export_markers(bare_ui)
eq(bare.n, 0, "a missing enumerator is not a success")
eq(bare_ui.state.notice, "Marker export is not available.", "no enumerator shows the notice")
eq(bare_ui.export_command, nil, "no enumerator is not remembered")

local other = box()
local other_api, other_runs = api_with(found_rows, other)
local other_ui = {
	state = {
		edits_allowed = false,
		notice = nil,
		selected = { [7] = true },
	},
	reaper = other_api,
	markers = { { id = 1, name = "Hero", pos = 1 } },
	ctx = {},
	frames = {
		warning = function()
			return nil
		end,
	},
	host = {
		frame_rate = function()
			return 30
		end,
		bound_label = function()
			return "Mr24.RPP"
		end,
		duplicate_count = function()
			return 0
		end,
	},
}
toolbar.export_markers(other_ui)
eq(other.n, 0, "another tab does not look up the export")
eq(#other_runs, 0, "another tab does not run the export")
eq(other_ui.state.notice, nil, "another tab adds no notice")
eq(other_ui.export_command, nil, "another tab remembers nothing")
local texts = {}
other_ui.reaper.ImGui_Text = function(_, text)
	texts[#texts + 1] = text
end
toolbar.status(other_ui, nil)
eq(#texts, 1, "another tab shows one notice")
eq(texts[1], "This window edits Mr24.RPP. Switch back to that project to edit.", "the project notice stays")

local drawn = box()
local draw_api = {
	CF_EnumerateActions = function()
		drawn.n = drawn.n + 1
		return nil
	end,
	Main_OnCommand = function()
		drawn.runs = (drawn.runs or 0) + 1
	end,
	ImGui_InputText = function()
		return nil, ""
	end,
	ImGui_GetCursorScreenPos = function()
		return 0, 0
	end,
	ImGui_GetFrameHeight = function()
		return 18
	end,
	ImGui_GetContentRegionAvail = function()
		return 0
	end,
	ImGui_GetWindowDrawList = function()
		return {}
	end,
	ImGui_BeginPopup = function()
		return false
	end,
}
setmetatable(draw_api, {
	__index = function()
		return function()
			return nil
		end
	end,
})
local draw_ui = {
	ctx = {},
	state = {
		rate_ready = true,
		layout = "liste",
		tab_name = "",
		search_text = "",
		filter_executor = false,
		filter_track = false,
		live = false,
		chase_tabs = false,
		jump = false,
		edits_allowed = true,
	},
	clashes = {},
	roles = {},
	reaper = draw_api,
	theme = {
		icon_beside = function() end,
		icon_button = function()
			return false
		end,
	},
	mark_popup = function(open)
		return open
	end,
	host = {},
	input = {
		plain = function()
			return false
		end,
	},
	list_rows = {},
}
toolbar.draw(draw_ui)
eq(drawn.n, 0, "a frame does not enumerate actions")
eq(drawn.runs or 0, 0, "a frame does not run the export")

harness.ok()
