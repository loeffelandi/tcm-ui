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

local function chord_ready(ui)
	if ui.block_shortcuts or ui.row_menu_open then
		return false
	end
	if ui.reaper.ImGui_IsAnyItemActive and ui.reaper.ImGui_IsAnyItemActive(ui.ctx) then
		return false
	end
	if not ui.reaper.ImGui_IsKeyPressed then
		return false
	end
	if ui.reaper.ImGui_IsWindowFocused then
		local flags = ui.reaper.ImGui_FocusedFlags_RootAndChildWindows and ui.reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not ui.reaper.ImGui_IsWindowFocused(ui.ctx, flags) then
			return false
		end
	end
	return true
end

local function command_modifier(ui)
	return ui.input.key(ui, ui.reaper.ImGui_Mod_Ctrl) or ui.input.key(ui, ui.reaper.ImGui_Mod_Super)
end

local function delete_chord(ui)
	if not chord_ready(ui) or not ui.reaper.ImGui_Key_Backspace or not command_modifier(ui) then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Backspace(), false)
end

local function select_chord(ui)
	if not chord_ready(ui) or not ui.reaper.ImGui_Key_A or not command_modifier(ui) then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_A(), false)
end

local function escape_chord(ui)
	if not chord_ready(ui) or not ui.reaper.ImGui_Key_Escape then
		return false
	end
	if window_state.selection_count(ui.state) < 1 then
		return false
	end
	return ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Escape(), false)
end

local function row_menu_body(ui, all_rows)
	local ids = ui.view.menu_targets(ui.list_rows or all_rows, ui.state.selected, ui.state.menu_id)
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
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Move exec", "", false) then
		local copy = {}
		for index, id in ipairs(ids or {}) do
			copy[index] = id
		end
		ui.state.move = { ids = copy, pending = "Move##tcm", locked = false }
	end
	if ui.reaper.ImGui_MenuItem(ui.ctx, "Move track", "", false) and menu_row and (menu_row.folder or "") ~= "" then
		local copy = {}
		for index, id in ipairs(ids or {}) do
			copy[index] = id
		end
		ui.state.move = {
			ids = copy,
			pending = "Move##tcm",
			locked = true,
			executor = menu_row.folder,
			track = "",
		}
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

local function close_popup(ui)
	if ui.reaper.ImGui_CloseCurrentPopup then
		ui.reaper.ImGui_CloseCurrentPopup(ui.ctx)
	end
end

local function finish_move(ui, request)
	local result = ui.host.move_cues(request)
	if result and result.accepted == false then
		if result.message then
			ui.state.notice = result.message
		end
		return
	end
	ui.state.notice = nil
	ui.state.move = nil
	close_popup(ui)
end

local function move_exec_column(ui, move, names)
	for _, name in ipairs(names) do
		local chosen = move.executor == name
		if ui.reaper.ImGui_RadioButton(ui.ctx, name .. "##move-exec", chosen) and not chosen then
			move.executor = name
			move.track = ""
			move.creating = false
			move.name_text = ""
			move.color = nil
		end
	end
end

local function move_track_column(ui, move, choices)
	for index, choice in ipairs(choices) do
		local chosen = not move.creating and move.track == choice.track
		local label = choice.label .. "##move-track" .. index
		if ui.reaper.ImGui_RadioButton(ui.ctx, label, chosen) and not chosen then
			move.creating = false
			move.track = choice.track
		end
	end
	if ui.reaper.ImGui_RadioButton(ui.ctx, "New track##move-track", move.creating == true) and not move.creating then
		move.creating = true
	end
end

local function scroll_column(ui, id, body)
	if not ui.reaper.ImGui_BeginChild then
		body()
		return
	end
	if ui.reaper.ImGui_BeginChild(ui.ctx, id, 0, 180) then
		body()
		ui.reaper.ImGui_EndChild(ui.ctx)
	end
end

local function keep_executor(move, names)
	for _, name in ipairs(names) do
		if name == move.executor then
			return name
		end
	end
	move.executor = names[1]
	move.track = ""
	move.creating = false
	return names[1]
