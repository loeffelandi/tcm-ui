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
	local current = 0
	for _, row in ipairs(all_rows or {}) do
		if row.marker_id == ui.state.menu_id then
			current = row.cue_color or 0
		end
	end
	local picker_flags = ui.theme.picker_flags(ui, { "NoLabel" })
	local grip = 8
	if ui.reaper.ImGui_GetFrameHeight then
		grip = math.floor(ui.reaper.ImGui_GetFrameHeight(ui.ctx) * 0.5)
	end
	ui.reaper.ImGui_Dummy(ui.ctx, 1, grip)
	local changed, picked = ui.reaper.ImGui_ColorPicker3(ui.ctx, "##cue-color", ui.edit_color(current ~= 0 and current or 0), picker_flags)
	ui.reaper.ImGui_Dummy(ui.ctx, 1, grip)
	if changed then
		local native = ui.native_from_imgui(picked)
		begin_color_undo(ui, "cue-row")
		ui.host.begin_batch()
		for _, id in ipairs(ids) do
			window_state.note_unlinked(ui.state, ui.host.set_cue_color(id, native))
		end
		ui.host.end_batch()
	end
	if ui.reaper.ImGui_Button(ui.ctx, "Clear") then
		end_color_undo(ui)
		ui.commit("TCM Color", function()
			for _, id in ipairs(ids) do
				window_state.note_unlinked(ui.state, ui.host.set_cue_color(id, 0))
			end
		end)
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
	end_color = end_color_undo,
	begin_color = begin_color_undo,
}
