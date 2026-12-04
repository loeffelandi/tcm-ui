-- Executor colour, the executor cell, and the folder heading.
-- This module keeps no state of its own.

local editing = require("cue_window.editing")
local menus = require("cue_window.menus")

local function executor_popup(ui, folder, color)
	if not folder or folder == "" then
		return
	end
	local popup = "exec" .. folder
	if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, popup)) then
		local flags = ui.reaper.ImGui_ColorEditFlags_NoInputs and ui.reaper.ImGui_ColorEditFlags_NoInputs() or 0
		local changed, picked = ui.reaper.ImGui_ColorEdit3(ui.ctx, "Executor##" .. popup, ui.edit_color(color ~= 0 and color or 0), flags)
		if changed then
			menus.begin_color_undo(ui, popup)
			ui.host.set_executor_color(folder, ui.native_from_imgui(picked))
		end
		ui.reaper.ImGui_EndPopup(ui.ctx)
	elseif ui.color_undo == popup then
		menus.end_color_undo(ui)
	end
end

local function paint_executor_fill(ui, x, y, width, height, fill, executor_color, track_color)
	if fill == "none" or not ui.reaper.ImGui_DrawList_AddRectFilled or width <= 0 or height <= 0 then
		return
	end
	local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
	local function rect(left, right, color)
		if color and color ~= 0 and right > left then
			ui.reaper.ImGui_DrawList_AddRectFilled(draw, left, y, right, y + height, ui.theme.color(ui, color))
		end
	end
	local right = x + width
	if fill == "split" and ui.reaper.ImGui_DrawList_AddRectFilledMultiColor then
		local left_end, right_start = ui.view.gradient_band(width)
		local band_left = x + left_end
		local band_right = x + right_start
		rect(x, band_left, executor_color)
		local executor = ui.theme.color(ui, executor_color)
		local track = ui.theme.color(ui, track_color)
		ui.reaper.ImGui_DrawList_AddRectFilledMultiColor(draw, band_left, y, band_right, y + height, executor, track, track, executor)
		rect(band_right, right, track_color)
	elseif fill == "split" then
		local mid = x + width / 2
		rect(x, mid, executor_color)
		rect(mid, right, track_color)
	elseif fill == "executor" then
		rect(x, right, executor_color)
	elseif fill == "track" then
		rect(x, right, track_color)
	end
end

local function executor_cell_menu(ui, row)
	local popup = "exec-cell"
	if ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, popup)) then
		local folder = row.folder or ""
		local subtrack = row.subtrack or ""
		local names = ui.view.color_menu(folder, subtrack)
		local executor_color = row.executor_color or 0
		local track_color = row.track_color or 0
		ui.state.cell_menu.held = ui.state.cell_menu.held or {}
		for index, name in ipairs(names) do
			local current = index == 1 and executor_color or track_color
			local shown = ui.state.cell_menu.held[index]
			if shown == nil then
				shown = ui.edit_color(current ~= 0 and current or 0)
				ui.state.cell_menu.held[index] = shown
			end
			local flags = ui.reaper.ImGui_ColorEditFlags_NoInputs and ui.reaper.ImGui_ColorEditFlags_NoInputs() or 0
			local changed, picked = ui.reaper.ImGui_ColorEdit3(ui.ctx, name .. "##" .. popup .. index, shown, flags)
			if changed then
				ui.state.cell_menu.held[index] = picked
				menus.begin_color_undo(ui, popup)
				local native = ui.native_from_imgui(picked)
				if index == 1 then
					ui.host.set_executor_color(folder, native)
				else
					ui.host.set_child_track_color(folder, name, native)
				end
			end
		end
		ui.reaper.ImGui_EndPopup(ui.ctx)
	elseif ui.color_undo == popup then
		menus.end_color_undo(ui)
	end
end

local function executor_cell(ui, row, track_only)
	ui.reaper.ImGui_TableNextColumn(ui.ctx)
	local folder = row.folder or ""
	local subtrack = row.subtrack or ""
	local executor_color = row.executor_color or 0
	local track_color = row.track_color or 0
	local label = track_only and ui.view.track_label(folder, subtrack) or ui.view.executor_label(folder, subtrack)
	local fill = track_only and (track_color ~= 0 and "track" or "none") or ui.view.executor_fill(executor_color, track_color, subtrack)
	local x, y = ui.reaper.ImGui_GetCursorScreenPos(ui.ctx)
	local width = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
	local height = ui.reaper.ImGui_GetFrameHeight and ui.reaper.ImGui_GetFrameHeight(ui.ctx) or 18
	paint_executor_fill(ui, x, y, width, height, fill, executor_color, track_color)
	local shown = label ~= "" and (label .. "##exec" .. row.marker_id) or ("##exec" .. row.marker_id)
	local centered = false
	if ui.reaper.ImGui_StyleVar_SelectableTextAlign then
		ui.reaper.ImGui_PushStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_SelectableTextAlign(), 0.5, 0.5)
		centered = true
	end
	if ui.reaper.ImGui_SetNextItemAllowOverlap then
		ui.reaper.ImGui_SetNextItemAllowOverlap(ui.ctx)
	end
	if ui.reaper.ImGui_Selectable(ui.ctx, shown, false, 0, width, height) and folder ~= "" and ui.input.plain(ui) then
		ui.state.cell_menu = { folder = folder, subtrack = subtrack, marker_id = row.marker_id }
		ui.reaper.ImGui_OpenPopup(ui.ctx, "exec-cell")
	end
	editing.watch(ui, row.marker_id, nil)
	if centered then
		ui.reaper.ImGui_PopStyleVar(ui.ctx)
	end
	if ui.state.cell_menu and ui.state.cell_menu.marker_id == row.marker_id then
		executor_cell_menu(ui, row)
	end
end

local function executor_color_of(ui, rows, name)
	if type(rows) ~= "table" then
		return 0
	end
	if rows.colors then
		return rows.colors[name] or 0
	end
	for _, row in ipairs(rows) do
		if (row.folder or "") == name then
			return row.executor_color or 0
		end
	end
	return 0
end

local function executor_heading(ui, rows, name, span)
	local color = executor_color_of(ui, rows, name)
	local width = span and ui.reaper.ImGui_GetContentRegionAvail(ui.ctx) or 0
	local height = span and ui.reaper.ImGui_GetFrameHeight and ui.reaper.ImGui_GetFrameHeight(ui.ctx) or 0
	local ink = 0
	if span and color ~= 0 and width > 0 and height > 0 and ui.reaper.ImGui_DrawList_AddRectFilled then
		local x, y = ui.reaper.ImGui_GetCursorScreenPos(ui.ctx)
		local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
		ui.reaper.ImGui_DrawList_AddRectFilled(draw, x, y, x + width, y + height, ui.theme.color(ui, color))
		if ui.reaper.ImGui_Col_Text then
			ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_Text(), ui.theme.ink(ui, color))
			ink = ink + 1
		end
	end
	if ui.reaper.ImGui_Selectable(ui.ctx, name .. "##exechead", false, 0, width, height) then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "exec" .. name)
	end
	if ink > 0 then
		ui.reaper.ImGui_PopStyleColor(ui.ctx, ink)
	end
	executor_popup(ui, name, color)
end


return {
	executor_popup = executor_popup,
	paint_executor_fill = paint_executor_fill,
	executor_cell_menu = executor_cell_menu,
	executor_cell = executor_cell,
	executor_color_of = executor_color_of,
	executor_heading = executor_heading,
	heading = executor_heading,
	color_of = executor_color_of,
	cell = executor_cell,
}