end

local function move_fields(ui, move)
	if ui.reaper.ImGui_AlignTextToFramePadding then
		ui.reaper.ImGui_AlignTextToFramePadding(ui.ctx)
	end
	ui.reaper.ImGui_Text(ui.ctx, "Name")
	ui.reaper.ImGui_SameLine(ui.ctx)
	if ui.reaper.ImGui_SetNextItemWidth then
		ui.reaper.ImGui_SetNextItemWidth(ui.ctx, 240)
	end
	local _, text = ui.reaper.ImGui_InputText(ui.ctx, "##move-name", move.name_text or "")
	move.name_text = text
	if ui.reaper.ImGui_AlignTextToFramePadding then
		ui.reaper.ImGui_AlignTextToFramePadding(ui.ctx)
	end
	ui.reaper.ImGui_Text(ui.ctx, "Color")
	ui.reaper.ImGui_SameLine(ui.ctx)
	local flags = ui.reaper.ImGui_ColorEditFlags_NoInputs and ui.reaper.ImGui_ColorEditFlags_NoInputs() or 0
	local shown = move.color or 0
	local changed, picked = ui.reaper.ImGui_ColorEdit3(ui.ctx, "##move-color", ui.edit_color(shown ~= 0 and shown or 0), flags)
	if changed then
		move.color = ui.native_from_imgui(picked)
	end
end

local function action_buttons(ui, confirm_label)
	local gap = 8
	local cancel_w, confirm_w = 72, 72
	if ui.reaper.ImGui_CalcTextSize then
		local cancel_text = ui.reaper.ImGui_CalcTextSize(ui.ctx, "Cancel")
		local confirm_text = ui.reaper.ImGui_CalcTextSize(ui.ctx, confirm_label)
		if type(cancel_text) == "number" then
			cancel_w = cancel_text + 16
		end
		if type(confirm_text) == "number" then
			confirm_w = confirm_text + 16
		end
	end
	if ui.reaper.ImGui_GetContentRegionAvail and ui.reaper.ImGui_GetCursorPosX and ui.reaper.ImGui_SetCursorPosX then
		local avail = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
		local x = ui.reaper.ImGui_GetCursorPosX(ui.ctx)
		if type(avail) == "number" and type(x) == "number" then
			local spare = avail - cancel_w - gap - confirm_w
			if spare > 0 then
				ui.reaper.ImGui_SetCursorPosX(ui.ctx, x + spare)
			end
		end
	end
	local cancel = ui.reaper.ImGui_Button(ui.ctx, "Cancel")
	ui.reaper.ImGui_SameLine(ui.ctx, 0, gap)
	local confirm = ui.reaper.ImGui_Button(ui.ctx, confirm_label)
	return cancel, confirm
end

local function confirm_move(ui, move)
	if move.creating then
		finish_move(ui, {
			targets = move.ids,
			executor = move.executor,
			create = { name = move.name_text or "", color = move.color or 0 },
		})
		return
	end
	finish_move(ui, {
		targets = move.ids,
		executor = move.executor,
		track = move.track or "",
	})
end

