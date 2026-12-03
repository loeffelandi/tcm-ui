-- Cue list. Columns line up with Zeit, Executor, Cue, Name, Befehl, Fade, and Delay.
-- Search, the selected executor, and the layout decide which rows are visible.
-- Befehl is a dropdown. A selection shares command, fade, delay, and rename.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
	source = source:sub(2)
end
source = source:gsub("\\", "/")
local root = dofile((source:match("^(.*)/") or ".") .. "/bootstrap.lua")
if not root then
	reaper.MB("TCM-UI module folder was not found.", "TCM-UI", 0)
	return
end

if not reaper.ImGui_CreateContext then
	reaper.MB("ReaImGui is not installed.", "TCM-UI", 0)
	return
end

local host = require("reaper_host").new()
local undo = require("undo")
local edits = require("edit_session")
local editor = require("cue_editor")
local view = require("cue_list")
local bound_name = "project 0"
if reaper.EnumProjects then
	local project, path = reaper.EnumProjects(0, "")
	if type(project) == "string" and type(path) ~= "string" then
		project, path = path, project
	end
	if type(path) == "string" and path ~= "" then
		bound_name = path:match("([^/\\]+)$") or path
	end
	host.bind_project(project, bound_name)
end
local colors = require("cue_color")
local edit_color = colors.edit_color
local native_from_imgui = colors.native_from_imgui
local frames = require("project_frame_rate")
local chrome = require("theme_chrome")
local guarded
local ctx = reaper.ImGui_CreateContext("TCM-Cues")
local hold_keys = false
local menu_keys = false
local steal_keys = false
local block_shortcuts = false
if reaper.ImGui_SetConfigVar and reaper.ImGui_ConfigVar_NavCaptureKeyboard then
	reaper.ImGui_SetConfigVar(ctx, reaper.ImGui_ConfigVar_NavCaptureKeyboard(), 0)
end

local function keyboard_scope(capture, navigate)
	if reaper.ImGui_GetConfigVar and reaper.ImGui_SetConfigVar and reaper.ImGui_ConfigVar_Flags and reaper.ImGui_ConfigFlags_NavEnableKeyboard then
		local flags = math.floor(reaper.ImGui_GetConfigVar(ctx, reaper.ImGui_ConfigVar_Flags()))
		local nav = reaper.ImGui_ConfigFlags_NavEnableKeyboard()
		if navigate then
			flags = flags | nav
		else
			flags = flags & ~nav
		end
		reaper.ImGui_SetConfigVar(ctx, reaper.ImGui_ConfigVar_Flags(), flags)
	end
	if reaper.ImGui_SetNextFrameWantCaptureKeyboard then
		reaper.ImGui_SetNextFrameWantCaptureKeyboard(ctx, capture and true or false)
	end
end

local function mark_popup(open)
	if open then
		block_shortcuts = true
	end
	return open
end
local ui_font = reaper.ImGui_CreateFont("sans-serif")
if ui_font then
	reaper.ImGui_Attach(ctx, ui_font)
end
local buffers = {}
local opened_with = {}
local active = {}
local edit_field = {}
local edit_session = {}
local field_apply = {}
local notice = nil
local edits_allowed = true
local last_view_key = nil
local TIME_FORM = "Time uses a number of seconds or hours:minutes:seconds:frames."
local DELTA_FORM = "Delta uses a number of seconds or hours:minutes:seconds:frames."
local MISSING_MARKER = "The marker is missing."
local selected = {}
local anchor = nil
local search_text = ""
local filter_executor = false
local filter_track = false
local layout = "liste"
local delta_mode = "prev"
local live = false
local jump = false
local tab_name = nil
local scrolled_mark = nil
local followed_marker = nil
local yielded_mark = nil
local rate_ready = false

local commands = { "", "Go", "Goto", "Top", "On", "Off", "Kill" }
local roles = chrome.colors({})
local color_undo = nil
local cell_menu = nil
local command_open = nil

local function read_theme()
	local map = {}
	if not reaper.GetThemeColor or not reaper.ColorFromNative then
		return chrome.colors(map)
	end
	for _, key in ipairs(chrome.keys) do
		local native = reaper.GetThemeColor(key, 0)
		if type(native) == "number" and native ~= -1 then
			local red, green, blue = reaper.ColorFromNative(native)
			if red ~= nil then
				map[key] = { red, green, blue }
			end
		end
	end
	return chrome.colors(map)
end

local theme_roles
local theme_styles
local theme_probe
local theme_read_at = 0
local color_cache = {}

local function refresh_theme()
	local now = reaper.time_precise and reaper.time_precise() or 0
	local probe = nil
	local key = chrome.keys and chrome.keys[1]
	if key and reaper.GetThemeColor then
		probe = reaper.GetThemeColor(key, 0)
	end
	if theme_roles and probe == theme_probe and (now - theme_read_at) < 2 then
		return
	end
	theme_probe = probe
	theme_read_at = now
	theme_roles = read_theme()
	theme_styles = chrome.style(theme_roles)
	color_cache = {}
end

local function push_theme()
	refresh_theme()
	roles = theme_roles
	local count = 0
	for _, row in ipairs(theme_styles) do
		if reaper[row[1]] then
			reaper.ImGui_PushStyleColor(ctx, reaper[row[1]](), row[2])
			count = count + 1
		end
	end
	return count
end

local table_flag_value
local jump_flag_value

local function table_flags()
	if table_flag_value then
		return table_flag_value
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
		if reaper[name] then
			flag = flag | reaper[name]()
		end
	end
	table_flag_value = flag
	return flag
end

local function jump_flags()
	if jump_flag_value then
		return jump_flag_value
	end
	local flag = 0
	for _, name in ipairs({
		"ImGui_TableColumnFlags_WidthFixed",
		"ImGui_TableColumnFlags_NoResize",
		"ImGui_TableColumnFlags_NoReorder",
	}) do
		if reaper[name] then
			flag = flag | reaper[name]()
		end
	end
	jump_flag_value = flag
	return flag
end

local active_rows
local row_clipper

local function key_mod(mod)
	if not reaper.ImGui_GetKeyMods or not mod then
		return false
	end
	return (reaper.ImGui_GetKeyMods(ctx) & mod()) ~= 0
end

local shortcut_keys

local function main_shortcut_keys()
	if shortcut_keys then
		return shortcut_keys
	end
	shortcut_keys = {}
	local function add(name, vk)
		local fn = reaper[name]
		if fn then
			shortcut_keys[#shortcut_keys + 1] = { fn(), vk }
		end
	end
	add("ImGui_Key_Space", 0x20)
	add("ImGui_Key_Enter", 0x0D)
	add("ImGui_Key_Escape", 0x1B)
	add("ImGui_Key_Tab", 0x09)
	add("ImGui_Key_Backspace", 0x08)
	add("ImGui_Key_Delete", 0x2E)
	add("ImGui_Key_Insert", 0x2D)
	add("ImGui_Key_LeftArrow", 0x25)
	add("ImGui_Key_UpArrow", 0x26)
	add("ImGui_Key_RightArrow", 0x27)
	add("ImGui_Key_DownArrow", 0x28)
	add("ImGui_Key_PageUp", 0x21)
	add("ImGui_Key_PageDown", 0x22)
	add("ImGui_Key_Home", 0x24)
	add("ImGui_Key_End", 0x23)
	add("ImGui_Key_Apostrophe", 0xDE)
	add("ImGui_Key_Comma", 0xBC)
	add("ImGui_Key_Minus", 0xBD)
	add("ImGui_Key_Period", 0xBE)
	add("ImGui_Key_Slash", 0xBF)
	add("ImGui_Key_Semicolon", 0xBA)
	add("ImGui_Key_Equal", 0xBB)
	add("ImGui_Key_LeftBracket", 0xDB)
	add("ImGui_Key_Backslash", 0xDC)
	add("ImGui_Key_RightBracket", 0xDD)
	add("ImGui_Key_GraveAccent", 0xC0)
	add("ImGui_Key_KeypadEnter", 0x0D | 0x8000)
	add("ImGui_Key_KeypadDecimal", 0x6E)
	add("ImGui_Key_KeypadDivide", 0x6F)
	add("ImGui_Key_KeypadMultiply", 0x6A)
	add("ImGui_Key_KeypadSubtract", 0x6D)
	add("ImGui_Key_KeypadAdd", 0x6B)
	for index = 0, 25 do
		add("ImGui_Key_" .. string.char(65 + index), 0x41 + index)
	end
	for index = 0, 9 do
		add("ImGui_Key_" .. tostring(index), 0x30 + index)
		add("ImGui_Key_Keypad" .. tostring(index), 0x60 + index)
	end
	for index = 1, 12 do
		add("ImGui_Key_F" .. tostring(index), 0x6F + index)
	end
	return shortcut_keys
end

local function shortcut_modifiers()
	local mods = 0
	if key_mod(reaper.ImGui_Mod_Shift) then
		mods = mods | 8
	end
	if key_mod(reaper.ImGui_Mod_Alt) then
		mods = mods | 16
	end
	local osname = reaper.GetOS and reaper.GetOS() or ""
	if osname:find("OSX", 1, true) or osname:find("macOS", 1, true) then
		if key_mod(reaper.ImGui_Mod_Super) then
			mods = mods | 4
		end
	else
		if key_mod(reaper.ImGui_Mod_Ctrl) then
			mods = mods | 4
		end
		if key_mod(reaper.ImGui_Mod_Super) then
			mods = mods | 32
		end
	end
	return mods
end

local function forward_main_shortcuts()
	if not reaper.CF_SendActionShortcut or not reaper.ImGui_IsKeyPressed or not reaper.GetMainHwnd then
		return
	end
	local mods = shortcut_modifiers()
	local main = reaper.GetMainHwnd()
	for _, key in ipairs(main_shortcut_keys()) do
		if reaper.ImGui_IsKeyPressed(ctx, key[1], false) then
			reaper.CF_SendActionShortcut(main, 0, key[2], mods)
		end
	end
end

local function click_gesture()
	if key_mod(reaper.ImGui_Mod_Ctrl) or key_mod(reaper.ImGui_Mod_Super) then
		return "command"
	end
	if key_mod(reaper.ImGui_Mod_Shift) then
		return "shift"
	end
	return "click"
end

local function plain_click()
	return click_gesture() == "click"
end

local function enter_pressed()
	if not reaper.ImGui_IsKeyPressed then
		return false
	end
	if reaper.ImGui_Key_Enter and reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Enter()) then
		return true
	end
	if reaper.ImGui_Key_KeypadEnter and reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_KeypadEnter()) then
		return true
	end
	return false
