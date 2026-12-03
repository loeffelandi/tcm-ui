-- REAPER-backed storage and transport for the session.
-- Loaded only from a script that REAPER runs.

local SECTION = "TCM-UI"
local OWNED_KEY = "executor-markers"
local SYNTAX_KEY = "syntax"
local timeline = require("executor_timeline")
local landing = require("marker_landing")
local editor = require("cue_editor")
local colors = require("cue_color")
local frames = require("project_frame_rate")
local syntax = require("marker_syntax")

local pointers = {}

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
end

local function item_guid(item)
	local first, second = reaper.GetSetMediaItemInfo_String(item, "GUID", "", false)
	local guid = text_result(first, second)
	if guid ~= "" then
		return guid
	end
	return tostring(item)
end

local function track_name(track)
	local first, second = reaper.GetTrackName(track)
	local name = text_result(first, second)
	if name ~= "" then
		return name
	end
	return ""
end

local function source_is_video(take)
	if not take then
		return false
	end
	local source = reaper.GetMediaItemTake_Source(take)
	if not source or not reaper.GetMediaSourceType then
		return false
	end
	local first, second = reaper.GetMediaSourceType(source, "")
	local kind = type(second) == "string" and second or first
	return kind == "VIDEO"
end

local function read_peaks(item, range_start, range_len)
	local take = reaper.GetActiveTake(item)
	if not take or reaper.TakeIsMIDI(take) then
		return {}
	end
	local source = reaper.GetMediaItemTake_Source(take)
	local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION") or 0
	local length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0
	local offset = 0
	if reaper.GetMediaItemTakeInfo_Value then
		offset = reaper.GetMediaItemTakeInfo_Value(take, "D_STARTOFFS") or 0
	end
	if not source or length <= 0 then
		return {}
	end
	local from = position
	local to = position + length
	if range_start and range_len and range_len > 0 then
		from = math.max(from, range_start)
		to = math.min(to, range_start + range_len)
	end
	if to <= from then
		return {}
	end
	if reaper.PCM_Source_BuildPeaks then
		reaper.PCM_Source_BuildPeaks(source, 0)
	end
	-- A single query across the whole item returns nothing. Short blocks do.
	local rate = 40
	local block = 16
	local buf = reaper.new_array(block * 2)
	local peaks = {}
	local time = (from - position) + offset
	local stop = (to - position) + offset
	while time < stop - 0.0001 and #peaks < 700 do
		local count = reaper.PCM_Source_GetPeaks(source, rate, time, 1, block, 0, buf)
		count = math.floor(tonumber(count) or 0)
		if count < 0 then
			count = 0
		end
		count = count & 0xFFFFF
		if count <= 0 then
			break
		end
		local n = math.min(count, block)
		for i = 1, n do
			peaks[#peaks + 1] = math.abs(buf[i] or 0)
		end
		time = time + n / rate
	end
	return peaks, from, to - from
end

local function list_items()
	pointers = {}
	local list = {}
	local count = reaper.CountTracks(0)
	for index = 0, count - 1 do
		local track = reaper.GetTrack(0, index)
		local name = track_name(track)
		local items = reaper.CountTrackMediaItems(track)
		for item_index = 0, items - 1 do
			local item = reaper.GetTrackMediaItem(track, item_index)
			local take = reaper.GetActiveTake(item)
			local guid = item_guid(item)
			pointers[guid] = item
			list[#list + 1] = {
				id = guid,
				track = name,
				video = source_is_video(take),
				position = reaper.GetMediaItemInfo_Value(item, "D_POSITION"),
				length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH"),
			}
		end
	end
	return list
end

local function selected_item()
	local item = reaper.GetSelectedMediaItem(0, 0)
	if not item then
		return nil
	end
	local guid = item_guid(item)
	pointers[guid] = item
	local take = reaper.GetActiveTake(item)
	local track = reaper.GetMediaItemTrack(item)
	return {
		id = guid,
		track = track and track_name(track) or "",
		video = source_is_video(take),
		position = reaper.GetMediaItemInfo_Value(item, "D_POSITION"),
		length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH"),
	}
end

local function peaks_for(record, range_start, range_len)
	if not record then
		return {}
	end
	local item = pointers[record.id]
	if not item then
		return {}
	end
	return read_peaks(item, range_start, range_len)
end

local NOTE_KEYS = { "command", "cue_number", "cue_name", "cue_command", "fade", "delay" }

local function encode_notes(fields, marker_id)
	local lines = {}
	if marker_id ~= nil then
		lines[#lines + 1] = "marker=" .. tostring(marker_id)
	end
	for _, key in ipairs(NOTE_KEYS) do
		local value = tostring(fields[key] or ""):gsub("\n", " ")
		lines[#lines + 1] = key .. "=" .. value
	end
	return table.concat(lines, "\n")
end

local function decode_notes(text)
	local fields = {}
	local marker_id = nil
	for line in tostring(text or ""):gmatch("[^\n]+") do
		local key, value = line:match("^([^=]+)=(.*)$")
		if key == "marker" then
			marker_id = tonumber(value)
		elseif key then
			fields[key] = value or ""
		end
	end
	return fields, marker_id
end

local function notes_are_cue(fields)
	return fields.cue_name ~= nil or fields.command ~= nil or fields.cue_number ~= nil
end

local function native_color(value)
	local color = math.floor(tonumber(value) or 0)
	if color < 0 then
		color = color + 4294967296
	end
	return color
end

local function custom_color(value)
	local color = native_color(value)
	if color < 16777216 then
		return 0
	end
	return color
end

local function store_color(color)
	color = native_color(color)
	if color == 0 then
		return 0
	end
	local rgb = color % 16777216
	if rgb == 0 then
		return 16777216
	end
	if color < 16777216 then
		return color + 16777216
	end
	return color
end

local function item_notes(item, value)
	if value == nil then
		local first, second = reaper.GetSetMediaItemInfo_String(item, "P_NOTES", "", false)
		return text_result(first, second)
	end
	reaper.GetSetMediaItemInfo_String(item, "P_NOTES", value, true)
end

local function name_track(track, name)
	reaper.GetSetMediaTrackInfo_String(track, "P_NAME", name, true)
end

local function assign_tracks(rows)
	local depth = 0
	local stack = {}
	local open = {}
	local folders = {}
	local roles = {}
	for index, row in ipairs(rows or {}) do
		local delta = tonumber(row.depth) or 0
		local role = nil
		if depth <= 0 and delta > 0 then
			local folder = { name = row.name, index = row.index, children = {} }
			folders[#folders + 1] = folder
			role = { folder = row.name, subtrack = "" }
			for _ = 1, delta do
				stack[#stack + 1] = row.name
				open[#open + 1] = folder
			end
		elseif depth > 0 then
			local folder = open[1]
			role = { folder = stack[1], subtrack = row.name }
			if folder then
				folder.children[#folder.children + 1] = {
					name = row.name,
					index = row.index,
					depth = delta,
				}
			end
			if delta > 0 then
				for _ = 1, delta do
					stack[#stack + 1] = row.name
					open[#open + 1] = folder
				end
			end
		elseif row.has_cues then
			folders[#folders + 1] = { name = row.name, index = row.index, children = {} }
			role = { folder = row.name, subtrack = "" }
		end
		roles[index] = role
		if delta < 0 then
			local close = -delta
			while close > 0 and #stack > 0 do
				stack[#stack] = nil
				open[#open] = nil
				close = close - 1
			end
		end
		depth = depth + delta
		if depth < 0 then
			depth = 0
		end
	end
	return roles, folders
end

local function read_markers()
	local list = {}
	local index = 0
	while true do
		local retval, isrgn, pos, _, name, id, color = reaper.EnumProjectMarkers3(0, index)
		if retval == 0 then
			break
		end
		if not isrgn then
			list[#list + 1] = { id = id, pos = pos, name = name, color = color }
		end
		index = index + 1
	end
	return list
end

local function scan_project()
	local rows = {}
	local count = reaper.CountTracks(0)
	for index = 0, count - 1 do
		local track = reaper.GetTrack(0, index)
		rows[#rows + 1] = {
			index = index,
			track = track,
			name = track_name(track),
			depth = reaper.GetMediaTrackInfo_Value(track, "I_FOLDERDEPTH") or 0,
		}
	end
	local roles, folders = assign_tracks(rows)
	local cues = {}
	local items_by_key = {}
	local folder_color = {}
	for index, row in ipairs(rows) do
		local role = roles[index]
		local pending = {}
		local n_items = reaper.CountTrackMediaItems(row.track)
		for item_index = 0, n_items - 1 do
			local item = reaper.GetTrackMediaItem(row.track, item_index)
			local fields, marker_id = decode_notes(item_notes(item))
			if notes_are_cue(fields) then
				pending[#pending + 1] = {
					item = item,
					fields = fields,
					marker_id = marker_id,
				}
			end
		end
		if not role and #pending > 0 then
			folders[#folders + 1] = { name = row.name, index = row.index, children = {} }
			role = { folder = row.name, subtrack = "" }
		end
		if role then
			if role.subtrack == "" then
				folder_color[role.folder] = custom_color(reaper.GetMediaTrackInfo_Value(row.track, "I_CUSTOMCOLOR"))
			end
			local executor_color = folder_color[role.folder] or 0
			local track_color = custom_color(reaper.GetMediaTrackInfo_Value(row.track, "I_CUSTOMCOLOR"))
			for _, pending_item in ipairs(pending) do
				local fields = pending_item.fields
				local key = item_guid(pending_item.item)
				cues[#cues + 1] = {
					key = key,
					time = reaper.GetMediaItemInfo_Value(pending_item.item, "D_POSITION"),
					marker_id = pending_item.marker_id,
					folder = role.folder,
					subtrack = role.subtrack,
					command = fields.command,
					cue_number = fields.cue_number,
					cue_name = fields.cue_name,
					cue_command = fields.cue_command,
					fade = fields.fade,
					delay = fields.delay,
					cue_color = custom_color(reaper.GetMediaItemInfo_Value(pending_item.item, "I_CUSTOMCOLOR")),
					executor_color = executor_color,
					track_color = track_color,
				}
				items_by_key[key] = pending_item.item
			end
		end
	end
	return cues, items_by_key, folders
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

local function owned_ids()
	local found, value = reaper.GetProjExtState(0, SECTION, OWNED_KEY)
	if found ~= 1 and found ~= true then
		return {}
	end
	local ids = {}
	for token in tostring(value or ""):gmatch("%d+") do
		ids[#ids + 1] = tonumber(token)
	end
	return ids
end

local function new()
	local host = {}
	local snapshot = nil
	local batch = 0
	local followed_state = nil

	local function project_state()
		if reaper.GetProjectStateChangeCount then
			return reaper.GetProjectStateChangeCount(0)
		end
		return nil
	end

	local function capture()
		if snapshot and (batch > 0 or snapshot.state == project_state()) then
			return snapshot
		end
		local cues, items_by_key, folders = scan_project()
		snapshot = {
			state = project_state(),
			cues = cues,
			items_by_key = items_by_key,
			markers = read_markers(),
			folders = folders,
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
		for _, marker in ipairs(snapshot.markers) do
			if marker.id == id then
				marker.pos = pos
				marker.name = name
				marker.color = color
				return
			end
		end
		snapshot.markers[#snapshot.markers + 1] = { id = id, pos = pos, name = name, color = color }
	end

	function host.begin_batch()
		capture()
		batch = batch + 1
	end

	function host.end_batch()
		batch = batch - 1
		if batch <= 0 then
			batch = 0
			snapshot = nil
		end
	end

	function host.get_ext(key)
		local found, value = reaper.GetProjExtState(0, SECTION, key)
		if found == 1 or found == true then
			return value
		end
		return nil
	end

	function host.set_ext(key, value)
		reaper.SetProjExtState(0, SECTION, key, value or "")
	end

	function host.list_markers()
		return capture().markers
	end

	function host.set_marker(id, pos, name, color)
		reaper.SetProjectMarker3(0, id, false, pos, 0, name, color or 0)
		remember_marker(id, pos, name, color or 0)
		invalidate()
	end

	function host.add_marker(pos, name, color)
		local id = reaper.AddProjectMarker2(0, false, pos, 0, name, -1, color or 0)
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
		reaper.SetEditCurPos(pos, true, false)
	end

	function host.frame_rate()
		local rate = reaper.TimeMap_curFrameRate(0)
		return rate
	end

	function host.syntax()
		return syntax.choice(host.get_ext(SYNTAX_KEY))
	end

	function host.set_frame_rate(rate)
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

	function host.arrange_span()
		local start_time, end_time = reaper.GetSet_ArrangeView2(0, false, 0, 0, 0, 0)
		start_time = tonumber(start_time)
		end_time = tonumber(end_time)
		if not start_time or not end_time or end_time <= start_time then
			return nil
		end
		return start_time, end_time - start_time
	end

	function host.list_items()
		return list_items()
	end

	function host.selected_item()
		return selected_item()
	end

	function host.peaks_for(record, range_start, range_len)
		return peaks_for(record, range_start, range_len)
	end

	function host.add_executor_folder(name, child_names)
		local start = reaper.CountTracks(0)
		reaper.InsertTrackAtIndex(start, true)
		local folder = reaper.GetTrack(0, start)
		name_track(folder, name)
		reaper.SetMediaTrackInfo_Value(folder, "I_FOLDERDEPTH", 1)
		child_names = child_names or {}
		for child_index, child_name in ipairs(child_names) do
			local at = start + child_index
			reaper.InsertTrackAtIndex(at, true)
			local child = reaper.GetTrack(0, at)
			name_track(child, child_name)
			local depth = child_index == #child_names and -1 or 0
			reaper.SetMediaTrackInfo_Value(child, "I_FOLDERDEPTH", depth)
		end
		if reaper.TrackList_AdjustWindows then
			reaper.TrackList_AdjustWindows(false)
		end
		return start
	end

	function host.track_row(index)
		local track = reaper.GetTrack(0, index)
		if not track then
			return nil
		end
		return {
			name = track_name(track),
			depth = reaper.GetMediaTrackInfo_Value(track, "I_FOLDERDEPTH"),
		}
	end

	function host.add_cue_item(track_index, position, fields)
		local track = reaper.GetTrack(0, track_index)
		local item = reaper.AddMediaItemToTrack(track)
		reaper.SetMediaItemInfo_Value(item, "D_POSITION", position)
		reaper.SetMediaItemInfo_Value(item, "D_LENGTH", 0.5)
		local take = reaper.AddTakeToMediaItem(item)
		if take then
			local take_name = fields.take_name
			if take_name == nil then
				take_name = fields.cue_name or ""
			end
			reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", take_name, true)
		end
		item_notes(item, encode_notes(fields, fields.marker_id))
		invalidate()
		return item_guid(item), reaper.GetMediaItemInfo_Value(item, "D_POSITION")
	end

	function host.sync_executors()
		local snap = capture()
		local cues, items_by_key = snap.cues, snap.items_by_key
		local existing = snap.markers
		local marker_colors = {}
		for _, marker in ipairs(existing) do
			marker_colors[marker.id] = marker.color
		end
		local planned = timeline.plan(cues, owned_ids(), existing)
		local next_owned = {}
		for _, write in ipairs(planned.writes) do
			if write.name then
				local id = write.marker_id
				if id == nil then
					id = host.add_marker(write.time, write.name, 0)
					local item = items_by_key[write.key]
					if item and id ~= nil then
						local fields = decode_notes(item_notes(item))
						item_notes(item, encode_notes(fields, id))
					end
				else
					host.set_marker(id, write.time, write.name, marker_colors[id] or 0)
				end
				if id ~= nil then
					next_owned[#next_owned + 1] = id
				end
			end
		end
		for _, id in ipairs(planned.deletes) do
			reaper.DeleteProjectMarker(0, id, false)
		end
		local stored = {}
		for _, id in ipairs(next_owned) do
			stored[#stored + 1] = tostring(id)
		end
		host.set_ext(OWNED_KEY, table.concat(stored, ","))
		invalidate()
		return planned
	end

	function host.land_markers()
		invalidate()
		local snap = capture()
		local linked = {}
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id ~= nil then
				linked[#linked + 1] = cue.marker_id
			end
		end
		local planned = landing.plan(snap.folders, snap.markers, linked)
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
				host.add_cue_item(track_index, item.time, {
					take_name = item.label,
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
		local state = project_state()
		if followed_state ~= nil and followed_state == state then
			return {}
		end
		local snap = capture()
		local links = {}
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id ~= nil then
				links[#links + 1] = { marker_id = cue.marker_id, position = cue.time }
			end
		end
		local marker_colors = {}
		for _, marker in ipairs(snap.markers) do
			marker_colors[marker.id] = marker.color
		end
		local updates = landing.follow(links, snap.markers)
		for _, update in ipairs(updates) do
			host.set_marker(update.marker_id, update.time, update.name, marker_colors[update.marker_id] or 0)
		end
		followed_state = project_state()
		invalidate()
		return updates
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
		for _, marker in ipairs(host.list_markers()) do
			if marker.id == marker_id then
				return marker
			end
		end
		return nil
	end

	function host.set_syntax(value)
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
			if reaper.GetTrack(0, folder.index) == track then
				return { name = folder.name, folder = folder.name, index = folder.index }
			end
			for _, child in ipairs(folder.children) do
				if reaper.GetTrack(0, child.index) == track then
					return { name = child.name, folder = folder.name, index = child.index }
				end
			end
		end
		for index = 0, reaper.CountTracks(0) - 1 do
			if reaper.GetTrack(0, index) == track then
				return { name = track_name(track), folder = "", index = index }
			end
		end
		return nil
	end

	function host.create_cue_at_cursor()
		local context = host.track_context()
		local planned = editor.plan_new(context, reaper.GetCursorPosition(), host.syntax())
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
		local fields = {
			take_name = "",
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
		local cues = capture().cues
		table.sort(cues, function(left, right)
			return (left.time or 0) < (right.time or 0)
		end)
		return cues
	end

	function host.apply_cue_fields(marker_id, patch)
		local cue, item = cue_by_marker(marker_id)
		local marker = marker_record(marker_id)
		local stored = marker and marker.name or ""
		local edited = editor.edit_fields(cue, patch, marker_id, stored, host.syntax())
		if not edited.accepted or not marker then
			return edited
		end
		if cue and edited.fields then
			cue.command = edited.fields.command
			cue.cue_number = edited.fields.cue_number
			cue.cue_name = edited.fields.cue_name
			cue.cue_command = edited.fields.cue_command
			cue.fade = edited.fields.fade
			cue.delay = edited.fields.delay
		end
		host.set_marker(marker_id, marker.pos, edited.name, marker.color or 0)
		if item then
			item_notes(item, encode_notes(edited.fields, marker_id))
			local take = reaper.GetActiveTake(item)
			if take then
				reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", edited.fields.cue_name or "", true)
			end
		end
		invalidate()
		return edited
	end

	function host.rename_cues(cues, text, interval)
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

	function host.set_cue_color(marker_id, color)
		local cue, item = cue_by_marker(marker_id)
		local marker = marker_record(marker_id)
		if not cue or not marker then
			return false
		end
		local stored = store_color(color)
		if item then
			reaper.SetMediaItemInfo_Value(item, "I_CUSTOMCOLOR", stored)
		end
		host.set_marker(marker_id, marker.pos, marker.name, colors.shown(stored, cue.executor_color))
		return true
	end

	function host.set_executor_color(folder_name, color)
		local stored = store_color(color)
		local track = nil
		for _, folder in ipairs(capture().folders) do
			if folder.name == folder_name then
				track = reaper.GetTrack(0, folder.index)
			end
		end
		if not track or folder_name == "" then
			return false
		end
		reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", stored)
		local cues = capture().cues
		for _, cue in ipairs(cues) do
			if cue.folder == folder_name and (cue.cue_color or 0) == 0 and cue.marker_id then
				local marker = marker_record(cue.marker_id)
				if marker then
					host.set_marker(cue.marker_id, marker.pos, marker.name, colors.shown(0, stored))
				end
			end
		end
		invalidate()
		return true
	end

	function host.set_child_track_color(folder_name, child_name, color)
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
		local context = host.track_context()
		if not context then
			return 0
		end
		local track = reaper.GetSelectedTrack(0, 0)
		if context.folder ~= "" then
			for _, folder in ipairs(capture().folders) do
				if folder.name == context.folder then
					track = reaper.GetTrack(0, folder.index)
				end
			end
		end
		if not track then
			return 0
		end
		return custom_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
	end

	function host.set_selected_track_color(color)
		local context = host.track_context()
		if not context then
			return false
		end
		if context.folder ~= "" then
			return host.set_executor_color(context.folder, color)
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
		local planned = editor.plan_new({ name = name, folder = cue.folder or "" }, time, host.syntax())
		if not planned then
			return nil
		end
		local created = host.add_marker(planned.time, planned.marker_name, colors.shown(0, cue.executor_color or 0))
		host.add_cue_item(track_index, planned.time, {
			take_name = "",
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
		local _, item = cue_by_marker(marker_id)
		if item then
			local track = reaper.GetMediaItem_Track(item)
			if track then
				reaper.DeleteTrackMediaItem(track, item)
			end
		end
		if marker_id ~= nil then
			reaper.DeleteProjectMarker(0, marker_id, false)
		end
		invalidate()
		if reaper.UpdateArrange then
			reaper.UpdateArrange()
		end
		return true
	end

	function host.apply_cue_time(marker_id, time)
		local _, item = cue_by_marker(marker_id)
		local marker = marker_record(marker_id)
		local stored = marker and marker.name or ""
		local planned = editor.move_time(marker_id, stored, time)
		if item then
			reaper.SetMediaItemInfo_Value(item, "D_POSITION", planned.time)
		end
		if marker then
			host.set_marker(marker_id, planned.time, planned.name, marker.color or 0)
		end
		invalidate()
		return planned
	end

	function host.selected_peaks()
		local item = reaper.GetSelectedMediaItem(0, 0)
		if not item then
			return nil
		end
		return read_peaks(item)
	end

	return host
end

return {
	new = new,
	assign_tracks = assign_tracks,
}
