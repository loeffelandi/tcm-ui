-- The cue table: columns, clipping, and one row.
-- This module keeps no state of its own.

local editing = require("cue_window.editing")
local executor = require("cue_window.executor")
local window_state = require("cue_window.state")
local row_paint = require("cue_window.row")


local function table_flags(ui)
	if ui.table_flag_value then
		return ui.table_flag_value
	end
	local flag = 0
	for _, name in ipairs({
		"ImGui_TableFlags_Borders",
		"ImGui_TableFlags_RowBg",
		"ImGui_TableFlags_ScrollY",
		"ImGui_TableFlags_Resizable",
		"ImGui_TableFlags_Reorderable",
		"ImGui_TableFlags_SizingStretchProp",
	}) do
		if ui.reaper[name] then
			flag = flag | ui.reaper[name]()
		end
	end
	ui.table_flag_value = flag
	return flag
end

local function jump_flags(ui)
	if ui.jump_flag_value then
		return ui.jump_flag_value
	end
	local flag = 0
	for _, name in ipairs({
		"ImGui_TableColumnFlags_WidthFixed",
		"ImGui_TableColumnFlags_NoResize",
		"ImGui_TableColumnFlags_NoReorder",
	}) do
		if ui.reaper[name] then
			flag = flag | ui.reaper[name]()
		end
	end
	ui.jump_flag_value = flag
	return flag
end

local function insert_ordered(ui, list, row)
	local time = row.time or 0
	local id = row.marker_id or 0
	local at = #list + 1
	for index, other in ipairs(list) do
		local other_time = other.time or 0
		local other_id = other.marker_id or 0
		if time < other_time or (time == other_time and id < other_id) then
			at = index
			break
		end
	end
	table.insert(list, at, row)
end

local function rows_have(ui, rows, marker_id)
	for _, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			return true
		end
	end
	return false
end

local function with_marked(ui, filtered, rows, marked)
	for _, row in ipairs(filtered) do
		if row.marker_id == marked then
			return filtered
		end
	end
	local copy = {}
	for index, row in ipairs(filtered) do
		copy[index] = row
	end
	for _, row in ipairs(rows) do
		if row.marker_id == marked then
			insert_ordered(ui, copy, row)
			break
		end
	end
	return copy
end


local function row_map(drawn)
	local at = {}
	for index, row in ipairs(drawn or {}) do
		if row.marker_id ~= nil then
			at[row.marker_id] = index
		end
	end
	return at
end

