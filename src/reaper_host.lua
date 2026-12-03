-- REAPER-backed storage and transport.
-- Loaded only from a script that REAPER runs.

local SECTION = "TCM-UI"
local SYNTAX_KEY = "syntax"
local timeline = require("executor_timeline")
local landing = require("marker_landing")
local editor = require("cue_editor")
local colors = require("cue_color")
local frames = require("project_frame_rate")
local syntax = require("marker_syntax")
local buttons = require("theme_buttons")
local cue_fields = require("cue_fields")
local cue_links = require("cue_links")
local project_scan = require("project_scan")
local arrange = require("arrange_follow")
local fade_undo = require("fade_undo")

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
end

local item_guid = project_scan.item_guid
local track_name = project_scan.track_name

local function notes_are_cue(fields)
	return cue_fields.is_cue(fields)
end

local function custom_color(value)
	return colors.custom_color(value)
end

local function store_color(color)
	return colors.store_color(color)
end

local MODE_STATE = "P_EXT:TCM_MODE"

local function write_cue_fields(item, fields, marker_id)
	cue_fields.write(item, fields, marker_id)
end

local function read_cue_fields(item)
	return cue_fields.read(item)
end

local function track_mode(track, value)
	if value == nil then
		local first, second = reaper.GetSetMediaTrackInfo_String(track, MODE_STATE, "", false)
		return timeline.mode_name(text_result(first, second))
	end
	reaper.GetSetMediaTrackInfo_String(track, MODE_STATE, timeline.mode_name(value), true)
end

local function source_root()
	local source = debug.getinfo(1, "S").source
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	source = source:gsub("\\", "/")
	local dir = source:match("^(.*)/") or "."
	return dir:match("^(.*)/[^/]+$") or dir
end

local function mode_icon_path(mode)
	return source_root() .. "/icons/" .. timeline.mode_icon(mode)
end

local function show_mode_icon(track, mode)
	local path = mode_icon_path(mode)
	local first, second = reaper.GetSetMediaTrackInfo_String(track, "P_ICON", "", false)
	if text_result(first, second) ~= path then
		reaper.GetSetMediaTrackInfo_String(track, "P_ICON", path, true)
	end
end

local fade_number = arrange.fade_number

local function program_end_from(item)
	if not item then
		return nil
	end
	local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION") or 0
	local length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0
	return position + length
end

