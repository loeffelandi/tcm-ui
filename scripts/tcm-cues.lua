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
local marker_landing = require("marker_landing")
local window_state = require("cue_window.state")
local state = window_state.new()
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
if reaper.ImGui_SetConfigVar and reaper.ImGui_ConfigVar_NavCaptureKeyboard then
	reaper.ImGui_SetConfigVar(ctx, reaper.ImGui_ConfigVar_NavCaptureKeyboard(), 0)
end

local ui_font = reaper.ImGui_CreateFont("sans-serif")
if ui_font then
	reaper.ImGui_Attach(ctx, ui_font)
end

local theme = require("cue_window.theme")
local input = require("cue_window.input")
local editing = require("cue_window.editing")
local toolbar = require("cue_window.toolbar")
local executor = require("cue_window.executor")
local menus = require("cue_window.menus")
local grid = require("cue_window.table")
local profile = require("cue_window.profile")
local redraw = require("cue_window.redraw")
local samples = profile.new()
local gate = redraw.new()
local ui = {
	reaper = reaper,
	ctx = ctx,
	host = host,
	view = view,
	editor = editor,
	frames = frames,
	chrome = chrome,
	state = state,
	roles = chrome.colors({}),
	theme = theme,
	input = input,
	edits = edits,
	undo = undo,
	edit_color = edit_color,
	native_from_imgui = native_from_imgui,
	buffers = {},
	opened_with = {},
	active = {},
	edit_field = {},
	edit_session = {},
	field_apply = {},
	close_edits = false,
	open_edit = nil,
	block_shortcuts = false,
	color_undo = nil,
	list_rows = nil,
	row_menu_open = false,
}

local function mark_popup(open)
	if open then
		ui.block_shortcuts = true
	end
	return open
end
ui.mark_popup = mark_popup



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
ui.commit = commit



local font_pushed = false
local window_open = false
local last_error = nil
local error_streak = 0
local focus_requested = false
local dock_latched = false
local markers_opened = false

local function close_frame()
	host.close_fade_undo()
	menus.end_color_undo(ui)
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
	theme.pop(ui)
end

local function stamp()
	if reaper.time_precise then
		return reaper.time_precise()
	end
	return 0
end

local function dump_profile()
	local folder = reaper.GetResourcePath() .. "/Scripts/TCM-UI"
	local file = io.open(folder .. "/tcm-cues-profile.txt", "w")
	if not file then
		return
	end
	file:write(profile.report(samples))
	file:write("\n")
	file:close()
end

