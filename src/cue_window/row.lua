-- One cue row: time, delta, cue, name, command, fade, and delay.
-- The table owns the columns and the clipper.

local editing = require("cue_window.editing")
local executor = require("cue_window.executor")
local window_state = require("cue_window.state")

local commands = { "", "Go", "Goto", "Top", "On", "Off", "Kill" }

local function next_cell(ui, row, column, played)
	ui.reaper.ImGui_TableNextColumn(ui.ctx)
	if played and (column == "Time" or column == "Delta") and ui.roles.play and ui.reaper.ImGui_TableSetBgColor and ui.reaper.ImGui_TableBgTarget_CellBg then
		ui.reaper.ImGui_TableSetBgColor(ui.ctx, ui.reaper.ImGui_TableBgTarget_CellBg(), ui.roles.play)
	elseif ui.view.row_tint(column, row.cue_color) and ui.reaper.ImGui_TableSetBgColor and ui.reaper.ImGui_TableBgTarget_CellBg then
		ui.reaper.ImGui_TableSetBgColor(ui.ctx, ui.reaper.ImGui_TableBgTarget_CellBg(), ui.theme.color(ui, row.cue_color))
	end
end

local function draw(ui, row, scope)
	local marker_id = row.marker_id
	if marker_id then
		local id_text = row.id_text
		if id_text == nil or id_text == "" then
			id_text = tostring(marker_id)
			row.id_text = id_text
		end
		local tokens = row.tokens
		if not tokens or tokens.prefix ~= id_text then
			tokens = {
				prefix = id_text,
				time = id_text .. "time",
				delta = id_text .. "delta",
				cue_number = id_text .. "cue_number",
				cue_name = id_text .. "cue_name",
				command = id_text .. "command",
				fade = id_text .. "fade",
				delay = id_text .. "delay",
			}
			row.tokens = tokens
		end
		editing.install(ui, row, scope, marker_id, id_text)
		if ui.reaper.ImGui_PushID then
			ui.reaper.ImGui_PushID(ui.ctx, id_text)
		end
		ui.reaper.ImGui_TableNextRow(ui.ctx)
		local playhead = ui.roles.playhead or ui.roles.marked
		if ui.state.selected[marker_id] and ui.roles.selection and ui.reaper.ImGui_TableSetBgColor and ui.reaper.ImGui_TableBgTarget_RowBg0 then
			ui.reaper.ImGui_TableSetBgColor(ui.ctx, ui.reaper.ImGui_TableBgTarget_RowBg0(), ui.roles.selection, -1)
		end
		local past = ui.state.live and marker_id ~= scope.marked and (tonumber(row.time) or 0) < (scope.position or 0)
		local past_tint = past and ui.roles.muted and ui.reaper.ImGui_Col_Text
		if past_tint then
			ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_Text(), ui.roles.muted)
		end
		local played = marker_id == scope.marked
		ui.reaper.ImGui_TableNextColumn(ui.ctx)
		local jump_tint = played and playhead or nil
		if ui.theme.icon_button(ui, "Jump to cue", "jump", false, false, true, marker_id, jump_tint) then
			ui.host.jump_to(tonumber(row.time) or 0)
		end
		local played_text = played and ui.roles.on_play and ui.reaper.ImGui_Col_Text
		if played_text then
			ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_Text(), ui.roles.on_play)
		end
		next_cell(ui, row, "Time", played)
		local time_token = tokens.time
		local state_count = ui.host.project_state and ui.host.project_state() or 0
		local time_label = ui.view.display_time(row, scope.rate, state_count)
		local remaining = ui.view.fade_remaining(row, scope.position, ui.state.live)
		if ui.edit_field[time_token] then
			if ui.edit_field[time_token] == "focus" and ui.reaper.ImGui_SetKeyboardFocusHere then
				ui.reaper.ImGui_SetKeyboardFocusHere(ui.ctx)
			end
			ui.edits.open(time_token, time_label, ui.field_apply[time_token])
			local time_changed, time_text = editing.cell(ui, marker_id, "time", time_label, -1)
			if ui.edit_field[time_token] == "focus" then
				ui.active[time_token] = true
			end
			if ui.active[time_token] then
				ui.edit_field[time_token] = true
			elseif ui.edit_field[time_token] == true and ui.state.edits_allowed then
				ui.edit_field[time_token] = nil
				ui.edit_session[time_token] = nil
			end
			if time_changed and ui.state.edits_allowed then
				ui.edits.changed(time_token, time_text)
				local _, applied, message = ui.edits.take(time_token)
				if not applied then
					ui.state.notice = message or editing.TIME_FORM
					ui.edit_field[time_token] = true
					ui.edit_session[time_token] = true
					ui.buffers[time_token] = time_text
				else
					ui.state.notice = nil
				end
			end
			editing.watch(ui, marker_id, time_token)
		elseif remaining then
			local label = time_label
			local can_pin = ui.reaper.ImGui_DrawList_AddText and ui.reaper.ImGui_GetItemRectMin and ui.reaper.ImGui_GetWindowDrawList
			local bar = ui.roles.play
			if row.executor_color and row.executor_color ~= 0 then
				bar = ui.theme.color(ui, row.executor_color)
			end
			if bar and ui.reaper.ImGui_Col_PlotHistogram then
				ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_PlotHistogram(), bar)
			end
			ui.reaper.ImGui_ProgressBar(ui.ctx, remaining, -1, 0, can_pin and "" or label)
			if bar and ui.reaper.ImGui_Col_PlotHistogram then
				ui.reaper.ImGui_PopStyleColor(ui.ctx)
			end
			if can_pin then
				local x1, y1 = ui.reaper.ImGui_GetItemRectMin(ui.ctx)
				local pad_x, pad_y = 4, 3
				if ui.reaper.ImGui_GetStyleVar and ui.reaper.ImGui_StyleVar_FramePadding then
					pad_x, pad_y = ui.reaper.ImGui_GetStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_FramePadding())
				end
				local time_ink = played and ui.roles.on_play or ui.roles.text or 0xFFFFFFFF
				ui.reaper.ImGui_DrawList_AddText(ui.reaper.ImGui_GetWindowDrawList(ui.ctx), x1 + pad_x, y1 + pad_y, time_ink, label)
			end
			editing.watch(ui, marker_id, time_token)
		else
			editing.show_text(ui, marker_id, time_label, time_token, played)
			editing.watch(ui, marker_id, time_token)
		end
		next_cell(ui, row, "Delta", played)
		local delta_token = tokens.delta
		local delta_value = ui.view.display_delta(scope.all_rows, marker_id, scope.position, ui.state.live, ui.state.delta_mode, scope.rate, state_count)
		local countdown = ui.view.countdown_fill(scope.all_rows, marker_id, scope.position, ui.state.live)
		if ui.edit_field[delta_token] then
			if ui.edit_field[delta_token] == "focus" and ui.reaper.ImGui_SetKeyboardFocusHere then
				ui.reaper.ImGui_SetKeyboardFocusHere(ui.ctx)
			end
			ui.edits.open(delta_token, delta_value or "", ui.field_apply[delta_token])
			local delta_changed, delta_text = editing.cell(ui, marker_id, "delta", delta_value, -1)
			if ui.edit_field[delta_token] == "focus" then
				ui.active[delta_token] = true
			end
			if ui.active[delta_token] then
				ui.edit_field[delta_token] = true
			elseif ui.edit_field[delta_token] == true and ui.state.edits_allowed then
				ui.edit_field[delta_token] = nil
				ui.edit_session[delta_token] = nil
			end
			if delta_changed and ui.state.edits_allowed then
				ui.edits.changed(delta_token, delta_text)
				local _, applied, message = ui.edits.take(delta_token)
				if not applied then
					ui.state.notice = message or editing.DELTA_FORM
					ui.edit_field[delta_token] = true
					ui.edit_session[delta_token] = true
					ui.buffers[delta_token] = delta_text
				else
					ui.state.notice = nil
				end
			end
			editing.watch(ui, marker_id, delta_token)
		else
			editing.show_text(ui, marker_id, delta_value or "", delta_token, played)
			if countdown and ui.reaper.ImGui_GetItemRectMin and ui.reaper.ImGui_DrawList_AddRectFilled then
				local min_x, min_y = ui.reaper.ImGui_GetItemRectMin(ui.ctx)
				local max_x, max_y = ui.reaper.ImGui_GetItemRectMax(ui.ctx)
				local width = (max_x - min_x) * countdown
				local native = row.track_color
				if not native or native == 0 then
					native = row.executor_color
				end
				local bar = native and native ~= 0 and ui.theme.color(ui, native) or ui.roles.play
				if width > 0 and bar then
					local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
					ui.reaper.ImGui_DrawList_AddRectFilled(draw, max_x - width, min_y, max_x, max_y, bar)
					local pad_x, pad_y = 4, 3
					if ui.reaper.ImGui_GetStyleVar and ui.reaper.ImGui_StyleVar_FramePadding then
						pad_x, pad_y = ui.reaper.ImGui_GetStyleVar(ui.ctx, ui.reaper.ImGui_StyleVar_FramePadding())
					end
					ui.reaper.ImGui_DrawList_AddText(draw, min_x + pad_x, min_y + pad_y, ui.roles.text or 0xFFFFFFFF, delta_value or "")
				end
			end
			editing.watch(ui, marker_id, delta_token)
		end
		if played_text then
			ui.reaper.ImGui_PopStyleColor(ui.ctx)
		end
		if scope.show_track then
			executor.executor_cell(ui, row, scope.track_only)
		end
		next_cell(ui, row, "Cue")
		local cue_token = tokens.cue_number
		local cue_kind = "cue"
		if #editing.ids_for(ui, scope, marker_id) > 1 then
			cue_kind = "syntax"
		end
		local cue_changed, cue_text = editing.field_cell(ui, marker_id, "cue_number", row.cue_number or "", row.hit, cue_kind, cue_token)
		if not ui.edit_field[cue_token] and ui.reaper.ImGui_GetItemRectMin then
			local others = ui.view.duplicate_times(scope.all_rows, marker_id)
			local missing = ui.view.missing_number(row)
			if #others > 0 or missing then
				local _, min_y = ui.reaper.ImGui_GetItemRectMin(ui.ctx)
				local max_x, max_y = ui.reaper.ImGui_GetItemRectMax(ui.ctx)
				ui.theme.paint_icon(ui, "warn", max_x - 16, min_y + 2, ui.theme.icon_idle(ui))
				local over_icon = ui.reaper.ImGui_IsMouseHoveringRect(ui.ctx, max_x - 16, min_y, max_x, max_y)
				if over_icon then
					local tip = #others > 0 and ui.view.duplicate_tip(row.cue_number, others, scope.rate) or ui.view.missing_tip()
					ui.reaper.ImGui_SetTooltip(ui.ctx, tip)
				end
				local icon_click = over_icon and ui.reaper.ImGui_IsMouseClicked and ui.reaper.ImGui_IsMouseClicked(ui.ctx, 0)
				if icon_click and not ui.close_edits then
					local was = ui.state.selected[marker_id] == true
					local gesture = ui.input.click(ui)
					local double_click = ui.reaper.ImGui_IsMouseDoubleClicked and ui.reaper.ImGui_IsMouseDoubleClicked(ui.ctx, 0)
					if not (gesture == "click" and was) then
						ui.state.selected, ui.state.anchor = ui.view.apply_click(ui.state.active_rows, ui.state.selected, ui.state.anchor, marker_id, gesture)
					end
					ui.close_edits = true
					if editing.opens_on_click(gesture, was, double_click) then
						ui.open_edit = tostring(marker_id) .. "cue_number"
					end
				end
			end
		end
		if cue_changed and ui.state.edits_allowed then
			ui.edits.changed(cue_token, cue_text)
			local _, applied, message = ui.edits.take(cue_token)
			if not applied then
				ui.state.notice = message
				ui.edit_field[cue_token] = true
				ui.edit_session[cue_token] = true
			end
		end
		next_cell(ui, row, "Name")
		if row.link == "missing" then
			ui.reaper.ImGui_Text(ui.ctx, "unlinked")
			ui.reaper.ImGui_SameLine(ui.ctx)
		end
		local name_token = tokens.cue_name
		local name_changed, name_text = editing.field_cell(ui, marker_id, "cue_name", row.cue_name or "", row.hit, nil, name_token)
		if name_changed and ui.state.edits_allowed then
			ui.edits.changed(name_token, name_text)
			local _, applied, message = ui.edits.take(name_token)
			if not applied then
				ui.state.notice = message
				ui.edit_field[name_token] = true
				ui.edit_session[name_token] = true
			end
		end
		next_cell(ui, row, "Command")
		local command_token = tokens.command
		local preview = row.command ~= "" and row.command or "—"
		editing.show_text(ui, marker_id, preview, command_token)
		editing.watch(ui, marker_id, command_token)
		if ui.state.command_open == marker_id and ui.mark_popup(ui.reaper.ImGui_BeginPopup(ui.ctx, "cmd-" .. marker_id)) then
			for _, choice in ipairs(commands) do
				local label = choice ~= "" and choice or "—"
				if ui.reaper.ImGui_Selectable(ui.ctx, label .. "##" .. choice .. marker_id, choice == (row.command or "")) then
					local ok = window_state.apply_patch(ui.state, scope.all_rows, marker_id, { command = choice }, ui.commit, ui.host)
					if not ok then
						ui.buffers[command_token] = row.command or ""
					end
				end
			end
			ui.reaper.ImGui_EndPopup(ui.ctx)
		elseif ui.state.command_open == marker_id then
			ui.state.command_open = nil
		end
		next_cell(ui, row, "Fade")
		local fade_token = tokens.fade
		local fade_label = ui.view.display_plain(row, "fade", state_count, scope.rate)
		local fade_changed, fade_text = editing.field_cell(ui, marker_id, "fade", fade_label, nil, "duration", fade_token)
		if fade_changed and ui.state.edits_allowed then
			ui.edits.changed(fade_token, fade_text)
			ui.edits.take(fade_token)
		end
		next_cell(ui, row, "Delay")
		local delay_token = tokens.delay
		local delay_label = ui.view.display_plain(row, "delay", state_count, scope.rate)
		local delay_changed, delay_text = editing.field_cell(ui, marker_id, "delay", delay_label, nil, "duration", delay_token)
		if delay_changed and ui.state.edits_allowed then
			ui.edits.changed(delay_token, delay_text)
			ui.edits.take(delay_token)
		end
		if scope.do_scroll and marker_id == scope.scroll_target and ui.reaper.ImGui_SetScrollHereY then
			ui.reaper.ImGui_SetScrollHereY(ui.ctx, 0.25)
			ui.state.scrolled_mark = scope.marked
		end
		if marker_id == scope.marked and playhead and ui.reaper.ImGui_TableGetCellBgRect and ui.reaper.ImGui_DrawList_AddRect then
			local frame_x, frame_y = ui.reaper.ImGui_TableGetCellBgRect(ui.ctx, 0)
			local _, _, frame_right, frame_bottom = ui.reaper.ImGui_TableGetCellBgRect(ui.ctx, scope.columns - 1)
			if ui.reaper.ImGui_GetWindowPos and ui.reaper.ImGui_GetWindowContentRegionMin and ui.reaper.ImGui_GetWindowContentRegionMax then
				local window_x = ui.reaper.ImGui_GetWindowPos(ui.ctx)
				local content_min = ui.reaper.ImGui_GetWindowContentRegionMin(ui.ctx)
				local content_max = ui.reaper.ImGui_GetWindowContentRegionMax(ui.ctx)
				frame_x = window_x + content_min
				frame_right = window_x + content_max
			end
			local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
			ui.reaper.ImGui_DrawList_AddRect(draw, frame_x, frame_y, frame_right, frame_bottom, playhead, 0, 0, 1.5)
		end
		if past_tint then
			ui.reaper.ImGui_PopStyleColor(ui.ctx)
		end
		if ui.reaper.ImGui_PopID then
			ui.reaper.ImGui_PopID(ui.ctx)
		end
	end
end

return {
	draw = draw,
}