local function move_modal(ui, move)
	if not ui.reaper.ImGui_BeginPopupModal then
		ui.state.move = nil
		return
	end
	local flags = 0
	if ui.reaper.ImGui_WindowFlags_AlwaysAutoResize then
		flags = ui.reaper.ImGui_WindowFlags_AlwaysAutoResize()
	end
	if ui.reaper.ImGui_SetNextWindowSize and ui.reaper.ImGui_Cond_Always then
		ui.reaper.ImGui_SetNextWindowSize(ui.ctx, 480, 0, ui.reaper.ImGui_Cond_Always())
	end
	local visible, still_open = ui.reaper.ImGui_BeginPopupModal(ui.ctx, "Move##tcm", true, flags)
	if not ui.mark_popup(visible) then
		if move.opened then
			ui.state.move = nil
		end
		return
	end
	move.opened = true
	if still_open == false then
		ui.state.move = nil
		ui.state.notice = nil
		close_popup(ui)
		ui.reaper.ImGui_EndPopup(ui.ctx)
		return
	end
	local count = #(move.ids or {})
	local caption = count == 1 and "1 cue" or (tostring(count) .. " cues")
	ui.reaper.ImGui_Text(ui.ctx, caption)
	local names = {}
	if not move.locked and ui.host.executor_names then
		names = ui.host.executor_names() or {}
	end
	if not move.locked and #names == 0 then
		ui.reaper.ImGui_Text(ui.ctx, "No executor in this project")
	else
		if not move.locked then
			keep_executor(move, names)
		end
		local choices = nil
		if move.locked then
			choices = ui.host.move_tracks(move.executor)
		end
		local columns = move.locked and 1 or 2
		local sizing = 0
		for _, name in ipairs({ "ImGui_TableFlags_SizingStretchSame", "ImGui_TableFlags_BordersInnerV" }) do
			if ui.reaper[name] then
				sizing = sizing | ui.reaper[name]()
			end
		end
		if choices ~= nil or not move.locked then
			if ui.reaper.ImGui_BeginTable and ui.reaper.ImGui_BeginTable(ui.ctx, "move-columns", columns, sizing) then
				if not move.locked then
					ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Executor", 0)
				end
				ui.reaper.ImGui_TableSetupColumn(ui.ctx, "Track", 0)
				ui.reaper.ImGui_TableHeadersRow(ui.ctx)
				ui.reaper.ImGui_TableNextRow(ui.ctx)
				if not move.locked then
					ui.reaper.ImGui_TableNextColumn(ui.ctx)
					scroll_column(ui, "move-execs", function()
						move_exec_column(ui, move, names)
					end)
					choices = ui.host.move_tracks(move.executor)
				end
				ui.reaper.ImGui_TableNextColumn(ui.ctx)
				if choices then
					scroll_column(ui, "move-tracks", function()
						move_track_column(ui, move, choices)
					end)
				end
				ui.reaper.ImGui_EndTable(ui.ctx)
			elseif not move.locked then
				choices = ui.host.move_tracks(move.executor)
			end
		end
		if not choices then
			ui.state.notice = "The executor is gone."
			ui.state.move = nil
			close_popup(ui)
			ui.reaper.ImGui_EndPopup(ui.ctx)
			return
		end
		if move.creating then
			if ui.reaper.ImGui_Separator then
				ui.reaper.ImGui_Separator(ui.ctx)
			end
			move_fields(ui, move)
		end
	end
	if ui.state.notice and ui.state.notice ~= "" then
		ui.reaper.ImGui_Text(ui.ctx, ui.state.notice)
	end
	if ui.reaper.ImGui_Separator then
		ui.reaper.ImGui_Separator(ui.ctx)
	end
	local confirm_label = move.creating and "Create" or "Move"
	local cancel, confirm = false, false
	if move.locked or #names > 0 then
		cancel, confirm = action_buttons(ui, confirm_label)
	elseif ui.reaper.ImGui_Button(ui.ctx, "Cancel") then
		cancel = true
	end
	if cancel then
		ui.state.move = nil
		ui.state.notice = nil
		close_popup(ui)
	elseif confirm and ui.state.move then
		confirm_move(ui, move)
	end
	ui.reaper.ImGui_EndPopup(ui.ctx)
end

local function move_frame(ui)
	local move = ui.state.move
	if not move or not ui.state.edits_allowed then
		ui.state.move = nil
		return
	end
	if move.queued and move.queued == move.pending then
		ui.reaper.ImGui_OpenPopup(ui.ctx, move.pending)
		move.open = move.pending
		move.pending = nil
		move.queued = nil
	end
	if ui.state.move and ui.state.move.open == "Move##tcm" then
		move_modal(ui, ui.state.move)
	end
	local queued = ui.state.move
	if queued and queued.pending then
		queued.queued = queued.pending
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
	move_frame = move_frame,
	end_color = end_color_undo,
	begin_color = begin_color_undo,
}
