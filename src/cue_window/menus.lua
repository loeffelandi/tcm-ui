-- Row menu, delete confirmation, and the colour undo block.
-- This module keeps no state of its own.

local window_state = require("cue_window.state")

local function end_color_undo(ui)
	if ui.color_undo then
		ui.reaper.Undo_EndBlock("TCM Color", -1)
		ui.color_undo = nil
	end
end

local function begin_color_undo(ui, popup)
	if ui.color_undo == popup then
		return
	end
	end_color_undo(ui)
	ui.reaper.Undo_BeginBlock()
	ui.color_undo = popup
end

local function confirm_delete(ui, ids)
	local count = ids and #ids or 0
	if count < 1 then
		return
	end
	local question = "Are you sure you want to delete this cue?"
	if count > 1 then
		question = "Are you sure you want to delete these " .. count .. " cues?"
	end
	local title = count > 1 and "Delete cues" or "Delete cue"
	if ui.reaper.MB and ui.reaper.MB(question, title, 4) == 6 then
		ui.commit("TCM Delete", function()
			for _, id in ipairs(ids) do
				ui.host.delete_cue(id)
				ui.state.selected[id] = nil
			end
		end)
		if ui.state.anchor and not ui.state.selected[ui.state.anchor] then
			ui.state.anchor = nil
		end
	end
end

local function selected_ids(ui, rows)
	local ids = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id and ui.state.selected[row.marker_id] then
			ids[#ids + 1] = row.marker_id
		end
	end
	return ids
end

local function delete_chord(ui)
	if ui.block_shortcuts or ui.row_menu_open then
		return false
	end
	if ui.reaper.ImGui_IsAnyItemActive and ui.reaper.ImGui_IsAnyItemActive(ui.ctx) then
		return false
	end
	if not ui.reaper.ImGui_IsKeyPressed or not ui.reaper.ImGui_Key_Backspace then
		return false
	end
	if ui.reaper.ImGui_IsWindowFocused then
		local flags = ui.reaper.ImGui_FocusedFlags_RootAndChildWindows and ui.reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not ui.reaper.ImGui_IsWindowFocused(ui.ctx, flags) then
			return false
		end
	end
	if not ui.input.key(ui, ui.reaper.ImGui_Mod_Ctrl) and not ui.input.key(ui, ui.reaper.ImGui_Mod_Super) then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Backspace(), false)
end

local function select_chord(ui)
	if ui.block_shortcuts or ui.row_menu_open then
		return false
	end
	if ui.reaper.ImGui_IsAnyItemActive and ui.reaper.ImGui_IsAnyItemActive(ui.ctx) then
		return false
	end
	if not ui.reaper.ImGui_IsKeyPressed or not ui.reaper.ImGui_Key_A then
		return false
	end
	if ui.reaper.ImGui_IsWindowFocused then
		local flags = ui.reaper.ImGui_FocusedFlags_RootAndChildWindows and ui.reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not ui.reaper.ImGui_IsWindowFocused(ui.ctx, flags) then
			return false
		end
	end
	if not ui.input.key(ui, ui.reaper.ImGui_Mod_Ctrl) and not ui.input.key(ui, ui.reaper.ImGui_Mod_Super) then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_A(), false)
end

local function escape_chord(ui)
	if ui.block_shortcuts or ui.row_menu_open then
		return false
	end
	if ui.reaper.ImGui_IsAnyItemActive and ui.reaper.ImGui_IsAnyItemActive(ui.ctx) then
		return false
	end
	if not ui.reaper.ImGui_IsKeyPressed or not ui.reaper.ImGui_Key_Escape then
		return false
	end
	if ui.reaper.ImGui_IsWindowFocused then
		local flags = ui.reaper.ImGui_FocusedFlags_RootAndChildWindows and ui.reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not ui.reaper.ImGui_IsWindowFocused(ui.ctx, flags) then
			return false
		end
	end
	if window_state.selection_count(ui.state) < 1 then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Escape(), false)
end

