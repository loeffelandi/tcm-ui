-- Search, filters, layout, and the controls at the right of the cue window.
-- This module keeps no state of its own.

local editing = require("cue_window.editing")
local menus = require("cue_window.menus")
local window_state = require("cue_window.state")
local undo = require("undo")

local function layout_button(ui, id, label, kind)
	if ui.theme.icon_button(ui, label, kind, ui.state.layout == id, true, true) then
		ui.state.layout = id
	end
end

local function ensure_frame_rate(ui)
	if ui.state.rate_ready then
		return
	end
	ui.state.rate_ready = true
	local rate = ui.host.frame_rate()
	if type(rate) ~= "number" or rate <= 0 then
		ui.reaper.Undo_BeginBlock()
		ui.host.set_frame_rate(30)
		ui.reaper.Undo_EndBlock("TCM Framerate", -1)
	end
end

local function frame_control(ui)
	local rate = ui.host.frame_rate()
	local shown = ui.frames.display(rate)
	local label = tostring(shown)
	if shown == math.floor(shown) then
		label = tostring(math.floor(shown))
	end
	ui.reaper.ImGui_SetNextItemWidth(ui.ctx, 72)
	if ui.reaper.ImGui_BeginCombo(ui.ctx, "Framerate", label) then
		for _, choice in ipairs({ 25, 30 }) do
			if ui.reaper.ImGui_Selectable(ui.ctx, tostring(choice) .. "##fps" .. choice, math.floor(shown + 0.5) == choice) then
				ui.reaper.Undo_BeginBlock()
				ui.host.set_frame_rate(choice)
				ui.reaper.Undo_EndBlock("TCM Framerate", -1)
			end
		end
		ui.reaper.ImGui_EndCombo(ui.ctx)
	end
end

local function syntax_control(ui)
	local choice = ui.host.syntax()
	local label = "grandMA2"
	if choice == "ma3" then
		label = "grandMA3"
	end
	ui.reaper.ImGui_SetNextItemWidth(ui.ctx, 120)
	if ui.reaper.ImGui_BeginCombo(ui.ctx, "Syntax", label) then
		local choices = {
			{ id = "ma2", label = "grandMA2" },
			{ id = "ma3", label = "grandMA3" },
		}
		for _, row in ipairs(choices) do
			if ui.reaper.ImGui_Selectable(ui.ctx, row.label .. "##syntax" .. row.id, choice == row.id) and choice ~= row.id then
				ui.reaper.Undo_BeginBlock()
				ui.host.set_syntax(row.id)
				ui.reaper.Undo_EndBlock("TCM Syntax", -1)
			end
		end
		ui.reaper.ImGui_EndCombo(ui.ctx)
	end
end

local function filter_choice(ui, label, on)
	return ui.reaper.ImGui_Selectable(ui.ctx, label, on, 0, 0, 20)
end

local function filter_menu(ui)
	local armed = ui.state.filter_executor or ui.state.filter_track
	if ui.theme.icon_button(ui, "Filter", "filter", armed, true, true) then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "filters")
	end
	local pushed = 0
	if ui.reaper.ImGui_StyleVar_WindowPadding then
		ui.reaper.ImGui_PushStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_WindowPadding(), 8, 4)
		pushed = pushed + 1
	end
	if ui.reaper.ImGui_StyleVar_ItemSpacing then
		ui.reaper.ImGui_PushStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_ItemSpacing(), 8, 0)
		pushed = pushed + 1
	end
	if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "filters")) then
		if filter_choice(ui, "Selected Executor", ui.state.filter_executor) then
			ui.state.filter_executor = not ui.state.filter_executor
			ui.state.filter_track = false
		end
		if filter_choice(ui, "Selected Track", ui.state.filter_track) then
			ui.state.filter_track = not ui.state.filter_track
			ui.state.filter_executor = false
		end
		ui.reaper.ImGui_EndPopup(ui.ctx)
	end
	if pushed > 0 then
		ui.reaper.ImGui_PopStyleVar(ui.ctx, pushed)
	end
end

local function live_button(ui)
	if ui.theme.icon_button(ui, "Live", "live", ui.state.live, true, false) then
		ui.state.live = not ui.state.live
	end
end

local function chase_button(ui)
	if ui.theme.icon_button(ui, "Chase", "chase", ui.state.chase_tabs, true, false) then
		ui.state.chase_tabs = not ui.state.chase_tabs
	end