end

local function cell(marker_id, key, value, width, kind)
	local token = tostring(marker_id) .. key
	local was_active = active[token] == true
	if not edit_session[token] then
		buffers[token] = value or ""
		opened_with[token] = value or ""
		edit_session[token] = true
	end
	reaper.ImGui_SetNextItemWidth(ctx, width)
	local previous = buffers[token]
	local changed, new_value = reaper.ImGui_InputText(ctx, "##" .. token, previous)
	local now_active = reaper.ImGui_IsItemActive(ctx)
	if reaper.ImGui_IsItemFocused and reaper.ImGui_IsItemFocused(ctx) then
		now_active = true
	end
	active[token] = now_active
	if changed then
		if kind then
			buffers[token] = editor.accept_edit(previous, new_value, kind)
		else
			buffers[token] = new_value
		end
		edits.changed(token, buffers[token])
	end
	local text = buffers[token]
	if now_active and enter_pressed() then
		buffers[token .. "#sent"] = text
		active[token] = false
		return true, text
	end
	if was_active and not now_active then
		if buffers[token .. "#sent"] == text then
			buffers[token .. "#sent"] = nil
			return false, text
		end
		buffers[token .. "#sent"] = nil
		return view.edit_changed(opened_with[token], text), text
	end
	return false, text
end

local function commit(label, fn)
	local ok_call, result = undo.run(reaper, label, function()
		host.begin_batch()
		local inner_ok, inner = pcall(fn)
		host.end_batch()
		if not inner_ok then
			error(inner, 0)
		end
		return inner
	end)
	if not ok_call then
		error(result, 0)
	end
	return result
end

local function end_color_undo()
	if color_undo then
		reaper.Undo_EndBlock("TCM Color", -1)
		color_undo = nil
	end
end

local function begin_color_undo(popup)
	if color_undo == popup then
		return
	end
	end_color_undo()
	reaper.Undo_BeginBlock()
	color_undo = popup
end

local function draw_highlight(text, hit)
	local before = text:sub(1, hit.start - 1)
	local match = text:sub(hit.start, hit.start + hit.length - 1)
	local after = text:sub(hit.start + hit.length)
	local clicked = false
	if before ~= "" then
		reaper.ImGui_Text(ctx, before)
		clicked = reaper.ImGui_IsItemClicked(ctx)
		reaper.ImGui_SameLine(ctx, 0, 0)
	end
	if roles.selection and reaper.ImGui_TextColored then
		reaper.ImGui_TextColored(ctx, roles.selection, match)
	else
		reaper.ImGui_Text(ctx, match)
	end
	clicked = clicked or reaper.ImGui_IsItemClicked(ctx)
	if after ~= "" then
		reaper.ImGui_SameLine(ctx, 0, 0)
		reaper.ImGui_Text(ctx, after)
		clicked = clicked or reaper.ImGui_IsItemClicked(ctx)
	end
	return clicked
end

local watch
local show_text
local row_menu_body
local list_rows
local row_menu_open

local function field_cell(marker_id, key, value, hit, kind)
	local token = tostring(marker_id) .. key
	if not edit_field[token] then
		show_text(marker_id, value or "", token, key == "cue_name")
		watch(marker_id, token)
		return false, value
	end
	if field_apply[token] then
		edits.open(token, value or "", field_apply[token])
	end
	if edit_field[token] == "focus" and reaper.ImGui_SetKeyboardFocusHere then
		reaper.ImGui_SetKeyboardFocusHere(ctx)
	end
	local changed, text = cell(marker_id, key, value, -1, kind)
	watch(marker_id, token)
	if active[token] then
		edit_field[token] = true
	elseif edit_field[token] == true and edits_allowed then
		edit_field[token] = nil
		edit_session[token] = nil
	end
	return changed, text
end

local function take_number(token, text, places, stored)
	if tostring(text or ""):match("^%s*$") then
		buffers[token] = ""
		return ""
	end
	local number = editor.canonical_number(text, places)
	if not number then
		buffers[token] = stored or ""
		return nil
	end
	buffers[token] = number
	return number
end

local function selection_count()
	local count = 0
	for _, on in pairs(selected) do
		if on then
			count = count + 1
		end
	end
	return count
end