local function draw_rows(ui, drawn, all_rows, show_executor, position, marked, do_scroll, scroll_target, table_id)
	local track_only = show_executor == "track"
	local show_track = show_executor == true or track_only
	local columns = show_track and 9 or 8
	local _, height = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
	if not ui.reaper.ImGui_BeginTable(ui.ctx, table_id, columns, table_flags(ui), 0, height) then
		return
	end
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "##jump", jump_flags(ui), 28)
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Time")
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Δ")
	if show_track then
		ui.reaper.ImGui_TableSetupColumn(ui.ctx, track_only and "Track" or "Executor")
	end
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Cue")
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Name")
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Command")
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Fade")
	ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Delay")
	if ui.reaper.ImGui_TableSetupScrollFreeze then
		ui.reaper.ImGui_TableSetupScrollFreeze(ui.ctx, 0, 1)
	end
	local header_row = ui.reaper.ImGui_TableRowFlags_Headers and ui.reaper.ImGui_TableRowFlags_Headers() or 0
	ui.reaper.ImGui_TableNextRow(ui.ctx, header_row)
	local function heading(text)
		ui.reaper.ImGui_TableNextColumn(ui.ctx)
		if ui.reaper.ImGui_TableHeader then
			ui.reaper.ImGui_TableHeader(ui.ctx, text)
		else
			ui.reaper.ImGui_Text(ui.ctx, text)
		end
	end
	heading("##jump")
	heading("Time")
	ui.reaper.ImGui_TableNextColumn(ui.ctx)
	local delta_label = (ui.state.delta_mode == "next" and "Δ next" or "Δ prev") .. "##delta" .. table_id
	local delta_tip = ui.state.delta_mode == "next" and "Time before the next cue" or "Time after the previous cue"
	ui.reaper.ImGui_TableHeader(ui.ctx, delta_label)
	if ui.reaper.ImGui_IsItemClicked(ui.ctx) then
		ui.state.delta_mode = ui.state.delta_mode == "next" and "prev" or "next"
	end
	ui.reaper.ImGui_SetItemTooltip(ui.ctx, delta_tip)
	if show_track then
		heading(track_only and "Track" or "Executor")
	end
	heading("Cue")
	heading("Name")
	heading("Command")
	heading("Fade")
	heading("Delay")
	local rate = ui.host.frame_rate()
	local cue_rows = all_rows
	if type(all_rows) == "table" and all_rows.ordered and all_rows.at then
		cue_rows = all_rows.ordered
	end
	local drawn_at = row_map(drawn)
	local function include_row(clipper, marker_id)
		local index = marker_id and drawn_at[marker_id]
		if not index or not ui.reaper.ImGui_ListClipper_IncludeItemByIndex then
			return
		end
		ui.reaper.ImGui_ListClipper_IncludeItemByIndex(clipper, index - 1)
	end
	local scope = {
		marked = marked,
		position = position,
		rate = rate,
		all_rows = all_rows,
		show_track = show_track,
		track_only = track_only,
		cue_rows = cue_rows,
		do_scroll = do_scroll,
		scroll_target = scroll_target,
		columns = columns,
	}
	if ui.reaper.ImGui_CreateListClipper and ui.reaper.ImGui_ListClipper_Begin and ui.reaper.ImGui_ListClipper_Step and ui.reaper.ImGui_ListClipper_End then
		if ui.row_clipper and ui.reaper.ImGui_ValidatePtr and not ui.reaper.ImGui_ValidatePtr(ui.row_clipper, "ImGui_ListClipper*") then
			ui.row_clipper = nil
		end
		if not ui.row_clipper then
			ui.row_clipper = ui.reaper.ImGui_CreateListClipper(ui.ctx)
		end
		local clipper = ui.row_clipper
		ui.reaper.ImGui_ListClipper_Begin(clipper, #drawn)
		if do_scroll then
			include_row(clipper, scroll_target)
		end
		include_row(clipper, ui.state.command_open)
		while ui.reaper.ImGui_ListClipper_Step(clipper) do
			local display_start, display_end = ui.reaper.ImGui_ListClipper_GetDisplayRange(clipper)
			for index = (display_start or 0) + 1, display_end or 0 do
				local row = drawn[index]
				if row then
					row_paint.draw(ui, row, scope)
				end
			end
		end
		ui.reaper.ImGui_ListClipper_End(clipper)
	else
		for _, row in ipairs(drawn) do
			row_paint.draw(ui, row, scope)
		end
	end
	ui.reaper.ImGui_EndTable(ui.ctx)
end


local function copy_weights(weights)
	local copy = {}
	if type(weights) == "table" then
		for key, value in pairs(weights) do
			copy[key] = value
		end
	end
	return copy
end

local COLUMN_MINIMUM = 96
local COLUMN_GAP = 6

local function column_splitter(ui, id, height)
	local reaper = ui.reaper
	if not reaper.ImGui_InvisibleButton then
		return nil
	end
	reaper.ImGui_InvisibleButton(ui.ctx, id, COLUMN_GAP, height)
	local hovered = reaper.ImGui_IsItemHovered and reaper.ImGui_IsItemHovered(ui.ctx)
	local active = reaper.ImGui_IsItemActive and reaper.ImGui_IsItemActive(ui.ctx)
	if (hovered or active) and reaper.ImGui_SetMouseCursor and reaper.ImGui_MouseCursor_ResizeEW then
		reaper.ImGui_SetMouseCursor(ui.ctx, reaper.ImGui_MouseCursor_ResizeEW())
	end
	local state = ui.state
	if not active or not reaper.ImGui_GetMousePos then
		if state.column_drag and state.column_drag.id == id then
			state.column_drag = nil
		end
		return nil
	end
	local x = reaper.ImGui_GetMousePos(ui.ctx)
	local drag = state.column_drag
	if not drag or drag.id ~= id then
		drag = { id = id, x = x, weights = copy_weights(state.column_weights) }
		state.column_drag = drag
	end
	return x - drag.x, drag.weights
end

local function layout(ui, shown)
	local state = ui.state
	state.active_rows = {}
	local names = shown.names
	local frame = shown.frame
	if state.layout == "neben" then
		local width, row_height = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
		local count = #names
		if count == 0 then
			ui.reaper.ImGui_Text(ui.ctx, "")
		end
		local active = {}
		for _, name in ipairs(names) do
			for _, row in ipairs(shown.by_folder[name] or {}) do
				active[#active + 1] = row
			end
		end
		state.active_rows = active
		local widths = ui.view.column_shares(names, state.column_weights, width, COLUMN_MINIMUM, COLUMN_GAP)
		for column, name in ipairs(names) do
			local column_width = widths[column] or 0
			if ui.reaper.ImGui_BeginChild(ui.ctx, "col" .. name, column_width, 0) then
				executor.heading(ui, frame, name, true)
				draw_rows(ui, shown.by_folder[name] or {}, frame, "track", shown.position, shown.marked, shown.do_scroll, shown.scroll_target, "cues-" .. name)
				ui.reaper.ImGui_EndChild(ui.ctx)
			end
			if column < count then
				ui.reaper.ImGui_SameLine(ui.ctx, 0, 0)
				local delta, origin = column_splitter(ui, "##split" .. name, row_height or 0)
				if delta and delta ~= 0 then
					state.column_weights = ui.view.drag_shares(names, origin, name, delta, width, COLUMN_MINIMUM, COLUMN_GAP)
				end
				ui.reaper.ImGui_SameLine(ui.ctx, 0, 0)
			end
		end
	elseif state.layout == "tabs" then
		if ui.reaper.ImGui_BeginTabBar(ui.ctx, "executors") then
			for _, name in ipairs(names) do
				local flags = 0
				if shown.forced_tab and name == shown.forced_tab and ui.reaper.ImGui_TabItemFlags_SetSelected then
					flags = ui.reaper.ImGui_TabItemFlags_SetSelected()
				end
				local tab_colors = ui.theme.tab(ui, executor.color_of(ui, frame, name))
				if ui.reaper.ImGui_BeginTabItem(ui.ctx, name, nil, flags) then
					state.active_rows = shown.by_folder[name] or {}
					if state.tab_name ~= name then
						editing.flush_bound(ui)
						state.tab_name = name
					end
					executor.heading(ui, frame, name, true)
					draw_rows(ui, shown.by_folder[name] or {}, frame, "track", shown.position, shown.marked, shown.do_scroll, shown.scroll_target, "cues-tab-" .. name)
					ui.reaper.ImGui_EndTabItem(ui.ctx)
				end
				if tab_colors > 0 then
					ui.reaper.ImGui_PopStyleColor(ui.ctx, tab_colors)
				end
			end
			ui.reaper.ImGui_EndTabBar(ui.ctx)
		end
	else
		state.active_rows = shown.filtered
		draw_rows(ui, shown.filtered, frame, true, shown.position, shown.marked, shown.do_scroll, shown.scroll_target, "cues")
	end
end


return {
	draw = draw_rows,
	layout = layout,
	rows_have = rows_have,
	with_marked = with_marked,
	row_map = row_map,
}