end

local function jump_button(ui)
	if ui.theme.icon_button(ui, "Jump", "jump", ui.state.jump, true, false) then
		ui.state.jump = not ui.state.jump
	end
end

local function toolbar_split(ui)
	ui.reaper.ImGui_SameLine(ui.ctx)
	local x, y = ui.reaper.ImGui_GetCursorScreenPos(ui.ctx)
	local height = ui.reaper.ImGui_GetFrameHeight(ui.ctx)
	ui.reaper.ImGui_Dummy(ui.ctx, 12, height)
	local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
	ui.reaper.ImGui_DrawList_AddLine(draw, x + 6, y + 4, x + 6, y + height - 4, ui.roles.muted or ui.roles.border or 0xFFFFFF66, 1)
	ui.reaper.ImGui_SameLine(ui.ctx)
end

local function transport_nudge(ui, frames, seconds)
	local ids = menus.selected_ids(ui, ui.list_rows)
	if #ids < 1 then
		return
	end
	local by_id = {}
	for _, row in ipairs(ui.list_rows or {}) do
		if row.marker_id ~= nil then
			by_id[row.marker_id] = row
		end
	end
	local delta = ui.view.nudge_delta(frames, seconds, ui.host.frame_rate())
	ui.commit("TCM Time", function()
		for _, id in ipairs(ids) do
			local row = by_id[id]
			local time = tonumber(row and row.time) or 0
			window_state.note_unlinked(ui.state, ui.host.apply_cue_time(id, time + delta))
		end
	end)
end

local function place_at_right(ui, width)
	ui.reaper.ImGui_SameLine(ui.ctx)
	local avail = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
	local slack = avail - width
	if slack > 0 then
		local height = ui.reaper.ImGui_GetFrameHeight(ui.ctx)
		local clicked = ui.reaper.ImGui_InvisibleButton(ui.ctx, "##toolbar-gap", slack, height)
		if clicked and ui.input.plain(ui) and not ui.popup_held and not ui.block_shortcuts then
			window_state.clear(ui.state)
		end
		ui.reaper.ImGui_SameLine(ui.ctx, 0, 0)
	end
end

local function help_button(ui)
	if ui.theme.icon_button(ui, "Help", "help", false, true, true) then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "help")
	end
	if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "help")) then
		ui.reaper.ImGui_Text(ui.ctx, "Names")
		ui.reaper.ImGui_Text(ui.ctx, "test 1 counts up: test 1, test 2, test 3")
		ui.reaper.ImGui_Text(ui.ctx, "test 1x2 repeats: test 1, test 2, test 1")
		ui.reaper.ImGui_Text(ui.ctx, "Hit copies Hit onto every cue")
		if ui.reaper.ImGui_Separator then
			ui.reaper.ImGui_Separator(ui.ctx)
		end
		ui.reaper.ImGui_Text(ui.ctx, "Numbers")
		ui.reaper.ImGui_Text(ui.ctx, "11 counts by 1: 11, 12, 13")
		ui.reaper.ImGui_Text(ui.ctx, "5.2/0.2 steps by 0.2: 5.2, 5.4, 5.6")
		ui.reaper.ImGui_Text(ui.ctx, "5.2x2 repeats by 1: 5.2, 6.2, 5.2")
		ui.reaper.ImGui_Text(ui.ctx, "11x2/0.5 repeats two: 11, 11.5, 11")
		ui.reaper.ImGui_Text(ui.ctx, "11.2 x4/0.2 repeats four: 11.2, 11.4, 11.6, 11.8")
		ui.reaper.ImGui_EndPopup(ui.ctx)
	end
end