local function row_menu_body(ui, all_rows)
	local ids = ui.view.menu_targets(ui.state.menu_rows or all_rows, ui.state.selected, ui.state.menu_id)
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Add above", "", false) then
		local time = ui.view.insert_time(ui.state.menu_rows or all_rows, ui.state.menu_id, "above")
		local created = ui.commit("TCM New cue", function()
			return ui.host.insert_cue_at(ui.state.menu_id, time)
		end)
		if created == false then
			ui.state.notice = "The marker write failed."
		end
	end
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Add below", "", false) then
		local time = ui.view.insert_time(ui.state.menu_rows or all_rows, ui.state.menu_id, "below")
		local created = ui.commit("TCM New cue", function()
			return ui.host.insert_cue_at(ui.state.menu_id, time)
		end)
		if created == false then
			ui.state.notice = "The marker write failed."
		end
	end
	if ui.reaper.ImGui_Separator then
		ui.reaper.ImGui_Separator(ui.ctx)
	end
	local menu_row = nil
	for _, row in ipairs(all_rows or {}) do
		if row.marker_id == ui.state.menu_id then
			menu_row = row
		end
	end
	if menu_row and menu_row.link == "missing" then
		if ui.reaper.ImGui_MenuItem(ui.ctx, "Re-create marker", "", false) then
			local id = ui.host.relink_cue(ui.state.menu_id)
			if not id then
				ui.state.notice = "The marker write failed."
			else
				ui.state.notice = nil
			end
		end
	end
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Delete", "", false) then
		confirm_delete(ui, ids)
	end
	if ui.reaper.ImGui_Separator then
		ui.reaper.ImGui_Separator(ui.ctx)
	end
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Color", "", false) then
		local old = 0
		for _, row in ipairs(all_rows or {}) do
			if row.marker_id == ui.state.menu_id then
				old = row.cue_color or 0
			end
		end
		ui.state.color_ids = ids
		ui.state.color_old = old
		ui.state.color_pending = true
		ui.color_new = nil
		ui.color_wheel = nil
	end
end

local function color_swatch(ui, native)
	local size = 18
	if ui.reaper.ImGui_GetFrameHeight then
		size = ui.reaper.ImGui_GetFrameHeight(ui.ctx)
	end
	ui.reaper.ImGui_Dummy(ui.ctx, size, size)
	if not ui.reaper.ImGui_GetItemRectMin or not ui.reaper.ImGui_GetWindowDrawList then
		return
	end
	local x1, y1 = ui.reaper.ImGui_GetItemRectMin(ui.ctx)
	local x2, y2 = ui.reaper.ImGui_GetItemRectMax(ui.ctx)
	local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
	if native ~= 0 and ui.reaper.ImGui_DrawList_AddRectFilled then
		ui.reaper.ImGui_DrawList_AddRectFilled(draw, x1, y1, x2, y2, ui.theme.color(ui, native))
	elseif ui.reaper.ImGui_DrawList_AddRect then
		ui.reaper.ImGui_DrawList_AddRect(draw, x1, y1, x2, y2, ui.roles.border or ui.roles.muted or 0xFFFFFF66)
	end
end

local function write_cue_colors(ui, native)
	ui.host.begin_batch()
	for _, id in ipairs(ui.state.color_ids or {}) do
		ui.host.set_cue_color(id, native)
	end
	ui.host.end_batch()
end

local function color_modal(ui)
	local old = ui.state.color_old or 0
	local fresh = ui.color_new
	if fresh == nil then
		fresh = old
	end
	ui.reaper.ImGui_Text(ui.ctx, "Old")
	ui.reaper.ImGui_SameLine(ui.ctx)
	color_swatch(ui, old)
	ui.reaper.ImGui_SameLine(ui.ctx)
	ui.reaper.ImGui_Text(ui.ctx, "New")
	ui.reaper.ImGui_SameLine(ui.ctx)
	color_swatch(ui, fresh)
	local wheel = ui.color_wheel
	if wheel == nil then
		wheel = old ~= 0 and old or 0
	end
	local picker_flags = ui.theme.picker_flags(ui, { "NoLabel" })
	local changed, picked = ui.reaper.ImGui_ColorPicker3(ui.ctx, "##cue-color", ui.edit_color(wheel ~= 0 and wheel or 0), picker_flags)
	if changed then
		local native = ui.native_from_imgui(picked)
		ui.color_wheel = native
		ui.color_new = native
		begin_color_undo(ui, "cue-color")
		write_cue_colors(ui, native)
	end
	if ui.reaper.ImGui_Button(ui.ctx, "Clear") then
		end_color_undo(ui)
		ui.color_new = 0
		ui.commit("TCM Color", function()
			for _, id in ipairs(ui.state.color_ids or {}) do
				ui.host.set_cue_color(id, 0)
			end
		end)
	end
end

local function color_frame(ui)
	ui.color_modal_open = false
	if ui.state.edits_allowed and ui.state.color_pending then
		ui.reaper.ImGui_OpenPopup(ui.ctx, "cue-color")
		ui.state.color_pending = nil
	end
	if ui.state.edits_allowed and ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "cue-color")) then
		ui.color_modal_open = true
		color_modal(ui)
		ui.reaper.ImGui_EndPopup(ui.ctx)
	end
	if not ui.color_modal_open and ui.color_undo == "cue-color" then
		end_color_undo(ui)
	end
end


return {
	row_menu_body = row_menu_body,
	delete_chord = delete_chord,
	select_chord = select_chord,
	escape_chord = escape_chord,
	confirm_delete = confirm_delete,
	selected_ids = selected_ids,
	end_color_undo = end_color_undo,
	begin_color_undo = begin_color_undo,
	row = row_menu_body,
	color_frame = color_frame,
	end_color = end_color_undo,
	begin_color = begin_color_undo,
}