local function target_ids(rows, edited_id)
	local list = rows
	if type(rows) == "table" and rows.ordered and rows.at then
		list = rows.ordered
	end
	if selection_count() > 1 and selected[edited_id] then
		local ids = {}
		for _, row in ipairs(list) do
			if row.marker_id and selected[row.marker_id] then
				ids[#ids + 1] = row.marker_id
			end
		end
		return ids
	end
	return { edited_id }
end

local function note_unlinked(edited)
	if type(edited) == "table" and edited.reason == "unlinked" then
		notice = edited.message or MISSING_MARKER
		return true
	end
	return false
end

local function apply_patch(rows, edited_id, patch)
	local accepted = true
	commit("TCM Cue", function()
		for _, marker_id in ipairs(target_ids(rows, edited_id)) do
			local edited = host.apply_cue_fields(marker_id, patch)
			if note_unlinked(edited) or (edited and not edited.accepted) then
				accepted = false
				return
			end
		end
	end)
	return accepted
end

local menu_id
local menu_rows
local menu_pending
local menu_pending_rows

local close_edits = false
local open_edit = nil

local function flush_one(token)
	local text = buffers[token]
	if text == nil or not edits.changed(token, text) then
		edits.clear(token)
		field_apply[token] = nil
		edit_field[token] = nil
		edit_session[token] = nil
		return true
	end
	local _, applied, message = edits.take(token)
	if not applied then
		notice = message
		edit_field[token] = true
		edit_session[token] = true
		return false
	end
	field_apply[token] = nil
	edit_field[token] = nil
	edit_session[token] = nil
	notice = nil
	return true
end

local function flush_bound()
	local tokens = {}
	for token in pairs(edit_field) do
		tokens[#tokens + 1] = token
	end
	host.permit_flush(true)
	local kept = false
	for _, token in ipairs(tokens) do
		if not flush_one(token) then
			kept = true
		end
	end
	host.permit_flush(false)
	return not kept
end

local function settle_edits()
	if not close_edits then
		return
	end
	local token = open_edit
	local tokens = {}
	for key in pairs(edit_field) do
		if key ~= token then
			tokens[#tokens + 1] = key
		end
	end
	host.permit_flush(true)
	for _, key in ipairs(tokens) do
		flush_one(key)
	end
	host.permit_flush(false)
	if token then
		edit_field[token] = "focus"
	end
	close_edits = false
	open_edit = nil
end

function watch(marker_id, edit_token)
	if not marker_id or not reaper.ImGui_IsItemClicked then
		return
	end
	if reaper.ImGui_IsItemClicked(ctx, 0) and not (edit_token and active[edit_token]) then
		local was = selected[marker_id] == true
		local gesture = click_gesture()
		if jump then
			for _, row in ipairs(active_rows or {}) do
				if row.marker_id == marker_id then
					host.jump_to(tonumber(row.time) or 0)
					break
				end
			end
		end
		if not (gesture == "click" and was) then
			selected, anchor = view.apply_click(active_rows, selected, anchor, marker_id, gesture)
		end
		close_edits = true
		open_edit = nil
		if edits_allowed and gesture == "click" and was and edit_token then
			anchor = marker_id
			if tostring(edit_token):sub(-7) == "command" then
				command_open = marker_id
				reaper.ImGui_OpenPopup(ctx, "cmd-" .. marker_id)
			else
				open_edit = edit_token
			end
		end
	end
	local right = reaper.ImGui_MouseButton_Right and reaper.ImGui_MouseButton_Right() or 1
	if edits_allowed and reaper.ImGui_IsItemClicked(ctx, right) then
		menu_pending = marker_id
		menu_pending_rows = active_rows
	end
end

function show_text(marker_id, label, token, keep)
	local shown = ((label ~= nil and label ~= "") and label or " ") .. "##pick" .. token
	local width = reaper.ImGui_GetContentRegionAvail(ctx)
	local height = reaper.ImGui_GetFrameHeight and reaper.ImGui_GetFrameHeight(ctx) or 0
	local marked = selected[marker_id] == true and not keep
	reaper.ImGui_Selectable(ctx, shown, marked, 0, width, height)
end

local function icon_idle()
	return roles.text or 0xFFFFFFFF
end

local function icon_armed()
	return roles.selection_text or icon_idle()
end

local function paint_icon(kind, x, y, color)
	local draw = reaper.ImGui_GetWindowDrawList(ctx)
	local function line(x1, y1, x2, y2)
		reaper.ImGui_DrawList_AddLine(draw, x1, y1, x2, y2, color, 1.4)
	end
	if kind == "search" then
		reaper.ImGui_DrawList_AddCircle(draw, x + 5, y + 5, 3, color, 12, 1.4)
		line(x + 7.2, y + 7.2, x + 11, y + 11)
	elseif kind == "filter" then
		line(x + 1, y + 2, x + 11, y + 2)
		line(x + 2, y + 2, x + 6, y + 7)
		line(x + 10, y + 2, x + 6, y + 7)
		line(x + 6, y + 7, x + 6, y + 11)
	elseif kind == "list" then
		line(x + 1, y + 2, x + 11, y + 2)
		line(x + 1, y + 6, x + 11, y + 6)
		line(x + 1, y + 10, x + 11, y + 10)
	elseif kind == "columns" then
		reaper.ImGui_DrawList_AddRect(draw, x + 1, y + 1, x + 5, y + 11, color, 0, 0, 1.4)
		reaper.ImGui_DrawList_AddRect(draw, x + 7, y + 1, x + 11, y + 11, color, 0, 0, 1.4)
	elseif kind == "tabs" then
		reaper.ImGui_DrawList_AddRect(draw, x + 1, y + 4, x + 11, y + 11, color, 0, 0, 1.4)
		line(x + 1, y + 4, x + 5, y + 1)
		line(x + 5, y + 1, x + 8, y + 4)
	elseif kind == "jump" then
		if reaper.ImGui_DrawList_AddTriangleFilled then
			reaper.ImGui_DrawList_AddTriangleFilled(draw, x + 1, y + 1, x + 1, y + 11, x + 8, y + 6, color)
		else
			line(x + 1, y + 1, x + 8, y + 6)
			line(x + 8, y + 6, x + 1, y + 11)
			line(x + 1, y + 11, x + 1, y + 1)
		end
		if reaper.ImGui_DrawList_AddRectFilled then
			reaper.ImGui_DrawList_AddRectFilled(draw, x + 9, y + 1, x + 11, y + 11, color)
		end
	elseif kind == "live" then
		reaper.ImGui_DrawList_AddCircle(draw, x + 6, y + 6, 3.5, color, 12, 1.4)
	elseif kind == "select" then
		line(x + 2, y + 6, x + 5, y + 10)
		line(x + 5, y + 10, x + 11, y + 2)
	elseif kind == "clear" then
		line(x + 2, y + 2, x + 10, y + 10)
		line(x + 10, y + 2, x + 2, y + 10)
	elseif kind == "rename" then
		line(x + 2, y + 10, x + 9, y + 3)
		line(x + 8, y + 2, x + 11, y + 5)
		line(x + 2, y + 10, x + 4, y + 10)
	elseif kind == "warn" then
		line(x + 6, y + 1, x + 1, y + 11)
		line(x + 6, y + 1, x + 11, y + 11)
		line(x + 1, y + 11, x + 11, y + 11)
		line(x + 6, y + 4, x + 6, y + 7)
		line(x + 6, y + 9, x + 6, y + 10)
	elseif kind == "gear" then
		reaper.ImGui_DrawList_AddCircle(draw, x + 6, y + 6, 2.4, color, 12, 1.4)
		line(x + 6, y + 1, x + 6, y + 3)
		line(x + 6, y + 9, x + 6, y + 11)
		line(x + 1, y + 6, x + 3, y + 6)
		line(x + 9, y + 6, x + 11, y + 6)
		line(x + 2.4, y + 2.4, x + 3.8, y + 3.8)
		line(x + 8.2, y + 8.2, x + 9.6, y + 9.6)
		line(x + 9.6, y + 2.4, x + 8.2, y + 3.8)
		line(x + 3.8, y + 8.2, x + 2.4, y + 9.6)
	end
end

local function icon_beside(kind, hover)
	local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
	reaper.ImGui_Dummy(ctx, 14, 14)
	paint_icon(kind, x + 1, y + 1, icon_idle())
	if hover then
		reaper.ImGui_SetItemTooltip(ctx, hover)
	end
	reaper.ImGui_SameLine(ctx)
end

local function icon_button(label, kind, armed, inline, icon_only, token, tint)
	local armed_colors = 0
	if armed and roles.selection and reaper.ImGui_Col_Button then
		reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Button(), roles.selection)
		armed_colors = armed_colors + 1
	end
	if armed and roles.selection_text and reaper.ImGui_Col_Text then
		reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), roles.selection_text)
		armed_colors = armed_colors + 1
	end
	local pressed
	local text_w, text_h = 0, 0
	local icon_w, gap, pad = 12, 6, 8
	local button_id = "##" .. label .. (token or "")
	if icon_only then
		pressed = reaper.ImGui_Button(ctx, button_id, 22, 22)
	else
		text_w, text_h = reaper.ImGui_CalcTextSize(ctx, label)
		local height = reaper.ImGui_GetFrameHeight(ctx)
		pressed = reaper.ImGui_Button(ctx, button_id, pad + icon_w + gap + text_w + pad, height)
	end
	local min_x, min_y = reaper.ImGui_GetItemRectMin(ctx)
	local max_x, max_y = reaper.ImGui_GetItemRectMax(ctx)
	local color = tint or (armed and icon_armed() or icon_idle())
	local icon_y = min_y + (max_y - min_y - 12) / 2
	if kind == "help" and reaper.ImGui_CalcTextSize then
		local mark_w, mark_h = reaper.ImGui_CalcTextSize(ctx, "?")
		local draw = reaper.ImGui_GetWindowDrawList(ctx)
		reaper.ImGui_DrawList_AddText(draw, min_x + (max_x - min_x - mark_w) / 2, min_y + (max_y - min_y - mark_h) / 2, color, "?")
		reaper.ImGui_SetItemTooltip(ctx, label)
	elseif icon_only then
		paint_icon(kind, min_x + (max_x - min_x - icon_w) / 2, icon_y, color)
		reaper.ImGui_SetItemTooltip(ctx, label)
	else
		paint_icon(kind, min_x + pad, icon_y, color)
		local draw = reaper.ImGui_GetWindowDrawList(ctx)
		reaper.ImGui_DrawList_AddText(draw, min_x + pad + icon_w + gap, min_y + (max_y - min_y - text_h) / 2, color, label)
	end
	if armed_colors > 0 then
		reaper.ImGui_PopStyleColor(ctx, armed_colors)
	end
	if inline ~= false then
		reaper.ImGui_SameLine(ctx)
	end
	return pressed
end

local function layout_button(id, label, kind)
	if icon_button(label, kind, layout == id, true, true) then
		layout = id
	end
end

local function imgui_color(native)
	if not native or native == 0 then
		return roles.well or 0x000000FF
	end
	local cached = color_cache[native]
	if cached then
		return cached
	end
	local color = native
	if color < 0 then
		color = color + 4294967296
	end
	local red, green, blue = reaper.ColorFromNative(color)
	local packed = ((red * 256 + green) * 256 + blue) * 256 + 255
	color_cache[native] = packed
	return packed
end