local function exec_config_modal(ui)
	if not ui.reaper.ImGui_BeginPopupModal or not ui.host.executor_names then
		return
	end
	if ui.reaper.ImGui_SetNextWindowSize and ui.reaper.ImGui_Cond_Once then
		ui.reaper.ImGui_SetNextWindowSize(ui.ctx, 440, 0, ui.reaper.ImGui_Cond_Once())
	end
	if not ui.reaper.ImGui_BeginPopupModal(ui.ctx, "ExecConfig", nil, 0) then
		if ui.color_undo == "exec-config" then
			menus.end_color_undo(ui)
		end
		return
	end
	local names = ui.host.executor_names()
	if #names == 0 then
		ui.reaper.ImGui_Text(ui.ctx, "No executor in this project")
	elseif ui.reaper.ImGui_BeginTable then
		local sizing = ui.reaper.ImGui_TableFlags_SizingStretchProp and ui.reaper.ImGui_TableFlags_SizingStretchProp() or 0
		local flags = ui.reaper.ImGui_ColorEditFlags_NoInputs and ui.reaper.ImGui_ColorEditFlags_NoInputs() or 0
		local any_changed = false
		if ui.reaper.ImGui_BeginTable(ui.ctx, "exec-config-rows", 3, sizing) then
			ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Executor", 0)
			ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Mode", 0)
			ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Color", 0)
			ui.reaper.ImGui_TableHeadersRow(ui.ctx)
			for _, name in ipairs(names) do
				local mode = ui.host.executor_mode(name)
				ui.reaper.ImGui_TableNextRow(ui.ctx)
				ui.reaper.ImGui_TableNextColumn(ui.ctx)
				ui.reaper.ImGui_Text(ui.ctx, name)
				ui.reaper.ImGui_TableNextColumn(ui.ctx)
				if ui.reaper.ImGui_RadioButton(ui.ctx, "status##" .. name, mode == "status") and mode ~= "status" then
					undo.run(ui.reaper, "TCM Mode", function()
						return ui.host.set_executor_mode_at(name, "status")
					end)
				end
				ui.reaper.ImGui_SameLine(ui.ctx)
				if ui.reaper.ImGui_RadioButton(ui.ctx, "bump##" .. name, mode == "bump") and mode ~= "bump" then
					undo.run(ui.reaper, "TCM Mode", function()
						return ui.host.set_executor_mode_at(name, "bump")
					end)
				end
				ui.reaper.ImGui_TableNextColumn(ui.ctx)
				local native = ui.host.executor_color(name)
				local changed, picked = ui.reaper.ImGui_ColorEdit3(ui.ctx, "##color" .. name, ui.edit_color(native ~= 0 and native or 0), flags)
				if changed then
					any_changed = true
					menus.begin_color_undo(ui, "exec-config")
					ui.host.set_executor_color(name, ui.native_from_imgui(picked))
				end
			end
			ui.reaper.ImGui_EndTable(ui.ctx)
		end
		if not any_changed and ui.color_undo == "exec-config" then
			menus.end_color_undo(ui)
		end
	end
	if ui.reaper.ImGui_Button(ui.ctx, "Close") then
		ui.reaper.ImGui_CloseCurrentPopup(ui.ctx)
	end
	ui.reaper.ImGui_EndPopup(ui.ctx)
end

local EXPORT_ACTION = "Markers/Regions: Export markers/regions to file"

local function command_named(api, wanted)
	if not api.CF_EnumerateActions then
		return nil
	end
	local index = 0
	while index < 20000 do
		local command, name = api.CF_EnumerateActions(0, index, "")
		if type(command) ~= "number" or command <= 0 then
			return nil
		end
		if name == wanted then
			return command
		end
		index = index + 1
	end
	return nil
end

local function export_markers(ui)
	if not ui.state.edits_allowed then
		return
	end
	local command = ui.export_command
	if type(command) ~= "number" or command <= 0 then
		command = command_named(ui.reaper, EXPORT_ACTION)
	end
	if type(command) ~= "number" or command <= 0 then
		ui.state.notice = "Marker export is not available."
		return
	end
	ui.export_command = command
	ui.reaper.Main_OnCommand(command, 0)
end

local function export_button(ui)
	if ui.theme.icon_button(ui, "Export markers", "export", false, true, true) then
		export_markers(ui)
	end
end

local function settings_menu(ui)
	if ui.theme.icon_button(ui, "Settings", "gear", false, false, true) then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "settings")
	end
	if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "settings")) then
		frame_control(ui)
		syntax_control(ui)
		if ui.reaper.ImGui_Button(ui.ctx, "Land markers") then
			ui.host.place_unlinked_markers()
		end
		ui.reaper.ImGui_EndPopup(ui.ctx)
	end
end