local function loop()
	local run_markers
	markers_opened, run_markers = marker_landing.open_once(markers_opened, host.project_matches())
	if run_markers then
		host.place_unlinked_markers()
	end
	local playing = host.is_playing()
	local read_clock = playing or state.live
	local position = nil
	local rows = nil
	local marked = nil
	if read_clock then
		position = host.play_position()
		rows = host.list_cue_rows()
		marked = view.last_played(rows, position)
	end
	local sample = redraw.observe(reaper, gate, {
		now = stamp(),
		playing = playing,
		live = state.live,
		playhead = position,
		state_count = host.project_state(),
		popup = menu_keys or ui.block_shortcuts,
		text = hold_keys,
		fade = playing and view.fade_active(rows, marked, position),
		input = false,
	})
	if not redraw.wants(gate, sample) then
		if not dock_latched then
			if redraw.keep(reaper, ctx) then
				host.follow_cue_items()
				reaper.defer(guarded)
			end
			return
		end
	end
	input.scope(ui, hold_keys or steal_keys, menu_keys)
	ui.block_shortcuts = false
	theme.push(ui)
	if not dock_latched then
		dock_latched = true
		reaper.ImGui_SetNextWindowDockID(ctx, window_state.bottom_dock_id(reaper.DockGetPosition), reaper.ImGui_Cond_Always())
	end
	if not focus_requested then
		focus_requested = true
		if reaper.ImGui_SetNextWindowFocus then
			reaper.ImGui_SetNextWindowFocus(ctx)
		end
	end
	local window_flags = 0
	if reaper.ImGui_WindowFlags_NoNavInputs then
		window_flags = reaper.ImGui_WindowFlags_NoNavInputs()
	end
	local visible, open = reaper.ImGui_Begin(ctx, "TCM Cues", true, window_flags)
	-- A false Begin still pushes the window, so End runs when it is collapsed.
	window_open = true
	if visible then
		if ui_font then
			reaper.ImGui_PushFont(ctx, ui_font, 16)
			font_pushed = true
		end
		local matches = host.project_matches()
		if not matches then
			editing.flush_bound(ui)
		end
		state.edits_allowed = matches
		last_error = toolbar.status(ui, last_error)
		if not rows then
			rows = host.list_cue_rows()
		end
		local t_rows = stamp()
		ui.list_rows = rows
		editing.prune(ui, rows)
		local note_notice = host.take_note_notice and host.take_note_notice()
		if note_notice then
			state.notice = note_notice
		end
		ui.row_menu_open = false
		if not read_clock then
			position = nil
			marked = nil
		end
		local context = host.track_context()
		local executor_name = context and context.folder or ""
		local track_name = context and context.name or ""
		local state_count = host.project_state()
		local filtered = view.visible(rows, state.search_text, state.filter_executor, executor_name, state.filter_track, track_name, state_count)
		local marked_visible = marked ~= nil and grid.rows_have(ui, filtered, marked)
		local follow_id = nil
		if state.edits_allowed then
			local selected_count, follow_ids = host.selected_cue_markers()
			follow_id = view.follow_marker(selected_count, follow_ids)
		end
		local follow_scroll = nil
		local follow_folder = nil
		if follow_id == nil then
			state.followed_marker = nil
		elseif follow_id ~= state.followed_marker and grid.rows_have(ui, filtered, follow_id) then
			state.followed_marker = follow_id
			follow_folder = view.folder_of(filtered, follow_id)
			state.selected = { [follow_id] = true }
			state.anchor = follow_id
			ui.close_edits = true
			ui.open_edit = nil
			follow_scroll = follow_id
		end
		if state.live and marked ~= nil then
			filtered = grid.with_marked(ui, filtered, rows, marked)
		end
		local rate = host.frame_rate()
		local frame = view.frame_index(rows, rate, state_count)
		local shown = view.shown_index(frame, filtered, rate, state_count)
		local t_index = stamp()
		ui.clashes = view.time_clashes(rows, rate, state_count, state.live)
		local t_clash = stamp()
		ui.frame_targets = window_state.frame_targets(state, frame)
		local marked_row = marked and frame.at[marked] and frame.ordered[frame.at[marked]]
		local marked_folder = marked_row and marked_row.folder or ""
		local names = shown.folders
		if follow_scroll ~= nil then
			state.yielded_mark = marked
		elseif state.yielded_mark ~= nil and state.yielded_mark ~= marked then
			state.yielded_mark = nil
		end
		local forced = nil
		if state.layout == "tabs" then
			local chase_folder = marked_visible and marked_folder or ""
			forced = window_state.forced_tab(true, state.live, state.chase_tabs, state.yielded_mark ~= nil, chase_folder, follow_folder)
			if forced ~= nil then
				state.tab_name = forced
			end
			local known = false
			for _, name in ipairs(names) do
				if name == state.tab_name then
					known = true
				end
			end
			if not known then
				state.tab_name = names[1]
				forced = nil
			end
		end
		local displayed = filtered
		if state.layout == "tabs" then
			displayed = shown.by_folder[state.tab_name or ""] or {}
		end
		if not state.live then
			state.scrolled_mark = nil
			state.yielded_mark = nil
		end
		local scroll_target = marked
		local do_scroll = state.live and marked ~= nil and marked ~= state.scrolled_mark
		if follow_scroll ~= nil then
			do_scroll = true
			scroll_target = follow_scroll
		end

		ui.popup_held = menu_keys
		toolbar.draw(ui)
		grid.layout(ui, {
			names = names,
			frame = frame,
			by_folder = shown.by_folder,
			filtered = filtered,
			position = position,
			marked = marked,
			do_scroll = do_scroll,
			scroll_target = scroll_target,
			marked_folder = marked_folder,
			forced_tab = forced,
		})
		local t_draw = stamp()
		editing.settle(ui)
		if state.edits_allowed and state.menu_pending then
			reaper.ImGui_OpenPopup(ctx, "cue-row")
			state.menu_id = state.menu_pending
			state.menu_rows = state.menu_pending_rows
			state.menu_pending = nil
		end
		if state.edits_allowed and mark_popup(reaper.ImGui_BeginPopup(ctx, "cue-row")) then
			ui.row_menu_open = true
			menus.row(ui, ui.list_rows)
			reaper.ImGui_EndPopup(ctx)
		end
		if not ui.row_menu_open and ui.color_undo == "cue-row" then
			menus.end_color_undo(ui)
		end
		menus.color_frame(ui)
		menus.move_frame(ui)
		if font_pushed then
			reaper.ImGui_PopFont(ctx)
			font_pushed = false
		end
		local was_holding = hold_keys
		menu_keys = ui.block_shortcuts or ui.row_menu_open
		hold_keys = menu_keys
		if reaper.ImGui_IsAnyItemActive and reaper.ImGui_IsAnyItemActive(ctx) then
			hold_keys = true
		end
		local focused = true
		if reaper.ImGui_IsWindowFocused then
			local flags = reaper.ImGui_FocusedFlags_RootAndChildWindows and reaper.ImGui_FocusedFlags_RootAndChildWindows() or 0
			focused = reaper.ImGui_IsWindowFocused(ctx, flags)
		end
		if state.edits_allowed and menus.delete_chord(ui) then
			menus.confirm_delete(ui, menus.selected_ids(ui, ui.list_rows))
			hold_keys = true
			steal_keys = false
		elseif menus.select_chord(ui) then
			if state.layout == "tabs" then
				displayed = shown.by_folder[state.tab_name or ""] or {}
			end
			state.selected = view.select_all(displayed)
			state.anchor = view.first_shown(displayed)
			hold_keys = true
			steal_keys = false
		elseif menus.escape_chord(ui) then
			window_state.clear(state)
			hold_keys = true
			steal_keys = false
		elseif focused and not hold_keys and not was_holding then
			input.forward(ui)
			steal_keys = true
		elseif focused and not hold_keys then
			steal_keys = true
		else
			steal_keys = false
		end
		if reaper.ImGui_GetWindowWidth and reaper.ImGui_GetWindowHeight then
			local dock = reaper.ImGui_GetWindowDockID and reaper.ImGui_GetWindowDockID(ctx) or 0
			redraw.note_window(gate, reaper.ImGui_GetWindowWidth(ctx), reaper.ImGui_GetWindowHeight(ctx), dock)
		end
		if focused and reaper.ImGui_IsKeyPressed and reaper.ImGui_Key_F12 and reaper.ImGui_IsKeyPressed(ctx, reaper.ImGui_Key_F12(), false) then
			dump_profile()
			hold_keys = true
		end
		local t_end = stamp()
		profile.push(samples, state.layout, {
			index = t_index - t_rows,
			clashes = t_clash - t_index,
			draw = t_draw - t_clash,
			tail = t_end - t_draw,
			total = t_end - t_rows,
		})
	end
	if not open then
		editing.flush_bound(ui)
		menus.end_color_undo(ui)
		host.close_fade_undo()
	end
	if window_open then
		reaper.ImGui_End(ctx)
		window_open = false
	end
	theme.pop(ui)
	host.follow_cue_items()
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
	menus.end_color_undo(ui)
	host.close_fade_undo()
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

reaper.atexit(function()
	host.close_fade_undo()
	menus.end_color_undo(ui)
end)

host.enable_overlap_offset()
reaper.defer(guarded)