local function color_picker_flags(extra)
	local flags = 0
	local names = { "NoInputs", "NoSidePreview", "NoOptions" }
	for _, name in ipairs(extra or {}) do
		names[#names + 1] = name
	end
	for _, name in ipairs(names) do
		local flag = reaper["ImGui_ColorEditFlags_" .. name]
		if flag then
			flags = flags | flag()
		end
	end
	return flags
end

local function executor_popup(folder, color)
	if not folder or folder == "" then
		return
	end
	local popup = "exec" .. folder
	if mark_popup(reaper.ImGui_BeginPopup(ctx, popup)) then
		local flags = reaper.ImGui_ColorEditFlags_NoInputs and reaper.ImGui_ColorEditFlags_NoInputs() or 0
		local changed, picked = reaper.ImGui_ColorEdit3(ctx, "Executor##" .. popup, edit_color(color ~= 0 and color or 0), flags)
		if changed then
			begin_color_undo(popup)
			host.set_executor_color(folder, native_from_imgui(picked))
		end
		reaper.ImGui_EndPopup(ctx)
	elseif color_undo == popup then
		end_color_undo()
	end
end

local function paint_executor_fill(x, y, width, height, fill, executor_color, track_color)
	if fill == "none" or not reaper.ImGui_DrawList_AddRectFilled or width <= 0 or height <= 0 then
		return
	end
	local draw = reaper.ImGui_GetWindowDrawList(ctx)
	local function rect(left, right, color)
		if color and color ~= 0 and right > left then
			reaper.ImGui_DrawList_AddRectFilled(draw, left, y, right, y + height, imgui_color(color))
		end
	end
	local right = x + width
	if fill == "split" and reaper.ImGui_DrawList_AddRectFilledMultiColor then
		local left_end, right_start = view.gradient_band(width)
		local band_left = x + left_end
		local band_right = x + right_start
		rect(x, band_left, executor_color)
		local executor = imgui_color(executor_color)
		local track = imgui_color(track_color)
		reaper.ImGui_DrawList_AddRectFilledMultiColor(draw, band_left, y, band_right, y + height, executor, track, track, executor)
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

local function executor_cell_menu(row)
	local popup = "exec-cell"
	if mark_popup(reaper.ImGui_BeginPopup(ctx, popup)) then
		local folder = row.folder or ""
		local subtrack = row.subtrack or ""
		local names = view.color_menu(folder, subtrack)
		local executor_color = row.executor_color or 0
		local track_color = row.track_color or 0
		cell_menu.held = cell_menu.held or {}
		for index, name in ipairs(names) do
			local current = index == 1 and executor_color or track_color
			local shown = cell_menu.held[index]
			if shown == nil then
				shown = edit_color(current ~= 0 and current or 0)
				cell_menu.held[index] = shown
			end
			local flags = reaper.ImGui_ColorEditFlags_NoInputs and reaper.ImGui_ColorEditFlags_NoInputs() or 0
			local changed, picked = reaper.ImGui_ColorEdit3(ctx, name .. "##" .. popup .. index, shown, flags)
			if changed then
				cell_menu.held[index] = picked
				begin_color_undo(popup)
				local native = native_from_imgui(picked)
				if index == 1 then
					host.set_executor_color(folder, native)
				else
					host.set_child_track_color(folder, name, native)
				end
			end
		end
		reaper.ImGui_EndPopup(ctx)
	elseif color_undo == popup then
		end_color_undo()
	end
end

local function executor_cell(row, track_only)
	reaper.ImGui_TableNextColumn(ctx)
	local folder = row.folder or ""
	local subtrack = row.subtrack or ""
	local executor_color = row.executor_color or 0
	local track_color = row.track_color or 0
	local label = track_only and subtrack or view.executor_label(folder, subtrack)
	local fill = track_only and (track_color ~= 0 and "track" or "none") or view.executor_fill(executor_color, track_color, subtrack)
	local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
	local width = reaper.ImGui_GetContentRegionAvail(ctx)
	local height = reaper.ImGui_GetFrameHeight and reaper.ImGui_GetFrameHeight(ctx) or 18
	paint_executor_fill(x, y, width, height, fill, executor_color, track_color)
	local shown = label ~= "" and (label .. "##exec" .. row.marker_id) or ("##exec" .. row.marker_id)
	local centered = false
	if reaper.ImGui_StyleVar_SelectableTextAlign then
		reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_SelectableTextAlign(), 0.5, 0.5)
		centered = true
	end
	if reaper.ImGui_Selectable(ctx, shown, false, 0, width, height) and folder ~= "" and plain_click() then
		cell_menu = { folder = folder, subtrack = subtrack, marker_id = row.marker_id }
		reaper.ImGui_OpenPopup(ctx, "exec-cell")
	end
	watch(row.marker_id, nil)
	if centered then
		reaper.ImGui_PopStyleVar(ctx)
	end
	if cell_menu and cell_menu.marker_id == row.marker_id then
		executor_cell_menu(row)
	end
end

local function executor_color_of(rows, name)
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

local function ink_on(native)
	local color = native or 0
	if color < 0 then
		color = color + 4294967296
	end
	local red, green, blue = reaper.ColorFromNative(color)
	local luma = 0.2126 * red + 0.7152 * green + 0.0722 * blue
	if luma > 150 then
		return 0x111111FF
	end
	return 0xFFFFFFFF
end

local TAB_COLORS = {
	"ImGui_Col_Tab",
	"ImGui_Col_TabHovered",
	"ImGui_Col_TabSelected",
	"ImGui_Col_TabDimmed",
	"ImGui_Col_TabDimmedSelected",
	"ImGui_Col_TabActive",
	"ImGui_Col_TabUnfocused",
	"ImGui_Col_TabUnfocusedActive",
}

local function push_tab_color(native)
	if not native or native == 0 then
		return 0
	end
	local packed = imgui_color(native)
	local count = 0
	for _, name in ipairs(TAB_COLORS) do
		if reaper[name] then
			reaper.ImGui_PushStyleColor(ctx, reaper[name](), packed)
			count = count + 1
		end
	end
	return count
end

local function executor_heading(rows, name, span)
	local color = executor_color_of(rows, name)
	local width = span and reaper.ImGui_GetContentRegionAvail(ctx) or 0
	local height = span and reaper.ImGui_GetFrameHeight and reaper.ImGui_GetFrameHeight(ctx) or 0
	local ink = 0
	if span and color ~= 0 and width > 0 and height > 0 and reaper.ImGui_DrawList_AddRectFilled then
		local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
		local draw = reaper.ImGui_GetWindowDrawList(ctx)
		reaper.ImGui_DrawList_AddRectFilled(draw, x, y, x + width, y + height, imgui_color(color))
		if reaper.ImGui_Col_Text then
			reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), ink_on(color))
			ink = ink + 1
		end
	end
	if reaper.ImGui_Selectable(ctx, name .. "##exechead", false, 0, width, height) then
		reaper.ImGui_OpenPopup(ctx, "exec" .. name)
	end
	if ink > 0 then
		reaper.ImGui_PopStyleColor(ctx, ink)
	end
	executor_popup(name, color)
end

local function ensure_frame_rate()
	if rate_ready then
		return
	end
	rate_ready = true
	local rate = host.frame_rate()
	if type(rate) ~= "number" or rate <= 0 then
		reaper.Undo_BeginBlock()
		host.set_frame_rate(30)
		reaper.Undo_EndBlock("TCM Framerate", -1)
	end
end

local function frame_control()
	local rate = host.frame_rate()
	local shown = frames.display(rate)
	local label = tostring(shown)
	if shown == math.floor(shown) then
		label = tostring(math.floor(shown))
	end
	reaper.ImGui_SetNextItemWidth(ctx, 72)
	if reaper.ImGui_BeginCombo(ctx, "Framerate", label) then
		for _, choice in ipairs({ 25, 30 }) do
			if reaper.ImGui_Selectable(ctx, tostring(choice) .. "##fps" .. choice, math.floor(shown + 0.5) == choice) then
				reaper.Undo_BeginBlock()
				host.set_frame_rate(choice)
				reaper.Undo_EndBlock("TCM Framerate", -1)
			end
		end
		reaper.ImGui_EndCombo(ctx)
	end
end

local function syntax_control()
	local choice = host.syntax()
	local label = "grandMA2"
	if choice == "ma3" then
		label = "grandMA3"
	end
	reaper.ImGui_SetNextItemWidth(ctx, 120)
	if reaper.ImGui_BeginCombo(ctx, "Syntax", label) then
		local choices = {
			{ id = "ma2", label = "grandMA2" },
			{ id = "ma3", label = "grandMA3" },
		}
		for _, row in ipairs(choices) do
			if reaper.ImGui_Selectable(ctx, row.label .. "##syntax" .. row.id, choice == row.id) and choice ~= row.id then
				reaper.Undo_BeginBlock()
				host.set_syntax(row.id)
				reaper.Undo_EndBlock("TCM Syntax", -1)
			end
		end
		reaper.ImGui_EndCombo(ctx)
	end
end

local function filter_choice(label, on)
	return reaper.ImGui_Selectable(ctx, label, on, 0, 0, 20)
end

local function filter_menu()
	local armed = filter_executor or filter_track
	if icon_button("Filter", "filter", armed, true, true) then
		reaper.ImGui_OpenPopup(ctx, "filters")
	end
	local pushed = 0
	if reaper.ImGui_StyleVar_WindowPadding then
		reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_WindowPadding(), 8, 4)
		pushed = pushed + 1
	end
	if reaper.ImGui_StyleVar_ItemSpacing then
		reaper.ImGui_PushStyleVar(ctx, reaper.ImGui_StyleVar_ItemSpacing(), 8, 0)
		pushed = pushed + 1
	end
	if mark_popup(reaper.ImGui_BeginPopup(ctx, "filters")) then
		if filter_choice("Selected Executor", filter_executor) then
			filter_executor = not filter_executor
			filter_track = false
		end
		if filter_choice("Selected Track", filter_track) then
			filter_track = not filter_track
			filter_executor = false
		end
		reaper.ImGui_EndPopup(ctx)
	end
	if pushed > 0 then
		reaper.ImGui_PopStyleVar(ctx, pushed)
	end
end

local function live_button()
	if icon_button("Live", "live", live, true, false) then
		live = not live
	end
end

local function jump_button()
	if icon_button("Jump", "jump", jump, true, false) then
		jump = not jump
	end
end

local function toolbar_split()
	reaper.ImGui_SameLine(ctx)
	local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
	local height = reaper.ImGui_GetFrameHeight(ctx)
	reaper.ImGui_Dummy(ctx, 12, height)
	local draw = reaper.ImGui_GetWindowDrawList(ctx)
	reaper.ImGui_DrawList_AddLine(draw, x + 6, y + 4, x + 6, y + height - 4, roles.muted or roles.border or 0xFFFFFF66, 1)
	reaper.ImGui_SameLine(ctx)