local function right_tools(ui)
	local spacing = 8
	if ui.reaper.ImGui_GetStyleVar and ui.reaper.ImGui_StyleVar_ItemSpacing then
		local gap = ui.reaper.ImGui_GetStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_ItemSpacing())
		if type(gap) == "number" then
			spacing = gap
		end
	end
	local clashes = ui.clashes or ui.view.time_clashes(ui.host.list_cue_rows(), ui.host.frame_rate(), ui.host.project_state(), ui.state.live)
	local width = 22 + spacing + 12 + spacing + 22 + spacing + 22
	if #clashes > 0 then
		width = width + 22 + spacing
	end
	place_at_right(ui, width)
	if #clashes > 0 then
		if ui.theme.icon_button(ui, "Time clash", "warn", false, true, true) then
			ui.reaper.ImGui_OpenPopup(ui.ctx, "time-clash")
		end
		if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "time-clash")) then
			for _, clash in ipairs(clashes) do
				if ui.reaper.ImGui_MenuItem(ui.ctx, clash.executor .. " " .. clash.clock, "", false) then
					ui.host.jump_to(clash.time)
				end
			end
			ui.reaper.ImGui_EndPopup(ui.ctx)
		end
		ui.reaper.ImGui_SameLine(ui.ctx)
	end
	help_button(ui)
	toolbar_split(ui)
	export_button(ui)
	settings_menu(ui)
end


local function draw(ui)
	ensure_frame_rate(ui)
	ui.theme.icon_beside(ui, "search", "Search")
	ui.reaper.ImGui_SetNextItemWidth(ui.ctx, 180)
	local _, next_search = ui.reaper.ImGui_InputText(ui.ctx, "##Search", ui.state.search_text)
	ui.state.search_text = next_search
	ui.reaper.ImGui_SetItemTooltip(ui.ctx, "Search")
	ui.reaper.ImGui_SameLine(ui.ctx)
	filter_menu(ui)
	toolbar_split(ui)
	layout_button(ui, "liste", "List", "list")
	layout_button(ui, "neben", "Side by side", "columns")
	layout_button(ui, "tabs", "Tabs", "tabs")
	toolbar_split(ui)
	live_button(ui)
	if ui.state.layout == "tabs" then
		chase_button(ui)
	end
	jump_button(ui)
	toolbar_split(ui)
	local steps = {
		{ "-1s", 0, -1 },
		{ "-10f", -10, 0 },
		{ "-1f", -1, 0 },
		{ "+1f", 1, 0 },
		{ "+10f", 10, 0 },
		{ "+1s", 0, 1 },
	}
	for index, step in ipairs(steps) do
		if index > 1 then
			ui.reaper.ImGui_SameLine(ui.ctx)
		end
		if ui.reaper.ImGui_Button(ui.ctx, step[1]) then
			transport_nudge(ui, step[2], step[3])
		end
	end
	toolbar_split(ui)
	if ui.reaper.ImGui_Button(ui.ctx, "ExecConfig") then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "ExecConfig")
	end
	right_tools(ui)
	local state = ui.state
	local view_key = table.concat({
		tostring(state.layout),
		tostring(state.tab_name),
		tostring(state.search_text),
		state.filter_executor and "1" or "0",
		state.filter_track and "1" or "0",
		state.live and "1" or "0",
		state.chase_tabs and "1" or "0",
	}, "\0")
	if ui.last_view_key and view_key ~= ui.last_view_key then
		editing.flush_bound(ui)
	end
	ui.last_view_key = view_key
	exec_config_modal(ui)
end


local function status(ui, last_error)
	local state = ui.state
	if last_error then
		ui.reaper.ImGui_Text(ui.ctx, last_error)
	end
	if not state.edits_allowed then
		ui.reaper.ImGui_Text(ui.ctx, "This window edits " .. ui.host.bound_label() .. ". Switch back to that project to edit.")
	end
	local rate_warning = ui.frames.warning(ui.host.frame_rate())
	if rate_warning then
		ui.reaper.ImGui_Text(ui.ctx, rate_warning)
	end
	if state.notice then
		ui.reaper.ImGui_Text(ui.ctx, state.notice)
	end
	local ignored = ui.host.duplicate_count()
	if ignored > 0 then
		local label = "1 ignored duplicate"
		if ignored ~= 1 then
			label = tostring(ignored) .. " ignored duplicates"
		end
		ui.reaper.ImGui_Text(ui.ctx, label)
	end
	return last_error
end


return {
	draw = draw,
	status = status,
	export_markers = export_markers,
}
