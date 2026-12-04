-- REAPER-backed storage and transport.
-- Loaded only from a script that REAPER runs.

local SECTION = "TCM-UI"
local SYNTAX_KEY = "syntax"
local colors = require("cue_color")
local frames = require("project_frame_rate")
local syntax = require("marker_syntax")
local buttons = require("theme_buttons")
local cue_fields = require("cue_fields")
local cue_links = require("cue_links")
local project_scan = require("project_scan")
local timeline = require("executor_timeline")
local fade_undo = require("fade_undo")
local tracks = require("executor_tracks")

local track_name = project_scan.track_name

local function track_mode(track, value)
	if value == nil then
		return tracks.read_mode(reaper, track)
	end
	tracks.write_mode(reaper, track, value)
end

local function read_markers(project)
	return project_scan.read_markers(project)
end

local function scan_project(project)
	local cues, items_by_key, folders, modes, program_item, moves = project_scan.scan(track_mode, project)
	local classed = cue_links.classify(cues, read_markers(project))
	local kept = {}
	local kept_items = {}
	for _, cue in ipairs(cues) do
		if cue.link == "ok" or cue.link == "missing" then
			kept[#kept + 1] = cue
			kept_items[cue.key] = items_by_key[cue.key]
		end
	end
	return kept, kept_items, folders, modes, program_item, classed.duplicates, classed.shared, moves
end

local function new()
	local host = {}
	local box = {
		snapshot = nil,
		batch = 0,
		structure_dirty = false,
		followed_state = nil,
		display_state = nil,
		display_written = {},
		hover_shown = false,
		fade_drag = nil,
		failed_notes = {},
		note_notice = nil,
	}
	local patched_theme = nil
	local theme_id_wait = 0
	local theme_tries = 0
	local theme_button_state = nil
	local bound_project = nil
	local bound_label = "project 0"

	local function project()
		return bound_project ~= nil and bound_project or 0
	end

	local function project_state()
		if reaper.GetProjectStateChangeCount then
			return reaper.GetProjectStateChangeCount(project())
		end
		return nil
	end

	local function restore_fields(cue, previous)
		if not cue or not previous then
			return
		end
		cue.command = previous.command or ""
		cue.cue_number = previous.cue_number or ""
		cue.cue_name = previous.cue_name or ""
		cue.cue_command = previous.cue_command or ""
		cue.fade = previous.fade or ""
		cue.delay = previous.delay or ""
	end

	local function rename_marker(cue)
		local marker = nil
		for _, candidate in ipairs(read_markers(project())) do
			if candidate.id == cue.marker_id then
				marker = candidate
				break
			end
		end
		if not marker then
			return false
		end
		local ok, name = syntax.write_for({
			executor = cue.folder or "",
			command = cue.command or "",
			cue_number = cue.cue_number or "",
			cue_name = cue.cue_name or "",
			cue_command = cue.cue_command or "",
			fade = cue.fade or "",
			delay = cue.delay or "",
		}, syntax.choice(host.get_ext(SYNTAX_KEY)))
		if not ok then
			return false
		end
		return host.set_marker(cue.marker_id, marker.pos, name, marker.color or 0) and true or false
	end

	local function set_take_line(item, cue)
		local take = reaper.GetActiveTake(item)
		if not take then
			return
		end
		reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", timeline.item_line(cue), true)
	end

	local function apply_note_moves(cues, items_by_key, moves)
		local cue_for_item = {}
		for _, cue in ipairs(cues) do
			local item = items_by_key[cue.key]
			if item then
				cue_for_item[item] = cue
			end
		end
		local pending = {}
		for _, move in ipairs(moves or {}) do
			local cue = cue_for_item[move.item]
			if cue then
				if box.failed_notes[move.item] == move.raw_notes then
					restore_fields(cue, move.previous)
					cue.link = "missing"
				else
					pending[#pending + 1] = { move = move, cue = cue }
				end
			end
		end
		if #pending == 0 then
			return
		end
		reaper.Undo_BeginBlock()
		local wrote_any = false
		for _, entry in ipairs(pending) do
			local move = entry.move
			local cue = entry.cue
			local ok = true
			if move.changed and cue.link == "ok" then
				ok = rename_marker(cue)
				if not ok then
					restore_fields(cue, move.previous)
					cue.link = "missing"
					box.failed_notes[move.item] = move.raw_notes
					box.note_notice = "The marker write failed."
				end
			end
			if ok then
				box.failed_notes[move.item] = nil
				if move.state ~= nil then
					reaper.GetSetMediaItemInfo_String(move.item, cue_fields.state_key, move.state, true)
				end
				if move.notes ~= nil then
					reaper.GetSetMediaItemInfo_String(move.item, "P_NOTES", move.notes, true)
				end
				if move.changed then
					set_take_line(move.item, cue)
				end
				wrote_any = true
			end
		end
		reaper.Undo_EndBlock("TCM Notes", -1)
		return wrote_any
	end

	local function capture()
		if box.snapshot and not box.structure_dirty and (box.batch > 0 or box.snapshot.state == project_state()) then
			return box.snapshot
		end
		box.structure_dirty = false
		local cues, items_by_key, folders, modes, program_item, duplicates, shared, moves = scan_project(project())
		if box.batch == 0 and host.allows_write() then
			apply_note_moves(cues, items_by_key, moves)
		end
		local markers = read_markers(project())
		local marker_by_id = {}
		for _, marker in ipairs(markers) do
			marker_by_id[marker.id] = marker
		end
		local cue_by_item = {}
		for _, cue in ipairs(cues) do
			local item = items_by_key[cue.key]
			if item ~= nil then
				cue_by_item[item] = cue.marker_id
			end
		end
		local ordered = {}
		for index, cue in ipairs(cues) do
			ordered[index] = cue
		end
		table.sort(ordered, function(left, right)
			local left_time = left.time or 0
			local right_time = right.time or 0
			if left_time ~= right_time then
				return left_time < right_time
			end
			return (left.marker_id or 0) < (right.marker_id or 0)
		end)
		box.snapshot = {
			state = project_state(),
			cues = cues,
			ordered = ordered,
			items_by_key = items_by_key,
			cue_by_item = cue_by_item,
			markers = markers,
			marker_by_id = marker_by_id,
			folders = folders,
			modes = modes or {},
			program_item = program_item,
			duplicates = duplicates or 0,
			shared = shared or {},
		}
		return box.snapshot
	end

	local function invalidate()
		if box.batch > 0 then
			return
		end
		box.snapshot = nil
	end

	local function remember_marker(id, pos, name, color)
		if not box.snapshot or id == nil then
			return
		end
		local marker = box.snapshot.marker_by_id and box.snapshot.marker_by_id[id]
		if marker then
			marker.pos = pos
			marker.name = name
			marker.color = color
			return
		end
		marker = { id = id, pos = pos, name = name, color = color }
		box.snapshot.markers[#box.snapshot.markers + 1] = marker
		if box.snapshot.marker_by_id then
			box.snapshot.marker_by_id[id] = marker
		end
	end

	function host.begin_batch()
		box.batch = box.batch + 1
		if box.snapshot and box.snapshot.state ~= project_state() then
			box.structure_dirty = true
		end
		capture()
	end

	function host.end_batch()
		box.batch = box.batch - 1
		if box.batch <= 0 then
			box.batch = 0
			box.snapshot = nil
		end
	end

	local flush_permit = false
	local fade_clock = 0

	function host.bind_project(handle, label)
		bound_project = handle
		if label and label ~= "" then
			bound_label = label
		end
	end

	function host.bound_label()
		return bound_label
	end

	function host.permit_flush(on)
		flush_permit = on and true or false
	end

	function host.project_matches()
		if bound_project == nil or not reaper.EnumProjects then
			return true
		end
		local active = reaper.EnumProjects(-1, "")
		return active == bound_project
	end

	function host.allows_write()
		if flush_permit then
			return true
		end
		return host.project_matches()
	end

	local function now_seconds()
		if reaper.time_precise then
			return reaper.time_precise()
		end
		fade_clock = fade_clock + 1
		return fade_clock / 30
	end

	local function refuse_write()
		return not host.allows_write()
	end

	function host.take_note_notice()
		local notice = box.note_notice
		box.note_notice = nil
		return notice
	end

	function host.get_ext(key)
		local found, value = reaper.GetProjExtState(project(), SECTION, key)
		if found == 1 or found == true then
			return value
		end
		return nil
	end

	function host.set_ext(key, value)
		if refuse_write() then
			return
		end
		reaper.SetProjExtState(project(), SECTION, key, value or "")
	end

	function host.list_markers()
		return capture().markers
	end

	function host.set_marker(id, pos, name, color)
		if refuse_write() then
			return
		end
		local wrote = reaper.SetProjectMarker3(project(), id, false, pos, 0, name, color or 0)
		if wrote then
			remember_marker(id, pos, name, color or 0)
		end
		invalidate()
		return wrote
	end

	function host.add_marker(pos, name, color)
		if refuse_write() then
			return
		end
		local id = reaper.AddProjectMarker2(project(), false, pos, 0, name, -1, color or 0)
		if type(id) ~= "number" or id < 0 then
			return nil
		end
		remember_marker(id, pos, name, color or 0)
		invalidate()
		return id
	end

	function host.is_playing()
		if reaper.GetPlayStateEx then
			return (reaper.GetPlayStateEx(project()) & 1) == 1
		end
		return (reaper.GetPlayState() & 1) == 1
	end

	function host.play_position()
		if reaper.GetPlayPositionEx then
			return reaper.GetPlayPositionEx(project())
		end
		return reaper.GetPlayPosition()
	end

	function host.edit_position()
		if reaper.GetCursorPositionEx then
			return reaper.GetCursorPositionEx(project())
		end
		return reaper.GetCursorPosition()
	end

	function host.set_edit_cursor(pos)
		if refuse_write() then
			return
		end
		if reaper.SetEditCurPos2 then
			reaper.SetEditCurPos2(project(), pos, true, false)
		else
			reaper.SetEditCurPos(pos, true, false)
		end
	end

	function host.jump_to(pos)
		if refuse_write() then
			return
		end
		if reaper.SetEditCurPos2 then
			reaper.SetEditCurPos2(project(), tonumber(pos) or 0, true, true)
		else
			reaper.SetEditCurPos(tonumber(pos) or 0, true, true)
		end
	end

	function host.project_state()
		return project_state()
	end

	function host.frame_rate()
		local rate = reaper.TimeMap_curFrameRate(project())
		return rate
	end

	function host.syntax()
		return syntax.choice(host.get_ext(SYNTAX_KEY))
	end

	function host.set_frame_rate(rate)
		if refuse_write() then
			return
		end
		local plan = frames.plan(rate)
		if not plan or not reaper.SNM_SetIntConfigVar then
			return false
		end
		reaper.SNM_SetIntConfigVar("projfrbase", plan.base)
		reaper.SNM_SetIntConfigVar("projtimemode2", plan.preset)
		reaper.SNM_SetIntConfigVar("projfrdrop", plan.drop)
		if reaper.UpdateTimeline then
			reaper.UpdateTimeline()
		end
		return true
	end

	function host.apply_executor_icons()
		tracks.show_folder_icons(reaper, capture().folders)
	end

	function host.toggle_executor_mode()
		if refuse_write() then
			return
		end
		local context = host.track_context()
		if not context or context.folder == "" then
			return nil
		end
		local track = nil
		for _, folder in ipairs(capture().folders) do
			if folder.name == context.folder then
				track = folder.track or reaper.GetTrack(project(), folder.index)
			end
		end
		if not track then
			return nil
		end
		local next_mode = tracks.toggle_mode(reaper, track)
		invalidate()
		return next_mode
	end

	function host.executor_names()
		local names = {}
		for _, folder in ipairs(capture().folders) do
			names[#names + 1] = folder.name
		end
		return names
	end

	function host.executor_color(folder_name)
		local track = tracks.folder_track(capture().folders, folder_name)
		if not track then
			return 0
		end
		return reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR")
	end

	function host.executor_mode(folder_name)
		local track = tracks.folder_track(capture().folders, folder_name)
		if not track then
			return "status"
		end
		return tracks.read_mode(reaper, track)
	end

	function host.set_executor_mode_at(folder_name, value)
		if refuse_write() then
			return
		end
		local track = tracks.folder_track(capture().folders, folder_name)
		if not track then
			return nil
		end
		tracks.write_mode(reaper, track, value)
		tracks.show_icon(reaper, track, value)
		invalidate()
		return value
	end

	function host.track_context()
		return tracks.context(reaper, capture().folders, track_name, project())
	end

	function host.list_cue_rows()
		return capture().ordered
	end

	function host.duplicate_count()
		return capture().duplicates or 0
	end

	local function script_command(fragment)
		if not reaper.CF_EnumerateActions then
			return nil
		end
		local index = 0
		while index < 20000 do
			local command, name = reaper.CF_EnumerateActions(0, index, "")
			if not command or command <= 0 then
				return nil
			end
			if type(name) == "string" and name:find(fragment, 1, true) then
				return command
			end
			index = index + 1
		end
		return nil
	end

	function host.theme_buttons_state()
		return theme_button_state
	end

	function host.theme_buttons_label()
		return buttons.state_text(theme_button_state)
	end

	function host.apply_theme_buttons()
		if not reaper.GetLastColorThemeFile then
			theme_button_state = "readonly"
			return theme_button_state
		end
		local path = reaper.GetLastColorThemeFile()
		if not path or path == "" then
			theme_button_state = "readonly"
			return theme_button_state
		end
		if buttons.bundle_theme(path) then
			theme_button_state = "bundle"
			return theme_button_state
		end
		local color_id = script_command("tcm-track-color.lua")
		local mode_id = script_command("tcm-executor-mode.lua")
		if not color_id or not mode_id then
			theme_button_state = "no-command-id"
			return nil
		end
		local root = tracks.source_root()
		local applied = buttons.apply_theme(
			path,
			color_id,
			mode_id,
			root .. "/icons/tcm_color.png",
			root .. "/icons/tcm_mode.png"
		)
		if applied == "active" and reaper.ThemeLayout_RefreshAll then
			reaper.ThemeLayout_RefreshAll()
		end
		theme_button_state = applied
		return applied
	end

	function host.follow_theme_buttons()
		if not reaper.GetLastColorThemeFile then
			return false
		end
		local path = reaper.GetLastColorThemeFile() or ""
		if path == patched_theme then
			return false
		end
		if theme_id_wait > 0 then
			theme_id_wait = theme_id_wait - 1
			return nil
		end
		local applied = host.apply_theme_buttons()
		if applied == nil then
			theme_tries = theme_tries + 1
			if theme_tries >= 20 then
				patched_theme = path
				return nil
			end
			theme_id_wait = 30
			return nil
		end
		theme_tries = 0
		patched_theme = path
		return applied
	end

	function host.remove_theme_buttons()
		if not reaper.GetLastColorThemeFile then
			return false
		end
		local path = reaper.GetLastColorThemeFile()
		if not path or path == "" then
			return false
		end
		local removed = buttons.remove_theme(path)
		patched_theme = nil
		theme_tries = 0
		if removed and reaper.ThemeLayout_RefreshAll then
			reaper.ThemeLayout_RefreshAll()
		end
		return removed
	end

	function host.set_child_track_color(folder_name, child_name, color)
		if refuse_write() then
			return
		end
		local track = tracks.child_track(reaper, capture().folders, folder_name, child_name)
		if not tracks.paint(reaper, track, colors.store_color(color)) then
			return false
		end
		invalidate()
		return true
	end

	function host.selected_track_color()
		local track = reaper.GetSelectedTrack and reaper.GetSelectedTrack(project(), 0) or nil
		return tracks.shown_color(reaper, track, colors.custom_color)
	end

	box.fade_drag = fade_undo.new()
	box.capture = capture
	box.invalidate = invalidate
	box.refuse_write = refuse_write
	box.now_seconds = now_seconds
	box.project_state = project_state
	box.project = project
	require("cue_items").attach(host, box)
	require("cue_edits").attach(host, box)
	return host
end

return {
	new = new,
	assign_tracks = project_scan.assign_tracks,
}