end

local function place_at_right(width)
	reaper.ImGui_SameLine(ctx)
	local avail = reaper.ImGui_GetContentRegionAvail(ctx)
	if avail > width then
		reaper.ImGui_SetCursorPosX(ctx, reaper.ImGui_GetCursorPosX(ctx) + avail - width)
	end
end

local function help_button()
	if icon_button("Help", "help", false, true, true) then
		reaper.ImGui_OpenPopup(ctx, "help")
	end
	if mark_popup(reaper.ImGui_BeginPopup(ctx, "help")) then
		reaper.ImGui_Text(ctx, "Names")
		reaper.ImGui_Text(ctx, "test 1 counts up: test 1, test 2, test 3")
		reaper.ImGui_Text(ctx, "test 1x2 repeats: test 1, test 2, test 1")
		reaper.ImGui_Text(ctx, "Hit copies Hit onto every cue")
		if reaper.ImGui_Separator then
			reaper.ImGui_Separator(ctx)
		end
		reaper.ImGui_Text(ctx, "Numbers")
		reaper.ImGui_Text(ctx, "11 counts by 1: 11, 12, 13")
		reaper.ImGui_Text(ctx, "5.2/0.2 steps by 0.2: 5.2, 5.4, 5.6")
		reaper.ImGui_Text(ctx, "5.2x2 repeats by 1: 5.2, 6.2, 5.2")
		reaper.ImGui_Text(ctx, "11x2/0.5 repeats two: 11, 11.5, 11")
		reaper.ImGui_Text(ctx, "11.2 x4/0.2 repeats four: 11.2, 11.4, 11.6, 11.8")
		reaper.ImGui_EndPopup(ctx)
	end
end

local function settings_menu()
	if icon_button("Settings", "gear", false, false, true) then
		reaper.ImGui_OpenPopup(ctx, "settings")
	end
	if mark_popup(reaper.ImGui_BeginPopup(ctx, "settings")) then
		frame_control()
		syntax_control()
		reaper.ImGui_EndPopup(ctx)
	end
end

local function right_tools()
	local spacing = 8
	if reaper.ImGui_GetStyleVar and reaper.ImGui_StyleVar_ItemSpacing then
		local gap = reaper.ImGui_GetStyleVar(ctx, reaper.ImGui_StyleVar_ItemSpacing())
		if type(gap) == "number" then
			spacing = gap
		end
	end
	local clashes = view.time_clashes(host.list_cue_rows(), host.frame_rate())
	local width = 22 + spacing + 12 + spacing + 22
	if #clashes > 0 then
		width = width + 22 + spacing
	end
	place_at_right(width)
	if #clashes > 0 then
		if icon_button("Time clash", "warn", false, true, true) then
			reaper.ImGui_OpenPopup(ctx, "time-clash")
		end
		if mark_popup(reaper.ImGui_BeginPopup(ctx, "time-clash")) then
			for _, clash in ipairs(clashes) do
				if reaper.ImGui_MenuItem(ctx, clash.executor .. " " .. clash.clock, "", false) then
					host.jump_to(clash.time)
				end
			end
			reaper.ImGui_EndPopup(ctx)
		end
		reaper.ImGui_SameLine(ctx)
	end
	help_button()
	toolbar_split()
	settings_menu()
end

local function insert_ordered(list, row)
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

local function rows_have(rows, marker_id)
	for _, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			return true
		end
	end
	return false
end

local function with_marked(filtered, rows, marked)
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
			insert_ordered(copy, row)
			break
		end
	end
	return copy
end

local function next_cell(row, column, played)
	reaper.ImGui_TableNextColumn(ctx)
	if played and (column == "Time" or column == "Delta") and roles.play and reaper.ImGui_TableSetBgColor and reaper.ImGui_TableBgTarget_CellBg then
		reaper.ImGui_TableSetBgColor(ctx, reaper.ImGui_TableBgTarget_CellBg(), roles.play)
	elseif view.row_tint(column, row.cue_color) and reaper.ImGui_TableSetBgColor and reaper.ImGui_TableBgTarget_CellBg then
		reaper.ImGui_TableSetBgColor(ctx, reaper.ImGui_TableBgTarget_CellBg(), imgui_color(row.cue_color))
	end
end

