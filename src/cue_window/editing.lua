-- Cell editing, flush, and the text shown before a field is open.
-- Edit buffers live on ui. This module keeps no state of its own.

local window_state = require("cue_window.state")

local TIME_FORM = "Time uses a number of seconds or hours:minutes:seconds:frames."
local DELTA_FORM = "Delta uses a number of seconds or hours:minutes:seconds:frames."

local take_number

local closures = 0

local function closure_count()
	return closures
end

local function field_keys(id_text)
	return {
		id_text .. "cue_number",
		id_text .. "cue_name",
		id_text .. "fade",
		id_text .. "delay",
	}
end

local function needs_fields(ui, id_text)
	for _, key in ipairs(field_keys(id_text)) do
		if ui.edit_field[key] then
			return true
		end
	end
	return false
end

local function needs_clocks(ui, id_text)
	return ui.edit_field[id_text .. "time"] or ui.edit_field[id_text .. "delta"]
end

local function ids_for(ui, scope, marker_id)
	local cached = ui.frame_targets
	if cached and ui.state.selected[marker_id] then
		return cached
	end
	return window_state.target_ids(ui.state, scope.all_rows, marker_id)
end

local function selected_cues(ui, scope, marker_id)
	local ids = ids_for(ui, scope, marker_id)
	if #ids < 2 then
		return nil
	end
	local wanted = {}
	for _, id in ipairs(ids) do
		wanted[id] = true
	end
	local chosen = {}
	for _, cue in ipairs(scope.cue_rows or {}) do
		if cue.marker_id and wanted[cue.marker_id] then
			chosen[#chosen + 1] = cue
		end
	end
	return chosen
end

local function install_clocks(ui, row, scope, marker_id, id_text)
	ui.field_apply[id_text .. "time"] = function(text)
		local time = ui.view.parse_clock(text, scope.rate)
		if not time then
			return nil, TIME_FORM
		end
		local moved
		ui.commit("TCM Time", function()
			moved = ui.host.apply_cue_time(marker_id, time)
		end)
		if window_state.note_unlinked(ui.state, moved) then
			return nil, ui.state.notice
		end
		return true
	end
	ui.field_apply[id_text .. "delta"] = function(text)
		local moved = ui.view.time_from_delta(scope.all_rows, marker_id, text, ui.state.delta_mode, scope.rate)
		if not moved then
			return nil, DELTA_FORM
		end
		local applied
		ui.commit("TCM Time", function()
			applied = ui.host.apply_cue_time(marker_id, moved)
		end)
		if window_state.note_unlinked(ui.state, applied) then
			return nil, ui.state.notice
		end
		return true
	end
end

local function install_fields(ui, row, scope, marker_id, id_text)
	closures = closures + 4
	ui.field_apply[id_text .. "cue_number"] = function(cue_text)
		local chosen = selected_cues(ui, scope, marker_id)
		if chosen then
			ui.commit("TCM Number", function()
				ui.host.number_cues(chosen, cue_text)
			end)
			return true
		end
		local cue_number = take_number(ui, id_text .. "cue_number", cue_text, 3, row.cue_number)
		if cue_number == nil then
			return true
		end
		local edited
		ui.commit("TCM Cue", function()
			edited = ui.host.apply_cue_fields(marker_id, { cue_number = cue_number })
		end)
		if window_state.note_unlinked(ui.state, edited) then
			return false
		end
		return edited ~= nil and edited.accepted == true
	end
	ui.field_apply[id_text .. "cue_name"] = function(name_text)
		local chosen = selected_cues(ui, scope, marker_id)
		if chosen then
			ui.commit("TCM Rename", function()
				ui.host.rename_cues(chosen, name_text, "")
			end)
			return true
		end
		local edited
		ui.commit("TCM Cue", function()
			edited = ui.host.apply_cue_fields(marker_id, { cue_name = name_text })
		end)
		if window_state.note_unlinked(ui.state, edited) then
			return false
		end
		return edited ~= nil and edited.accepted == true
	end
	ui.field_apply[id_text .. "fade"] = function(text)
		local fade_number = take_number(ui, id_text .. "fade", text, 2, row.fade)
		if fade_number == nil then
			return true
		end
		window_state.apply_patch(ui.state, scope.all_rows, marker_id, { fade = fade_number }, ui.commit, ui.host)
		return true
	end
	ui.field_apply[id_text .. "delay"] = function(text)
		local delay_number = take_number(ui, id_text .. "delay", text, 2, row.delay)
		if delay_number == nil then
			return true
		end
		window_state.apply_patch(ui.state, scope.all_rows, marker_id, { delay = delay_number }, ui.commit, ui.host)
		return true
	end
end

local function install(ui, row, scope, marker_id, id_text)
	if needs_clocks(ui, id_text) then
		install_clocks(ui, row, scope, marker_id, id_text)
	end
	if needs_fields(ui, id_text) then
		install_fields(ui, row, scope, marker_id, id_text)
	end
end

local watch
local show_text
local opens_on_click
local function cell(ui, marker_id, key, value, width, kind)
	local token = tostring(marker_id) .. key
	local was_active = ui.active[token] == true
	if not ui.edit_session[token] then
		ui.buffers[token] = value or ""
		ui.opened_with[token] = value or ""
		ui.edit_session[token] = true
	end
	ui.reaper.ImGui_SetNextItemWidth(ui.ctx, width)
	local previous = ui.buffers[token]
	local changed, new_value = ui.reaper.ImGui_InputText(ui.ctx, "##" .. token, previous)
	local now_active = ui.reaper.ImGui_IsItemActive(ui.ctx)
	if ui.reaper.ImGui_IsItemFocused and ui.reaper.ImGui_IsItemFocused(ui.ctx) then
		now_active = true
	end
	ui.active[token] = now_active
	if changed then
		if kind then
			ui.buffers[token] = ui.editor.accept_edit(previous, new_value, kind)
		else
			ui.buffers[token] = new_value
		end
		ui.edits.changed(token, ui.buffers[token])
	end
	local text = ui.buffers[token]
	if now_active and ui.input.enter(ui) then
		ui.buffers[token .. "#sent"] = text
		ui.active[token] = false
		return true, text
	end
	if was_active and not now_active then
		if ui.buffers[token .. "#sent"] == text then
			ui.buffers[token .. "#sent"] = nil
			return false, text
		end
		ui.buffers[token .. "#sent"] = nil
		return ui.view.edit_changed(ui.opened_with[token], text), text
	end
	return false, text
end

local function draw_highlight(ui, text, hit)
	local before = text:sub(1, hit.start - 1)
	local match = text:sub(hit.start, hit.start + hit.length - 1)
	local after = text:sub(hit.start + hit.length)
	local clicked = false
	if before ~= "" then
		ui.reaper.ImGui_Text(ui.ctx, before)
		clicked = ui.reaper.ImGui_IsItemClicked(ui.ctx)
		ui.reaper.ImGui_SameLine(ui.ctx, 0, 0)
	end
	if ui.roles.selection and ui.reaper.ImGui_TextColored then
		ui.reaper.ImGui_TextColored(ui.ctx, ui.roles.selection, match)
	else
		ui.reaper.ImGui_Text(ui.ctx, match)
	end
	clicked = clicked or ui.reaper.ImGui_IsItemClicked(ui.ctx)
	if after ~= "" then
		ui.reaper.ImGui_SameLine(ui.ctx, 0, 0)
		ui.reaper.ImGui_Text(ui.ctx, after)
		clicked = clicked or ui.reaper.ImGui_IsItemClicked(ui.ctx)
	end
	return clicked
end

local function field_cell(ui, marker_id, key, value, hit, kind, token)
	token = token or (tostring(marker_id) .. key)
	if not ui.edit_field[token] then
		show_text(ui, marker_id, value or "", token)
		watch(ui, marker_id, token)
		return false, value
	end
	if ui.field_apply[token] then
		ui.edits.open(token, value or "", ui.field_apply[token])
	end
	if ui.edit_field[token] == "focus" and ui.reaper.ImGui_SetKeyboardFocusHere then
		ui.reaper.ImGui_SetKeyboardFocusHere(ui.ctx)
	end
	local changed, text = cell(ui, marker_id, key, value, -1, kind)
	if ui.edit_field[token] == "focus" then
		ui.active[token] = true
	end
	watch(ui, marker_id, token)
	if ui.active[token] then
		ui.edit_field[token] = true
	elseif ui.edit_field[token] == true and ui.state.edits_allowed then
		ui.edit_field[token] = nil
		ui.edit_session[token] = nil
	end
	return changed, text
end

function take_number(ui, token, text, places, stored)
	if tostring(text or ""):match("^%s*$") then
		ui.buffers[token] = ""
		return ""
	end
	local number = ui.editor.canonical_number(text, places)
	if not number then
		ui.buffers[token] = stored or ""
		return nil
	end
	ui.buffers[token] = number
	return number
end

local function flush_one(ui, token)
	local text = ui.buffers[token]
	if text == nil or not ui.edits.changed(token, text) then
		ui.edits.clear(token)
		ui.field_apply[token] = nil
		ui.edit_field[token] = nil
		ui.edit_session[token] = nil
		return true
	end
	local _, applied, message = ui.edits.take(token)
	if not applied then
		ui.state.notice = message
		ui.edit_field[token] = true
		ui.edit_session[token] = true
		return false
	end
	ui.field_apply[token] = nil
	ui.edit_field[token] = nil
	ui.edit_session[token] = nil
	ui.state.notice = nil
	return true
end

local function flush_bound(ui)
	local tokens = {}
	for token in pairs(ui.edit_field) do
		tokens[#tokens + 1] = token
	end
	ui.host.permit_flush(true)
	local kept = false
	for _, token in ipairs(tokens) do
		if not flush_one(ui, token) then
			kept = true
		end
	end
	ui.host.permit_flush(false)
	return not kept
end

local function settle_edits(ui)
	if not ui.close_edits then
		return
	end
	local token = ui.open_edit
	local tokens = {}
	for key in pairs(ui.edit_field) do
		if key ~= token then
			tokens[#tokens + 1] = key
		end
	end
	ui.host.permit_flush(true)
	for _, key in ipairs(tokens) do
		flush_one(ui, key)
	end
	ui.host.permit_flush(false)
	if token then
		ui.edit_field[token] = "focus"
	end
	ui.close_edits = false
	ui.open_edit = nil
end

function watch(ui, marker_id, edit_token)
	if not marker_id or not ui.reaper.ImGui_IsItemClicked then
		return
	end
	local clicked = ui.reaper.ImGui_IsItemClicked(ui.ctx, 0)
	local double_click = ui.reaper.ImGui_IsMouseDoubleClicked and ui.reaper.ImGui_IsMouseDoubleClicked(ui.ctx, 0)
	if not clicked and double_click and ui.reaper.ImGui_IsItemHovered and ui.reaper.ImGui_IsItemHovered(ui.ctx) then
		clicked = true
	end
	if clicked and not (edit_token and ui.active[edit_token]) then
		local was = ui.state.selected[marker_id] == true
		local gesture = ui.input.click(ui)
		if ui.state.jump then
			for _, row in ipairs(ui.state.active_rows or {}) do
				if row.marker_id == marker_id then
					ui.host.jump_to(tonumber(row.time) or 0)
					break
				end
			end
		end
		if not (gesture == "click" and was) then
			ui.state.selected, ui.state.anchor = ui.view.apply_click(ui.state.active_rows, ui.state.selected, ui.state.anchor, marker_id, gesture)
		end
		ui.close_edits = true
		ui.open_edit = nil
		if ui.state.edits_allowed and edit_token and opens_on_click(gesture, was, double_click) then
			ui.state.anchor = marker_id
			if tostring(edit_token):sub(-7) == "command" then
				ui.state.command_open = marker_id
				ui.reaper.ImGui_OpenPopup(ui.ctx, "cmd-" .. marker_id)
			else
				ui.open_edit = edit_token
			end
		end
	end
	local right = ui.reaper.ImGui_MouseButton_Right and ui.reaper.ImGui_MouseButton_Right() or 1
	if ui.state.edits_allowed and ui.reaper.ImGui_IsItemClicked(ui.ctx, right) then
		ui.state.menu_pending = marker_id
		ui.state.menu_pending_rows = ui.state.active_rows
	end
end

function prune(ui, rows)
	local live = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= nil then
			live[tostring(row.marker_id)] = true
		end
	end
	for _, store in ipairs({ ui.buffers, ui.opened_with, ui.active, ui.edit_field, ui.edit_session, ui.field_apply }) do
		for key in pairs(store) do
			local id = tostring(key):match("^(-?%d+)")
			if id and not live[id] then
				store[key] = nil
			end
		end
	end
end

function show_text(ui, marker_id, label, token, keep)
	local shown = ((label ~= nil and label ~= "") and label or " ") .. "###pick" .. token
	local width = ui.reaper.ImGui_GetContentRegionAvail(ui.ctx)
	local height = ui.reaper.ImGui_GetFrameHeight and ui.reaper.ImGui_GetFrameHeight(ui.ctx) or 0
	local marked = ui.state.selected[marker_id] == true and not keep
	if ui.reaper.ImGui_SetNextItemAllowOverlap then
		ui.reaper.ImGui_SetNextItemAllowOverlap(ui.ctx)
	end
	ui.reaper.ImGui_Selectable(ui.ctx, shown, marked, 0, width, height)
end

function opens_on_click(gesture, was_selected, double_click)
	return gesture == "click" and (was_selected == true or double_click == true)
end


return {
	cell = cell,
	field_cell = field_cell,
	take_number = take_number,
	flush_one = flush_one,
	flush_bound = flush_bound,
	settle = settle_edits,
	watch = watch,
	prune = prune,
	show_text = show_text,
	draw_highlight = draw_highlight,
	opens_on_click = opens_on_click,
	install = install,
	install_fields = install_fields,
	install_clocks = install_clocks,
	needs_fields = needs_fields,
	needs_clocks = needs_clocks,
	ids_for = ids_for,
	closure_count = closure_count,
	TIME_FORM = TIME_FORM,
	DELTA_FORM = DELTA_FORM,
}