local function lengths_for(cues, modes, ending)
	local groups = {}
	local order = {}
	for _, cue in ipairs(cues or {}) do
		local folder = cue.folder or ""
		if not groups[folder] then
			groups[folder] = {}
			order[#order + 1] = folder
		end
		local list = groups[folder]
		list[#list + 1] = cue
	end
	local by_key = {}
	for _, folder in ipairs(order) do
		local list = groups[folder]
		local mode = modes and modes[folder] or nil
		local planned = timeline.item_lengths(list, mode, ending)
		for index, cue in ipairs(list) do
			by_key[cue.key] = planned[index]
		end
	end
	return by_key
end

local function set_take_line(item, fields)
	local take = reaper.GetActiveTake(item)
	if take then
		reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", timeline.item_line(fields), true)
	end
end

local function set_item_length(item, length)
	local current = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0
	if math.abs(current - length) > 0.0005 then
		reaper.SetMediaItemInfo_Value(item, "D_LENGTH", length)
	end
end

local function set_item_fadein(item, fadein)
	local current = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN") or 0
	if math.abs(current - fadein) > 0.0005 then
		reaper.SetMediaItemInfo_Value(item, "D_FADEINLEN", fadein)
	end
	local auto = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN_AUTO")
	if auto ~= -1 then
		reaper.SetMediaItemInfo_Value(item, "D_FADEINLEN_AUTO", -1)
	end
end

local function name_track(track, name)
	reaper.GetSetMediaTrackInfo_String(track, "P_NAME", name, true)
end

local function read_markers()
	return project_scan.read_markers()
end

local function scan_project()
	local cues, items_by_key, folders, modes, program_item, moves = project_scan.scan(track_mode)
	local classed = cue_links.classify(cues, read_markers())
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

local function ensure_folder(entry)
	if not entry.create then
		return
	end
	local start = reaper.CountTracks(0)
	reaper.InsertTrackAtIndex(start, true)
	local folder = reaper.GetTrack(0, start)
	name_track(folder, entry.name)
	reaper.SetMediaTrackInfo_Value(folder, "I_FOLDERDEPTH", 1)
end

local function new()
	local host = {}
	local snapshot = nil
	local batch = 0
	local structure_dirty = false
	local followed_state = nil
	local patched_theme = nil
	local theme_id_wait = 0
	local display_state = nil
	local display_written = {}
	local hover_shown = false

	local function project_state()
		if reaper.GetProjectStateChangeCount then
			return reaper.GetProjectStateChangeCount(0)
		end
		return nil
	end

	local function capture()
		if snapshot and not structure_dirty and (batch > 0 or snapshot.state == project_state()) then
			return snapshot
		end
		structure_dirty = false
		local cues, items_by_key, folders, modes, program_item, duplicates, shared, moves = scan_project()
		if batch == 0 and moves and #moves > 0 then
			reaper.Undo_BeginBlock()
			for _, move in ipairs(moves) do
				if move.state ~= nil then
					reaper.GetSetMediaItemInfo_String(move.item, cue_fields.state_key, move.state, true)
				end
				if move.notes ~= nil then
					reaper.GetSetMediaItemInfo_String(move.item, "P_NOTES", move.notes, true)
				end
			end
			reaper.Undo_EndBlock("TCM Migrate", -1)
		end
		local markers = read_markers()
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
		snapshot = {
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
		return snapshot
	end

	local function invalidate()
		if batch > 0 then
			return
		end
		snapshot = nil
	end

	local function remember_marker(id, pos, name, color)
		if not snapshot or id == nil then
			return
		end
		local marker = snapshot.marker_by_id and snapshot.marker_by_id[id]
		if marker then
			marker.pos = pos
			marker.name = name
			marker.color = color
			return
		end
		marker = { id = id, pos = pos, name = name, color = color }
		snapshot.markers[#snapshot.markers + 1] = marker
		if snapshot.marker_by_id then
			snapshot.marker_by_id[id] = marker
		end
	end

	function host.begin_batch()
		batch = batch + 1
		if snapshot and snapshot.state ~= project_state() then
			structure_dirty = true
		end
		capture()
	end

	function host.end_batch()
		batch = batch - 1
		if batch <= 0 then
			batch = 0
			snapshot = nil
		end
	end

	local bound_project = nil
	local bound_label = "project 0"
	local flush_permit = false
	local fade_drag = fade_undo.new()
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

	function host.get_ext(key)
		local found, value = reaper.GetProjExtState(0, SECTION, key)
		if found == 1 or found == true then
			return value
		end
		return nil
	end

	function host.set_ext(key, value)
		if refuse_write() then
			return
		end
		reaper.SetProjExtState(0, SECTION, key, value or "")
	end

	function host.list_markers()
		return capture().markers
	end

	function host.set_marker(id, pos, name, color)
		if refuse_write() then
			return
		end
		local wrote = reaper.SetProjectMarker3(0, id, false, pos, 0, name, color or 0)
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
		local id = reaper.AddProjectMarker2(0, false, pos, 0, name, -1, color or 0)
		if type(id) ~= "number" or id < 0 then
			return nil
		end
		remember_marker(id, pos, name, color or 0)
		invalidate()
		return id
	end

	function host.is_playing()
		return (reaper.GetPlayState() & 1) == 1
	end

	function host.play_position()
		return reaper.GetPlayPosition()
	end

	function host.edit_position()
		return reaper.GetCursorPosition()
	end

	function host.set_edit_cursor(pos)
		if refuse_write() then
			return
		end
		reaper.SetEditCurPos(pos, true, false)
	end

	function host.jump_to(pos)
		if refuse_write() then
			return
		end
		reaper.SetEditCurPos(tonumber(pos) or 0, true, true)
	end

	function host.frame_rate()
		local rate = reaper.TimeMap_curFrameRate(0)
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

	local function live_item(item)
		if not item then
			return false
		end
		if reaper.ValidatePtr2 then
			return reaper.ValidatePtr2(0, item, "MediaItem*")
		end
		return true
	end

	local function apply_planned_lengths(snap, planned)
		for _, cue in ipairs(snap.cues) do
			local cue_item = snap.items_by_key[cue.key]
			local length = planned[cue.key]
			if live_item(cue_item) and length then
				local current = reaper.GetMediaItemInfo_Value(cue_item, "D_LENGTH") or 0
				if math.abs(current - length) > 0.0005 then
					local fadein = fade_number(cue.fade)
					if fadein > length then
						fadein = length
					end
					set_item_length(cue_item, length)
					set_item_fadein(cue_item, fadein)
					display_written[cue.key] = { length = length, fadein = fadein }
				end
			end
		end
	end

	local function drop_cue_from_snapshot(marker_id)
		if not snapshot or marker_id == nil then
			return
		end
		local next_cues = {}
		for _, cue in ipairs(snapshot.cues) do
			if cue.marker_id == marker_id then
				snapshot.items_by_key[cue.key] = nil
				display_written[cue.key] = nil
			else
				next_cues[#next_cues + 1] = cue
			end
		end
		snapshot.cues = next_cues
		local next_markers = {}
		for _, marker in ipairs(snapshot.markers) do
			if marker.id ~= marker_id then
				next_markers[#next_markers + 1] = marker
			end
		end
		snapshot.markers = next_markers
	end

	local function create_cue_item(track_index, position, fields)
		local track = reaper.GetTrack(0, track_index)
		local item = reaper.AddMediaItemToTrack(track)
		reaper.SetMediaItemInfo_Value(item, "D_POSITION", position)
		local take = reaper.AddTakeToMediaItem(item)
		if take then
			reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", timeline.item_line(fields), true)
		end
		write_cue_fields(item, fields, fields.marker_id)
		return item
	end

	local function plan_lengths(snap)
		return lengths_for(snap.cues, snap.modes, program_end_from(snap.program_item))
	end

	function host.add_cue_item(track_index, position, fields)
		if refuse_write() then
			return
		end
		if not fields or fields.marker_id == nil then
			return nil
		end
		local item = create_cue_item(track_index, position, fields)
		structure_dirty = true
		invalidate()
		local snap = capture()
		apply_planned_lengths(snap, plan_lengths(snap))
		return item_guid(item), reaper.GetMediaItemInfo_Value(item, "D_POSITION")
	end

	function host.land_markers()
		if refuse_write() then
			return
		end
		invalidate()
		local snap = capture()
		local linked = {}
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id ~= nil then
				linked[#linked + 1] = cue.marker_id
			end
		end
		local planned = landing.plan(snap.folders, snap.markers, linked)
		if #planned.items == 0 then
			return planned
		end
		local created = {}
		for _, track in ipairs(planned.tracks) do
			if track.create then
				created[#created + 1] = track.name
			end
			ensure_folder(track)
		end
		if reaper.TrackList_AdjustWindows then
			reaper.TrackList_AdjustWindows(false)
		end
		invalidate()
		local index_of = {}
		for _, folder in ipairs(capture().folders) do
			index_of[folder.name] = folder.index
		end
		for _, item in ipairs(planned.items) do
			local track_index = index_of[item.folder]
			if track_index ~= nil then
				create_cue_item(track_index, item.time, {
					command = item.command,
					cue_number = item.cue_number,
					cue_name = item.cue_name,
					cue_command = item.cue_command,
					fade = item.fade,
					delay = item.delay,
					marker_id = item.marker_id,
				})
			end
		end
		invalidate()
		local landed = capture()
		apply_planned_lengths(landed, plan_lengths(landed))
		invalidate()
		for _, name in ipairs(created) do
			for _, folder in ipairs(capture().folders) do
				if folder.name == name and #folder.children == 0 then
					local track = reaper.GetTrack(0, folder.index)
					if track then
						reaper.SetMediaTrackInfo_Value(track, "I_FOLDERDEPTH", 0)
					end
				end
			end
		end
		invalidate()
		return planned
	end

	function host.follow_marker_positions()
		if refuse_write() then
			return
		end
		local state = project_state()
		if followed_state ~= nil and followed_state == state then
			return {}
		end
		local snap = capture()
		local marker_colors = {}
		for _, marker in ipairs(snap.markers) do
			marker_colors[marker.id] = marker.color
		end
		local updates = arrange.marker_updates(snap.cues, snap.markers)
		for _, update in ipairs(updates) do
			host.set_marker(update.marker_id, update.time, update.name, marker_colors[update.marker_id] or 0)
		end
		followed_state = project_state()
		invalidate()
		return updates
	end

	function host.follow_cue_items()
		if refuse_write() then
			return
		end
		local now = now_seconds()
		local state = project_state()
		if display_state ~= nil and display_state == state then
			if fade_drag.step(false, now) == "end" and reaper.Undo_EndBlock then
				reaper.Undo_EndBlock("TCM Fade", -1)
			end
			return
		end
		local snap = capture()
		local ending = program_end_from(snap.program_item)
		local measured = {}
		for _, cue in ipairs(snap.cues) do
			local item = snap.items_by_key[cue.key]
			if item then
				measured[cue.key] = {
					length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0,
					fadein = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN") or 0,
				}
			end
		end
		local actions = arrange.item_steps(snap.cues, snap.modes, ending, measured, display_written)
		local fade_changed = false
		for _, action in ipairs(actions) do
			if action.write_fade then
				fade_changed = true
			end
		end
		local phase = fade_drag.step(fade_changed, now)
		if phase == "begin" and reaper.Undo_BeginBlock then
			reaper.Undo_BeginBlock()
		end
		for _, action in ipairs(actions) do
			local item = snap.items_by_key[action.key]
			if action.write_fade then
				local marker_id = action.step.marker_id
				if marker_id ~= nil then
					host.apply_cue_fields(marker_id, { fade = action.write_fade })
				end
			end
			set_item_length(item, action.step.length)
			set_item_fadein(item, action.step.fadein)
			display_written[action.key] = { length = action.step.length, fadein = action.step.fadein }
		end
		if phase == "end" and reaper.Undo_EndBlock then
			reaper.Undo_EndBlock("TCM Fade", -1)
		end
		host.apply_executor_icons()
		display_state = project_state()
	end

	function host.selected_cue_markers()
		if not reaper.CountSelectedMediaItems or not reaper.GetSelectedMediaItem then
			return 0, {}
		end
		local snap = capture()
		local count = reaper.CountSelectedMediaItems(0) or 0
		local ids = {}
		for index = 0, count - 1 do
			local item = reaper.GetSelectedMediaItem(0, index)
			local marker_id = item and snap.cue_by_item and snap.cue_by_item[item] or nil
			if marker_id ~= nil then
				ids[#ids + 1] = marker_id
			end
		end
		return count, ids
	end

	function host.apply_executor_icons()
		for _, folder in ipairs(capture().folders) do
			local track = reaper.GetTrack(0, folder.index)
			if track then
				show_mode_icon(track, track_mode(track))
			end
		end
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
				track = reaper.GetTrack(0, folder.index)
			end
		end
		if not track then
			return nil
		end
		local next_mode = timeline.toggled_mode(track_mode(track))
		track_mode(track, next_mode)
		show_mode_icon(track, next_mode)
		invalidate()
		return next_mode
	end

	function host.show_cue_hover()
		if not reaper.GetMousePosition or not reaper.GetItemFromPoint or not reaper.TrackCtl_SetToolTip then
			return
		end
		local x, y = reaper.GetMousePosition()
		local item = reaper.GetItemFromPoint(x, y, true)
		local cue = nil
		if item then
			local snap = capture()
			for _, candidate in ipairs(snap.cues) do
				if snap.items_by_key[candidate.key] == item then
					cue = candidate
					break
				end
			end
		end
		if not cue then
			if hover_shown then
				reaper.TrackCtl_SetToolTip("", x, y, true)
				hover_shown = false
			end
			return
		end
		reaper.TrackCtl_SetToolTip(arrange.hover_text(cue):gsub("%%", "%%%%"), x, y, true)
		hover_shown = true
	end

	local function cue_by_marker(marker_id)
		local snap = capture()
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id == marker_id then
				return cue, snap.items_by_key[cue.key]
			end
		end
		return nil, nil
	end

	local function marker_record(marker_id)
		local map = capture().marker_by_id
		if not map then
			return nil
		end
		return map[marker_id]
	end

	function host.set_syntax(value)
		if refuse_write() then
			return
		end
		if value ~= "ma2" and value ~= "ma3" then
			return false
		end
		host.set_ext(SYNTAX_KEY, value)
		local rows = {}
		for _, cue in ipairs(capture().cues) do
			rows[#rows + 1] = {
				cue = true,
				id = cue.marker_id,
				executor = cue.folder,
				command = cue.command,
				cue_number = cue.cue_number,
				cue_name = cue.cue_name,
				cue_command = cue.cue_command,
				fade = cue.fade,
				delay = cue.delay,
			}
		end
		for _, row in ipairs(syntax.plan_switch(rows, value)) do
			local marker = row.id and marker_record(row.id) or nil
			if marker then
				host.set_marker(row.id, marker.pos, row.name, marker.color or 0)
			end
		end
		invalidate()
		return true
	end

	function host.track_context()
		local track = reaper.GetSelectedTrack(0, 0)
		if not track then
			return nil
		end
		for _, folder in ipairs(capture().folders) do
			if folder.track == track then
				return { name = folder.name, folder = folder.name, index = folder.index }
			end
			for _, child in ipairs(folder.children or {}) do
				if child.track == track then
					return { name = child.name, folder = folder.name, index = child.index }
				end
			end
		end
		local count = reaper.CountTracks(0)
		for index = 0, count - 1 do
			if reaper.GetTrack(0, index) == track then
				return { name = track_name(track), folder = "", index = index }
			end
		end
		return nil
	end

	local function executor_cues(folder)
		if folder == nil or folder == "" then
			return nil
		end
		local rows = {}
		for _, cue in ipairs(capture().cues) do
			if (cue.folder or "") == folder then
				rows[#rows + 1] = cue
			end
		end
		return rows
	end

	function host.create_cue_at_cursor()
		if refuse_write() then
			return
		end
		local context = host.track_context()
		local cues = context and executor_cues(context.folder) or nil
		local planned = editor.plan_new(context, reaper.GetCursorPosition(), host.syntax(), cues)
		if not planned or not context then
			return nil
		end
		local executor_color = 0
		if context.folder ~= "" then
			for _, folder in ipairs(capture().folders) do
				if folder.name == context.folder then
					local track = reaper.GetTrack(0, folder.index)
					executor_color = custom_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
				end
			end
		end
		local marker_id = host.add_marker(planned.time, planned.marker_name, colors.shown(0, executor_color))
		if marker_id == nil then
			return false
		end
		local fields = {
			command = planned.fields.command,
			cue_number = planned.fields.cue_number,
			cue_name = planned.fields.cue_name,
			cue_command = planned.fields.cue_command,
			fade = planned.fields.fade,
			delay = planned.fields.delay,
			marker_id = marker_id,
		}
		host.add_cue_item(context.index, planned.time, fields)
		return {
			marker_id = marker_id,
			name = planned.marker_name,
			time = planned.time,
			cue_number = planned.fields.cue_number,
		}
	end

	function host.list_cue_rows()
		return capture().ordered
	end

	function host.duplicate_count()
		return capture().duplicates or 0
	end

	local function unlinked(marker_id)
		return { accepted = false, reason = "unlinked", marker_id = marker_id }
	end

	function host.apply_cue_fields(marker_id, patch)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local edited = editor.edit_fields(cue, patch, marker_id, marker.name or "", host.syntax())
		if not edited.accepted then
			return edited
		end
		local wrote = host.set_marker(marker_id, marker.pos, edited.name, marker.color or 0)
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if edited.fields then
			cue.command = edited.fields.command
			cue.cue_number = edited.fields.cue_number
			cue.cue_name = edited.fields.cue_name
			cue.cue_command = edited.fields.cue_command
			cue.fade = edited.fields.fade
			cue.delay = edited.fields.delay
		end
		if item then
			write_cue_fields(item, edited.fields, marker_id)
			set_take_line(item, edited.fields)
		end
		invalidate()
		return edited
	end

	function host.rename_cues(cues, text, interval)
		if refuse_write() then
			return
		end
		local planned = editor.rename(cues, text, interval)
		host.begin_batch()
		for _, row in ipairs(planned) do
			if row.marker_id ~= nil then
				host.apply_cue_fields(row.marker_id, { cue_name = row.cue_name })
			end
		end
		host.end_batch()
		return planned
	end

	function host.number_cues(cues, syntax)
		if refuse_write() then
			return
		end
		local planned = editor.number_cues(cues, syntax)
		host.begin_batch()
		for _, row in ipairs(planned) do
			if row.marker_id ~= nil then
				host.apply_cue_fields(row.marker_id, { cue_number = row.cue_number })
			end
		end
		host.end_batch()
		return planned
	end

	function host.set_cue_color(marker_id, color)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local stored = store_color(color)
		local wrote = host.set_marker(marker_id, marker.pos, marker.name, colors.shown(stored, cue.executor_color))
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if item then
			reaper.SetMediaItemInfo_Value(item, "I_CUSTOMCOLOR", stored)
		end
		return true
	end

	function host.set_executor_color(folder_name, color)
		if refuse_write() then
			return
		end
		local stored = store_color(color)
		local track = nil
		for _, folder in ipairs(capture().folders) do
			if folder.name == folder_name then
				track = folder.track
			end
		end
		if not track or folder_name == "" then
			return false
		end
		host.begin_batch()
		reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", stored)
		local snap = capture()
		for _, cue in ipairs(snap.cues) do
			if cue.folder == folder_name and (cue.cue_color or 0) == 0 and cue.marker_id then
				local marker = snap.marker_by_id and snap.marker_by_id[cue.marker_id]
				if marker then
					host.set_marker(cue.marker_id, marker.pos, marker.name, colors.shown(0, stored))
				end
			end
		end
		host.end_batch()
		invalidate()
		return true
	end

	function host.set_child_track_color(folder_name, child_name, color)
		if refuse_write() then
			return
		end
		if folder_name == "" or child_name == "" then
			return false
		end
		local track = nil
		for _, folder in ipairs(capture().folders) do
			if folder.name == folder_name then
				for _, child in ipairs(folder.children or {}) do
					if child.name == child_name then
						track = reaper.GetTrack(0, child.index)
					end
				end
			end
		end
		if not track then
			return false
		end
		reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", store_color(color))
		invalidate()
		return true
	end

	function host.selected_track_color()
		local track = reaper.GetSelectedTrack(0, 0)
		if not track then
			return 0
		end
		return custom_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
	end

	function host.set_selected_track_color(color)
		if refuse_write() then
			return
		end
		local context = host.track_context()
		if not context then
			return false
		end
		if context.folder ~= "" then
			local folder_index = nil
			for _, folder in ipairs(capture().folders) do
				if folder.name == context.folder then
					folder_index = folder.index
				end
			end
			if folder_index ~= nil and context.index == folder_index then
				return host.set_executor_color(context.folder, color)
			end
			return host.set_child_track_color(context.folder, context.name, color)
		end
		local track = reaper.GetSelectedTrack(0, 0)
		if not track then
			return false
		end
		reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", store_color(color))
		invalidate()
		return true
	end

	function host.insert_cue_at(marker_id, time)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or not item or time == nil then
			return nil
		end
		local track = reaper.GetMediaItem_Track(item)
		if not track then
			return nil
		end
		local track_index
		for index = 0, reaper.CountTracks(0) - 1 do
			if reaper.GetTrack(0, index) == track then
				track_index = index
				break
			end
		end
		if track_index == nil then
			return nil
		end
		local name = track_name(track)
		if name == "" then
			name = cue.folder ~= "" and cue.folder or "Track"
		end
		local folder = cue.folder or ""
		local planned = editor.plan_new({ name = name, folder = folder }, time, host.syntax(), executor_cues(folder))
		if not planned then
			return nil
		end
		local created = host.add_marker(planned.time, planned.marker_name, colors.shown(0, cue.executor_color or 0))
		if created == nil then
			return false
		end
		host.add_cue_item(track_index, planned.time, {
			command = planned.fields.command,
			cue_number = planned.fields.cue_number,
			cue_name = planned.fields.cue_name,
			cue_command = planned.fields.cue_command,
			fade = planned.fields.fade,
			delay = planned.fields.delay,
			marker_id = created,
		})
		if reaper.UpdateArrange then
			reaper.UpdateArrange()
		end
		return created
	end

	function host.delete_cue(marker_id)
		if refuse_write() then
			return
		end
		local snap = capture()
		local keep_marker = snap.shared and snap.shared[marker_id]
		local _, item = cue_by_marker(marker_id)
		if item then
			local track = reaper.GetMediaItem_Track(item)
			if track then
				reaper.DeleteTrackMediaItem(track, item)
			end
		end
		if marker_id ~= nil and not keep_marker then
			reaper.DeleteProjectMarker(0, marker_id, false)
		end
		if batch > 0 then
			drop_cue_from_snapshot(marker_id)
		else
			invalidate()
		end
		local snap = capture()
		apply_planned_lengths(snap, plan_lengths(snap))
		if reaper.UpdateArrange then
			reaper.UpdateArrange()
		end
		return true
	end

	function host.apply_cue_time(marker_id, time)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local planned = editor.move_time(marker_id, marker.name or "", time)
		local wrote = host.set_marker(marker_id, planned.time, planned.name, marker.color or 0)
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if item then
			reaper.SetMediaItemInfo_Value(item, "D_POSITION", planned.time)
		end
		invalidate()
		return planned
	end

	function host.relink_cue(marker_id)
		if refuse_write() then
			return nil
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or not item or cue.link == "ok" then
			return nil
		end
		local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION") or cue.time or 0
		local name_fields = {
			executor = cue.folder or "",
			command = cue.command or "",
			cue_number = cue.cue_number or "",
			cue_name = cue.cue_name or "",
			cue_command = cue.cue_command or "",
			fade = cue.fade or "",
			delay = cue.delay or "",
		}
		local named, name = syntax.write_for(name_fields, host.syntax())
		if not named then
			name = cue.cue_name or ""
		end
		reaper.Undo_BeginBlock()
		local id = host.add_marker(position, name, colors.shown(cue.cue_color or 0, cue.executor_color or 0))
		if id == nil then
			reaper.Undo_EndBlock("TCM Re-create marker", -1)
			return nil
		end
		write_cue_fields(item, {
			command = name_fields.command,
			cue_number = name_fields.cue_number,
			cue_name = name_fields.cue_name,
			cue_command = name_fields.cue_command,
			fade = name_fields.fade,
			delay = name_fields.delay,
		}, id)
		reaper.Undo_EndBlock("TCM Re-create marker", -1)
		invalidate()
		return id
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

	function host.apply_theme_buttons()
		if not reaper.GetLastColorThemeFile then
			return false
		end
		local path = reaper.GetLastColorThemeFile()
		if not path or path == "" or buttons.bundle_theme(path) then
			return false
		end
		local color_id = script_command("tcm-track-color.lua")
		local mode_id = script_command("tcm-executor-mode.lua")
		if not color_id or not mode_id then
			return nil
		end
		local root = source_root()
		local applied = buttons.apply_theme(
			path,
			color_id,
			mode_id,
			root .. "/icons/tcm_color.png",
			root .. "/icons/tcm_mode.png"
		)
		if applied and reaper.ThemeLayout_RefreshAll then
			reaper.ThemeLayout_RefreshAll()
		end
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
			theme_id_wait = 30
			return nil
		end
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
		if removed and reaper.ThemeLayout_RefreshAll then
			reaper.ThemeLayout_RefreshAll()
		end
		return removed
	end

	return host
end

return {
	new = new,
	assign_tracks = project_scan.assign_tracks,
}