local function draw_rows(drawn, all_rows, show_executor, position, marked, do_scroll, scroll_target, table_id)
	active_rows = drawn
	local track_only = show_executor == "track"
	local show_track = show_executor == true or track_only
	local columns = show_track and 9 or 8
	local _, height = reaper.ImGui_GetContentRegionAvail(ctx)
	if not reaper.ImGui_BeginTable(ctx, table_id, columns, table_flags(), 0, height) then
		return
	end
	reaper.ImGui_TableSetupColumn(ctx, "##jump", jump_flags(), 28)
	reaper.ImGui_TableSetupColumn(ctx, "Time")
	reaper.ImGui_TableSetupColumn(ctx, "Δ")
	if show_track then
		reaper.ImGui_TableSetupColumn(ctx, track_only and "Track" or "Executor")
	end
	reaper.ImGui_TableSetupColumn(ctx, "Cue")
	reaper.ImGui_TableSetupColumn(ctx, "Name")
	reaper.ImGui_TableSetupColumn(ctx, "Command")
	reaper.ImGui_TableSetupColumn(ctx, "Fade")
	reaper.ImGui_TableSetupColumn(ctx, "Delay")
	if reaper.ImGui_TableSetupScrollFreeze then
		reaper.ImGui_TableSetupScrollFreeze(ctx, 0, 1)
	end
	local header_row = reaper.ImGui_TableRowFlags_Headers and reaper.ImGui_TableRowFlags_Headers() or 0
	reaper.ImGui_TableNextRow(ctx, header_row)
	local function heading(text)
		reaper.ImGui_TableNextColumn(ctx)
		if reaper.ImGui_TableHeader then
			reaper.ImGui_TableHeader(ctx, text)
		else
			reaper.ImGui_Text(ctx, text)
		end
	end
	heading("##jump")
	heading("Time")
	reaper.ImGui_TableNextColumn(ctx)
	local delta_label = (delta_mode == "next" and "Δ next" or "Δ prev") .. "##delta" .. table_id
	local delta_tip = delta_mode == "next" and "Time before the next cue" or "Time after the previous cue"
	reaper.ImGui_TableHeader(ctx, delta_label)
	if reaper.ImGui_IsItemClicked(ctx) then
		delta_mode = delta_mode == "next" and "prev" or "next"
	end
	reaper.ImGui_SetItemTooltip(ctx, delta_tip)
	if show_track then
		heading(track_only and "Track" or "Executor")
	end
	heading("Cue")
	heading("Name")
	heading("Command")
	heading("Fade")
	heading("Delay")
	local rate = host.frame_rate()
	local cue_rows = all_rows
	if type(all_rows) == "table" and all_rows.ordered and all_rows.at then
		cue_rows = all_rows.ordered
	end
	local function draw_one(row)
		local marker_id = row.marker_id
		if marker_id then
			local id_text = row.id_text
			if id_text == nil or id_text == "" then
				id_text = tostring(marker_id)
			end
			reaper.ImGui_TableNextRow(ctx)
			local playhead = roles.playhead or roles.marked
			if selected[marker_id] and roles.selection and reaper.ImGui_TableSetBgColor and reaper.ImGui_TableBgTarget_RowBg0 then
				reaper.ImGui_TableSetBgColor(ctx, reaper.ImGui_TableBgTarget_RowBg0(), roles.selection, -1)
			end
			local past = live and marker_id ~= marked and (tonumber(row.time) or 0) < (position or 0)
			local past_tint = past and roles.muted and reaper.ImGui_Col_Text
			if past_tint then
				reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), roles.muted)
			end
			local played = marker_id == marked
			reaper.ImGui_TableNextColumn(ctx)
			local jump_tint = played and playhead or nil
			if icon_button("Jump to cue", "jump", false, false, true, marker_id, jump_tint) then
				host.jump_to(tonumber(row.time) or 0)
			end
			local played_text = played and roles.on_play and reaper.ImGui_Col_Text
			if played_text then
				reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_Text(), roles.on_play)
			end
			next_cell(row, "Time", played)
			local time_token = id_text .. "time"
			local time_label = view.time_text(row, rate)
			local remaining = view.fade_remaining(row, position, live)
			if edit_field[time_token] then
				if edit_field[time_token] == "focus" and reaper.ImGui_SetKeyboardFocusHere then
					reaper.ImGui_SetKeyboardFocusHere(ctx)
				end
				field_apply[time_token] = function(text)
					local time = view.parse_clock(text, rate)
					if not time then
						return nil, TIME_FORM
					end
					local moved
					commit("TCM Time", function()
						moved = host.apply_cue_time(marker_id, time)
					end)
					if note_unlinked(moved) then
						return nil, notice
					end
					return true
				end
				edits.open(time_token, time_label, field_apply[time_token])
				local time_changed, time_text = cell(marker_id, "time", time_label, -1)
				if active[time_token] then
					edit_field[time_token] = true
				elseif edit_field[time_token] == true and edits_allowed then
					edit_field[time_token] = nil
					edit_session[time_token] = nil
				end
				if time_changed and edits_allowed then
					edits.changed(time_token, time_text)
					local _, applied, message = edits.take(time_token)
					if not applied then
						notice = message or TIME_FORM
						edit_field[time_token] = true
						edit_session[time_token] = true
						buffers[time_token] = time_text
					else
						notice = nil
					end
				end
				watch(marker_id, time_token)
			elseif remaining then
				local label = time_label
				local can_pin = reaper.ImGui_DrawList_AddText and reaper.ImGui_GetItemRectMin and reaper.ImGui_GetWindowDrawList
				local bar = roles.play
				if row.executor_color and row.executor_color ~= 0 then
					bar = imgui_color(row.executor_color)
				end
				if bar and reaper.ImGui_Col_PlotHistogram then
					reaper.ImGui_PushStyleColor(ctx, reaper.ImGui_Col_PlotHistogram(), bar)
				end
				reaper.ImGui_ProgressBar(ctx, remaining, -1, 0, can_pin and "" or label)
				if bar and reaper.ImGui_Col_PlotHistogram then
					reaper.ImGui_PopStyleColor(ctx)
				end
				if can_pin then
					local x1, y1 = reaper.ImGui_GetItemRectMin(ctx)
					local pad_x, pad_y = 4, 3
					if reaper.ImGui_GetStyleVar and reaper.ImGui_StyleVar_FramePadding then
						pad_x, pad_y = reaper.ImGui_GetStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding())
					end
					local time_ink = played and roles.on_play or roles.text or 0xFFFFFFFF
					reaper.ImGui_DrawList_AddText(reaper.ImGui_GetWindowDrawList(ctx), x1 + pad_x, y1 + pad_y, time_ink, label)
				end
				watch(marker_id, time_token)
			else
				show_text(marker_id, time_label, time_token, played)
				watch(marker_id, time_token)
			end
			next_cell(row, "Delta", played)
			local delta_token = id_text .. "delta"
			local delta_value = view.delta_text(all_rows, marker_id, position, live, delta_mode, rate)
			local countdown = view.countdown_fill(all_rows, marker_id, position, live)
			if edit_field[delta_token] then
				if edit_field[delta_token] == "focus" and reaper.ImGui_SetKeyboardFocusHere then
					reaper.ImGui_SetKeyboardFocusHere(ctx)
				end
				field_apply[delta_token] = function(text)
					local moved = view.time_from_delta(all_rows, marker_id, text, delta_mode, rate)
					if not moved then
						return nil, DELTA_FORM
					end
					local applied
					commit("TCM Time", function()
						applied = host.apply_cue_time(marker_id, moved)
					end)
					if note_unlinked(applied) then
						return nil, notice
					end
					return true
				end
				edits.open(delta_token, delta_value or "", field_apply[delta_token])
				local delta_changed, delta_text = cell(marker_id, "delta", delta_value, -1)
				if active[delta_token] then
					edit_field[delta_token] = true
				elseif edit_field[delta_token] == true and edits_allowed then
					edit_field[delta_token] = nil
					edit_session[delta_token] = nil
				end
				if delta_changed and edits_allowed then
					edits.changed(delta_token, delta_text)
					local _, applied, message = edits.take(delta_token)
					if not applied then
						notice = message or DELTA_FORM
						edit_field[delta_token] = true
						edit_session[delta_token] = true
						buffers[delta_token] = delta_text
					else
						notice = nil
					end
				end
				watch(marker_id, delta_token)
			else
				show_text(marker_id, delta_value or "", delta_token, played)
				if countdown and reaper.ImGui_GetItemRectMin and reaper.ImGui_DrawList_AddRectFilled then
					local min_x, min_y = reaper.ImGui_GetItemRectMin(ctx)
					local max_x, max_y = reaper.ImGui_GetItemRectMax(ctx)
					local width = (max_x - min_x) * countdown
					local native = row.track_color
					if not native or native == 0 then
						native = row.executor_color
					end
					local bar = native and native ~= 0 and imgui_color(native) or roles.play
					if width > 0 and bar then
						local draw = reaper.ImGui_GetWindowDrawList(ctx)
						reaper.ImGui_DrawList_AddRectFilled(draw, max_x - width, min_y, max_x, max_y, bar)
						local pad_x, pad_y = 4, 3
						if reaper.ImGui_GetStyleVar and reaper.ImGui_StyleVar_FramePadding then
							pad_x, pad_y = reaper.ImGui_GetStyleVar(ctx, reaper.ImGui_StyleVar_FramePadding())
						end
						reaper.ImGui_DrawList_AddText(draw, min_x + pad_x, min_y + pad_y, roles.text or 0xFFFFFFFF, delta_value or "")
					end
				end
				watch(marker_id, delta_token)
			end
			if played_text then
				reaper.ImGui_PopStyleColor(ctx)
			end
			if show_track then
				executor_cell(row, track_only)
			end
			next_cell(row, "Cue")
			local cue_token = id_text .. "cue_number"
			local cue_kind = "cue"
			if #target_ids(all_rows, marker_id) > 1 then
				cue_kind = "syntax"
			end
			field_apply[cue_token] = function(cue_text)
				local ids = target_ids(all_rows, marker_id)
				if #ids > 1 then
					local wanted = {}
					for _, id in ipairs(ids) do
						wanted[id] = true
					end
					local chosen = {}
					for _, cue in ipairs(cue_rows or {}) do
						if cue.marker_id and wanted[cue.marker_id] then
							chosen[#chosen + 1] = cue
						end
					end
					commit("TCM Number", function()
						host.number_cues(chosen, cue_text)
					end)
					return true
				end
				local cue_number = take_number(cue_token, cue_text, 3, row.cue_number)
				if cue_number == nil then
					return true
				end
				local edited
				commit("TCM Cue", function()
					edited = host.apply_cue_fields(marker_id, { cue_number = cue_number })
				end)
				if note_unlinked(edited) then
					return false
				end
				return edited ~= nil and edited.accepted == true
			end
			local cue_changed, cue_text = field_cell(marker_id, "cue_number", row.cue_number or "", row.hit, cue_kind)
			if not edit_field[cue_token] and reaper.ImGui_GetItemRectMin then
				local others = view.duplicate_times(all_rows, marker_id)
				local missing = view.missing_number(row)
				if #others > 0 or missing then
					local _, min_y = reaper.ImGui_GetItemRectMin(ctx)
					local max_x, max_y = reaper.ImGui_GetItemRectMax(ctx)
					paint_icon("warn", max_x - 16, min_y + 2, icon_idle())
					if reaper.ImGui_IsMouseHoveringRect(ctx, max_x - 16, min_y, max_x, max_y) then
						local tip = #others > 0 and view.duplicate_tip(row.cue_number, others, rate) or view.missing_tip()
						reaper.ImGui_SetTooltip(ctx, tip)
					end
				end
			end
			if cue_changed and edits_allowed then
				edits.changed(cue_token, cue_text)
				local _, applied, message = edits.take(cue_token)
				if not applied then
					notice = message
					edit_field[cue_token] = true
					edit_session[cue_token] = true
				end
			end
			next_cell(row, "Name")
			if row.link == "missing" then
				reaper.ImGui_Text(ctx, "unlinked")
				reaper.ImGui_SameLine(ctx)
			end
			local name_token = id_text .. "cue_name"
			field_apply[name_token] = function(name_text)
				local ids = target_ids(all_rows, marker_id)
				if #ids > 1 then
					local wanted = {}
					for _, id in ipairs(ids) do
						wanted[id] = true
					end
					local chosen = {}
					for _, cue in ipairs(cue_rows or {}) do
						if cue.marker_id and wanted[cue.marker_id] then
							chosen[#chosen + 1] = cue
						end
					end
					commit("TCM Rename", function()
						host.rename_cues(chosen, name_text, "")
					end)
					return true
				end
				local edited
				commit("TCM Cue", function()
					edited = host.apply_cue_fields(marker_id, { cue_name = name_text })
				end)
				if note_unlinked(edited) then
					return false
				end
				return edited ~= nil and edited.accepted == true
			end
			local name_changed, name_text = field_cell(marker_id, "cue_name", row.cue_name or "", row.hit)
			if name_changed and edits_allowed then
				edits.changed(name_token, name_text)
				local _, applied, message = edits.take(name_token)
				if not applied then
					notice = message
					edit_field[name_token] = true
					edit_session[name_token] = true
				end
			end
			next_cell(row, "Command")
			local command_token = id_text .. "command"
			local preview = row.command ~= "" and row.command or "—"
			show_text(marker_id, preview, command_token)
			watch(marker_id, command_token)
			if command_open == marker_id and mark_popup(reaper.ImGui_BeginPopup(ctx, "cmd-" .. marker_id)) then
				for _, choice in ipairs(commands) do
					local label = choice ~= "" and choice or "—"
					if reaper.ImGui_Selectable(ctx, label .. "##" .. choice .. marker_id, choice == (row.command or "")) then
						local ok = apply_patch(all_rows, marker_id, { command = choice })
						if not ok then
							buffers[command_token] = row.command or ""
						end
					end
				end
				reaper.ImGui_EndPopup(ctx)
			elseif command_open == marker_id then
				command_open = nil
			end
			next_cell(row, "Fade")
			local fade_token = id_text .. "fade"
			field_apply[fade_token] = function(text)
				local fade_number = take_number(fade_token, text, 2, row.fade)
				if fade_number == nil then
					return true
				end
				apply_patch(all_rows, marker_id, { fade = fade_number })
				return true
			end
			local fade_changed, fade_text = field_cell(marker_id, "fade", row.fade or "", nil, "duration")
			if fade_changed and edits_allowed then
				edits.changed(fade_token, fade_text)
				edits.take(fade_token)
			end
			next_cell(row, "Delay")
			local delay_token = id_text .. "delay"
			field_apply[delay_token] = function(text)
				local delay_number = take_number(delay_token, text, 2, row.delay)
				if delay_number == nil then
					return true
				end
				apply_patch(all_rows, marker_id, { delay = delay_number })
				return true
			end
			local delay_changed, delay_text = field_cell(marker_id, "delay", row.delay or "", nil, "duration")
			if delay_changed and edits_allowed then
				edits.changed(delay_token, delay_text)
				edits.take(delay_token)
			end
			if do_scroll and marker_id == scroll_target and reaper.ImGui_SetScrollHereY then
				reaper.ImGui_SetScrollHereY(ctx, 0.25)
				scrolled_mark = marked
			end
			if marker_id == marked and playhead and reaper.ImGui_TableGetCellBgRect and reaper.ImGui_DrawList_AddRect then
				local frame_x, frame_y = reaper.ImGui_TableGetCellBgRect(ctx, 0)
				local _, _, frame_right, frame_bottom = reaper.ImGui_TableGetCellBgRect(ctx, columns - 1)
				local draw = reaper.ImGui_GetWindowDrawList(ctx)
				reaper.ImGui_DrawList_AddRect(draw, frame_x, frame_y, frame_right, frame_bottom, playhead, 0, 0, 1.5)
			end
			if past_tint then
				reaper.ImGui_PopStyleColor(ctx)
			end
		end
	end
	local function include_row(clipper, marker_id)
		if not marker_id or not reaper.ImGui_ListClipper_IncludeItemByIndex then
			return
		end
		for index, row in ipairs(drawn) do
			if row.marker_id == marker_id then
				reaper.ImGui_ListClipper_IncludeItemByIndex(clipper, index - 1)
				return
			end
		end
	end
	if reaper.ImGui_CreateListClipper and reaper.ImGui_ListClipper_Begin and reaper.ImGui_ListClipper_Step and reaper.ImGui_ListClipper_End then
		if row_clipper and reaper.ImGui_ValidatePtr and not reaper.ImGui_ValidatePtr(row_clipper, "ImGui_ListClipper*") then
			row_clipper = nil
		end
		if not row_clipper then
			row_clipper = reaper.ImGui_CreateListClipper(ctx)
		end
		local clipper = row_clipper
		reaper.ImGui_ListClipper_Begin(clipper, #drawn)
		if do_scroll then
			include_row(clipper, scroll_target)
		end
		include_row(clipper, command_open)
		while reaper.ImGui_ListClipper_Step(clipper) do
			local display_start, display_end = reaper.ImGui_ListClipper_GetDisplayRange(clipper)
			for index = (display_start or 0) + 1, display_end or 0 do
				local row = drawn[index]
				if row then
					draw_one(row)
				end
			end
		end
		reaper.ImGui_ListClipper_End(clipper)
	else
		for _, row in ipairs(drawn) do
			draw_one(row)
		end
	end
	reaper.ImGui_EndTable(ctx)
end

local function confirm_delete(ids)
	local count = ids and #ids or 0
	if count < 1 then
		return
	end
	local question = "Are you sure you want to delete this cue?"
	if count > 1 then
		question = "Are you sure you want to delete these " .. count .. " cues?"
	end
	local title = count > 1 and "Delete cues" or "Delete cue"
	if reaper.MB and reaper.MB(question, title, 4) == 6 then
		commit("TCM Delete", function()
			for _, id in ipairs(ids) do
				host.delete_cue(id)
				selected[id] = nil
			end
		end)
		if anchor and not selected[anchor] then
			anchor = nil
		end
	end
end

local function selected_ids(rows)
	local ids = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id and selected[row.marker_id] then
			ids[#ids + 1] = row.marker_id
		end
	end
	return ids
end

local function delete_chord()
	if block_shortcuts or row_menu_open then
		return false
	end
	if reaper.ImGui_IsAnyItemActive and reaper.ImGui_IsAnyItemActive(ctx) then
		return false
	end
	if not reaper.ImGui_IsKeyPressed or not reaper.ImGui_Key_Backspace then
		return false
	end
	if reaper.ImGui_IsWindowFocused then
		local flags = reaper.ImGui_FocusedFlags_RootAndChildWindows and reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not reaper.ImGui_IsWindowFocused(ctx, flags) then
			return false
		end
	end
	if not key_mod(reaper.ImGui_Mod_Ctrl) and not key_mod(reaper.ImGui_Mod_Super) then
		return false
	end
	return reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_Backspace(), false)
end

local function select_chord()
	if block_shortcuts or row_menu_open then
		return false
	end
	if reaper.ImGui_IsAnyItemActive and reaper.ImGui_IsAnyItemActive(ctx) then
		return false
	end
	if not reaper.ImGui_IsKeyPressed or not reaper.ImGui_Key_A then
		return false
	end
	if reaper.ImGui_IsWindowFocused then
		local flags = reaper.ImGui_FocusedFlags_RootAndChildWindows and reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
		if not reaper.ImGui_IsWindowFocused(ctx, flags) then
			return false
		end
	end
	if not key_mod(reaper.ImGui_Mod_Ctrl) and not key_mod(reaper.ImGui_Mod_Super) then
		return false
	end
	return reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_A(), false)
end

function row_menu_body(all_rows)
	local ids = view.menu_targets(menu_rows or all_rows, selected, menu_id)
	if reaper.ImGui_MenuItem(ctx, "Add above", "", false) then
		local time = view.insert_time(menu_rows or all_rows, menu_id, "above")
		local created = commit("TCM New cue", function()
			return host.insert_cue_at(menu_id, time)
		end)
		if created == false then
			notice = "The marker write failed."
		end
	end
	if reaper.ImGui_MenuItem(ctx, "Add below", "", false) then
		local time = view.insert_time(menu_rows or all_rows, menu_id, "below")
		local created = commit("TCM New cue", function()
			return host.insert_cue_at(menu_id, time)
		end)
		if created == false then
			notice = "The marker write failed."
		end
	end
	if reaper.ImGui_Separator then
		reaper.ImGui_Separator(ctx)
	end
	local menu_row = nil
	for _, row in ipairs(all_rows or {}) do
		if row.marker_id == menu_id then
			menu_row = row
		end
	end
	if menu_row and menu_row.link == "missing" then
		if reaper.ImGui_MenuItem(ctx, "Re-create marker", "", false) then
			local id = host.relink_cue(menu_id)
			if not id then
				notice = "The marker write failed."
			else
				notice = nil
			end
		end
	end
	if reaper.ImGui_MenuItem(ctx, "Delete", "", false) then
		confirm_delete(ids)
	end
	if reaper.ImGui_Separator then
		reaper.ImGui_Separator(ctx)
	end
	local current = 0
	for _, row in ipairs(all_rows or {}) do
		if row.marker_id == menu_id then
			current = row.cue_color or 0
		end
	end
	local picker_flags = color_picker_flags({ "NoLabel" })
	local grip = 8
	if reaper.ImGui_GetFrameHeight then
		grip = math.floor(reaper.ImGui_GetFrameHeight(ctx) * 0.5)
	end
	reaper.ImGui_Dummy(ctx, 1, grip)
	local changed, picked = reaper.ImGui_ColorPicker3(ctx, "##cue-color", edit_color(current ~= 0 and current or 0), picker_flags)
	reaper.ImGui_Dummy(ctx, 1, grip)
	if changed then
		local native = native_from_imgui(picked)
		begin_color_undo("cue-row")
		host.begin_batch()
		for _, id in ipairs(ids) do
			note_unlinked(host.set_cue_color(id, native))
		end
		host.end_batch()
	end
	if reaper.ImGui_Button(ctx, "Clear") then
		end_color_undo()
		commit("TCM Color", function()
			for _, id in ipairs(ids) do
				note_unlinked(host.set_cue_color(id, 0))
			end
		end)
	end
end

local theme_count = 0
local font_pushed = false
local window_open = false
local last_error = nil
local error_streak = 0

local function close_frame()
	if font_pushed then
		pcall(function()
			reaper.ImGui_PopFont(ctx)
		end)
		font_pushed = false
	end
	if window_open then
		pcall(function()
			reaper.ImGui_End(ctx)
		end)
		window_open = false
	end
	if theme_count > 0 then
		pcall(function()
			reaper.ImGui_PopStyleColor(ctx, theme_count)
		end)
		theme_count = 0
	end
end

local function loop()
	keyboard_scope(hold_keys or steal_keys, menu_keys)
	block_shortcuts = false
	theme_count = push_theme()
	reaper.ImGui_SetNextWindowDockID(ctx, 0, reaper.ImGui_Cond_Once())
	reaper.ImGui_SetNextWindowPos(ctx, 120, 80, reaper.ImGui_Cond_Once())
	reaper.ImGui_SetNextWindowSize(ctx, 1100, 680, reaper.ImGui_Cond_Once())
	local window_flags = 0
	if reaper.ImGui_WindowFlags_NoNavInputs then
		window_flags = reaper.ImGui_WindowFlags_NoNavInputs()
	end
	local visible, open = reaper.ImGui_Begin(ctx, "TCM Cues", true, window_flags)
	-- Begin returns true only while the window is expanded. This ReaImGui
	-- already closes a collapsed frame, so End runs only for that true return.
	window_open = visible == true
	if visible then
		if ui_font then
			reaper.ImGui_PushFont(ctx, ui_font, 16)
			font_pushed = true
		end
		local matches = host.project_matches()
		if not matches then
			flush_bound()
		end
		edits_allowed = matches
		if last_error then
			reaper.ImGui_Text(ctx, last_error)
			last_error = nil
		end
		if not edits_allowed then
			reaper.ImGui_Text(ctx, "This window edits " .. host.bound_label() .. ". Switch back to that project to edit.")
		end
		if notice then
			reaper.ImGui_Text(ctx, notice)
		end
		local ignored = host.duplicate_count()
		if ignored > 0 then
			local label = "1 ignored duplicate"
			if ignored ~= 1 then
				label = tostring(ignored) .. " ignored duplicates"
			end
			reaper.ImGui_Text(ctx, label)
		end
		local rows = host.list_cue_rows()
		list_rows = rows
		row_menu_open = false
		local position = host.play_position()
		local context = host.track_context()
		local executor = context and context.folder or ""
		local track_name = context and context.name or ""
		local marked = view.last_played(rows, position)
		local filtered = view.visible(rows, search_text, filter_executor, executor, filter_track, track_name)
		local follow_id = nil
		if edits_allowed then
			local selected_count, follow_ids = host.selected_cue_markers()
			follow_id = view.follow_marker(selected_count, follow_ids)
		end
		local follow_scroll = nil
		local follow_folder = nil
		if follow_id == nil then
			followed_marker = nil
		elseif follow_id ~= followed_marker and rows_have(filtered, follow_id) then
			followed_marker = follow_id
			follow_folder = view.folder_of(filtered, follow_id)
			selected = { [follow_id] = true }
			anchor = follow_id
			close_edits = true
			open_edit = nil
			follow_scroll = follow_id
		end
		if live and marked ~= nil then
			filtered = with_marked(filtered, rows, marked)
		end
		local rate = host.frame_rate()
		local frame = view.frame_index(rows, rate)
		local shown = frame
		if filtered ~= rows then
			shown = view.frame_index(filtered, rate)
		end
		local marked_row = marked and frame.at[marked] and frame.ordered[frame.at[marked]]
		local marked_folder = marked_row and marked_row.folder or ""
		local names = shown.folders
		if follow_scroll ~= nil then
			yielded_mark = marked
		elseif yielded_mark ~= nil and yielded_mark ~= marked then
			yielded_mark = nil
		end
		if layout == "tabs" then
			if follow_folder ~= nil then
				tab_name = follow_folder
			elseif live and marked_folder ~= "" and yielded_mark == nil then
				tab_name = marked_folder
			end
			local known = false
			for _, name in ipairs(names) do
				if name == tab_name then
					known = true
				end
			end
			if not known then
				tab_name = names[1]
			end
		end
		local displayed = filtered
		if layout == "tabs" then
			displayed = shown.by_folder[tab_name or ""] or {}
		end
		if not live then
			scrolled_mark = nil
			yielded_mark = nil
		end
		local scroll_target = marked
		local do_scroll = live and marked ~= nil and marked ~= scrolled_mark
		if follow_scroll ~= nil then
			do_scroll = true
			scroll_target = follow_scroll
		end

		ensure_frame_rate()
		icon_beside("search", "Search")
		reaper.ImGui_SetNextItemWidth(ctx, 180)
		local _, next_search = reaper.ImGui_InputText(ctx, "##Search", search_text)
		search_text = next_search
		reaper.ImGui_SetItemTooltip(ctx, "Search")
		reaper.ImGui_SameLine(ctx)
		filter_menu()
		toolbar_split()
		layout_button("liste", "List", "list")
		layout_button("neben", "Side by side", "columns")
		layout_button("tabs", "Tabs", "tabs")
		toolbar_split()
		live_button()
		jump_button()
		right_tools()
		local view_key = table.concat({
			tostring(layout),
			tostring(tab_name),
			tostring(search_text),
			filter_executor and "1" or "0",
			filter_track and "1" or "0",
			live and "1" or "0",
		}, "\0")
		if last_view_key and view_key ~= last_view_key then
			flush_bound()
		end
		last_view_key = view_key

		if layout == "neben" then
			local width = reaper.ImGui_GetContentRegionAvail(ctx)
			local count = #names
			if count == 0 then
				reaper.ImGui_Text(ctx, "")
			end
			for column, name in ipairs(names) do
				local column_width = count > 0 and (width / count) or width
				if reaper.ImGui_BeginChild(ctx, "col" .. name, column_width, 0) then
					executor_heading(frame, name, true)
					draw_rows(shown.by_folder[name] or {}, frame, "track", position, marked, do_scroll, scroll_target, "cues-" .. name)
					reaper.ImGui_EndChild(ctx)
				end
				if column < count then
					reaper.ImGui_SameLine(ctx)
				end
			end
		elseif layout == "tabs" then
			if reaper.ImGui_BeginTabBar(ctx, "executors") then
				for _, name in ipairs(names) do
					local flags = 0
					if live and name == marked_folder and reaper.ImGui_TabItemFlags_SetSelected then
						flags = reaper.ImGui_TabItemFlags_SetSelected()
					end
					local tab_colors = push_tab_color(executor_color_of(frame, name))
					if reaper.ImGui_BeginTabItem(ctx, name, nil, flags) then
						if tab_name ~= name then
							flush_bound()
							tab_name = name
						end
						executor_heading(frame, name, true)
						draw_rows(shown.by_folder[name] or {}, frame, "track", position, marked, do_scroll, scroll_target, "cues-tab-" .. name)
						reaper.ImGui_EndTabItem(ctx)
					end
					if tab_colors > 0 then
						reaper.ImGui_PopStyleColor(ctx, tab_colors)
					end
				end
				reaper.ImGui_EndTabBar(ctx)
			end
		else
			draw_rows(filtered, frame, true, position, marked, do_scroll, scroll_target, "cues")
		end
		settle_edits()
		if edits_allowed and menu_pending then
			reaper.ImGui_OpenPopup(ctx, "cue-row")
			menu_id = menu_pending
			menu_rows = menu_pending_rows
			menu_pending = nil
		end
		if edits_allowed and mark_popup(reaper.ImGui_BeginPopup(ctx, "cue-row")) then
			row_menu_open = true
			row_menu_body(list_rows)
			reaper.ImGui_EndPopup(ctx)
		end
		if not row_menu_open and color_undo == "cue-row" then
			end_color_undo()
		end
		if font_pushed then
			reaper.ImGui_PopFont(ctx)
			font_pushed = false
		end
		local was_holding = hold_keys
		menu_keys = block_shortcuts or row_menu_open
		hold_keys = menu_keys
		if reaper.ImGui_IsAnyItemActive and reaper.ImGui_IsAnyItemActive(ctx) then
			hold_keys = true
		end
		local focused = true
		if reaper.ImGui_IsWindowFocused then
			local flags = reaper.ImGui_FocusedFlags_RootAndChildWindows and reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
			focused = reaper.ImGui_IsWindowFocused(ctx, flags)
		end
		if edits_allowed and delete_chord() then
			confirm_delete(selected_ids(list_rows))
			hold_keys = true
			steal_keys = false
		elseif select_chord() then
			if layout == "tabs" then
				displayed = shown.by_folder[tab_name or ""] or {}
			end
			selected = view.select_all(displayed)
			anchor = view.first_shown(displayed)
			hold_keys = true
			steal_keys = false
		elseif edits_allowed and focused and not hold_keys and not was_holding then
			forward_main_shortcuts()
			steal_keys = true
		elseif focused and not hold_keys then
			steal_keys = true
		else
			steal_keys = false
		end
	end
	if not open then
		flush_bound()
		end_color_undo()
	end
	if window_open then
		reaper.ImGui_End(ctx)
		window_open = false
	end
	if theme_count > 0 then
		reaper.ImGui_PopStyleColor(ctx, theme_count)
		theme_count = 0
	end
	if open then
		reaper.defer(guarded)
	end
end

guarded = function()
	local ok, err = xpcall(loop, debug.traceback)
	if ok then
		error_streak = 0
		return
	end
	end_color_undo()
	close_frame()
	local message = tostring(err)
	last_error = message
	local folder = reaper.GetResourcePath() .. "/Scripts/TCM-UI"
	local file = io.open(folder .. "/tcm-cues-err.txt", "w")
	if file then
		file:write(message)
		file:close()
	end
	error_streak = error_streak + 1
	if error_streak >= 3 then
		if reaper.MB then
			reaper.MB("The cue list stopped.\n\n" .. message, "TCM-UI", 0)
		end
		return
	end
	reaper.defer(guarded)
end

reaper.defer(guarded)
