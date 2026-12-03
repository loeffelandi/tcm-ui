-- REAPER-backed storage and transport for the session.
-- Loaded only from a script that REAPER runs.

local SECTION = "TCM-UI"
local OWNED_KEY = "executor-markers"
local timeline = require("executor_timeline")
local landing = require("marker_landing")
local editor = require("cue_editor")
local colors = require("cue_color")
local frames = require("project_frame_rate")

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
		count = tonumber(count) or 0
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

local function collect_cues()
	local cues = {}
	local items_by_key = {}
	local count = reaper.CountTracks(0)
	local index = 0
	while index < count do
		local track = reaper.GetTrack(0, index)
		local depth = reaper.GetMediaTrackInfo_Value(track, "I_FOLDERDEPTH")
		if depth == 1 then
			local folder = track_name(track)
			local executor_color = native_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
			local function take_items(from_track, subtrack)
				local n_items = reaper.CountTrackMediaItems(from_track)
				for item_index = 0, n_items - 1 do
					local item = reaper.GetTrackMediaItem(from_track, item_index)
					local fields, marker_id = decode_notes(item_notes(item))
					if notes_are_cue(fields) then
						local key = item_guid(item)
						cues[#cues + 1] = {
							key = key,
							time = reaper.GetMediaItemInfo_Value(item, "D_POSITION"),
							marker_id = marker_id,
							folder = folder,
							subtrack = subtrack,
							command = fields.command,
							cue_number = fields.cue_number,
							cue_name = fields.cue_name,
							cue_command = fields.cue_command,
							fade = fields.fade,
							delay = fields.delay,
							cue_color = native_color(reaper.GetMediaItemInfo_Value(item, "I_CUSTOMCOLOR")),
							executor_color = executor_color,
						}
						items_by_key[key] = item
					end
				end
			end
			take_items(track, "")
			index = index + 1
			while index < count do
				local child = reaper.GetTrack(0, index)
				local child_depth = reaper.GetMediaTrackInfo_Value(child, "I_FOLDERDEPTH")
				take_items(child, track_name(child))
				index = index + 1
				if child_depth < 0 then
					break
				end
			end
		else
			index = index + 1
		end
	end
	return cues, items_by_key
end

local function executor_folders()
	local folders = {}
	local count = reaper.CountTracks(0)
	local index = 0
	while index < count do
		local track = reaper.GetTrack(0, index)
		local depth = reaper.GetMediaTrackInfo_Value(track, "I_FOLDERDEPTH")
		if depth == 1 then
			local folder = { name = track_name(track), index = index, children = {} }
			index = index + 1
			while index < count do
				local child = reaper.GetTrack(0, index)
				local child_depth = reaper.GetMediaTrackInfo_Value(child, "I_FOLDERDEPTH")
				folder.children[#folder.children + 1] = {
					name = track_name(child),
					index = index,
					depth = child_depth,
				}
				index = index + 1
				if child_depth < 0 then
					break
				end
			end
			folders[#folders + 1] = folder
		else
			index = index + 1
		end
	end
	return folders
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

	function host.set_marker(id, pos, name, color)
		reaper.SetProjectMarker3(0, id, false, pos, 0, name, color or 0)
	end

	function host.add_marker(pos, name, color)
		return reaper.AddProjectMarker2(0, false, pos, 0, name, -1, color or 0)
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
		return item_guid(item), reaper.GetMediaItemInfo_Value(item, "D_POSITION")
	end

	function host.sync_executors()
		local cues, items_by_key = collect_cues()
		local existing = host.list_markers()
		local colors = {}
		for _, marker in ipairs(existing) do
			colors[marker.id] = marker.color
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
					host.set_marker(id, write.time, write.name, colors[id] or 0)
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
		return planned
	end

	function host.land_markers()
		local linked = {}
		local cues = collect_cues()
		for _, cue in ipairs(cues) do
			if cue.marker_id ~= nil then
				linked[#linked + 1] = cue.marker_id
			end
		end
		local planned = landing.plan(executor_folders(), host.list_markers(), linked)
		for _, track in ipairs(planned.tracks) do
			ensure_folder(track)
		end
		if reaper.TrackList_AdjustWindows then
			reaper.TrackList_AdjustWindows(false)
		end
		local index_of = {}
		for _, folder in ipairs(executor_folders()) do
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
		return planned
	end

	function host.follow_marker_positions()
		local links = {}
		local cues = collect_cues()
		for _, cue in ipairs(cues) do
			if cue.marker_id ~= nil then
				links[#links + 1] = { marker_id = cue.marker_id, position = cue.time }
			end
		end
		local markers = host.list_markers()
		local colors = {}
		for _, marker in ipairs(markers) do
			colors[marker.id] = marker.color
		end
		local updates = landing.follow(links, markers)
		for _, update in ipairs(updates) do
			host.set_marker(update.marker_id, update.time, update.name, colors[update.marker_id] or 0)
		end
		return updates
	end

	local function cue_by_marker(marker_id)
		local cues, items_by_key = collect_cues()
		for _, cue in ipairs(cues) do
			if cue.marker_id == marker_id then
				return cue, items_by_key[cue.key]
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

	function host.track_context()
		local track = reaper.GetSelectedTrack(0, 0)
		if not track then
			return nil
		end
		for _, folder in ipairs(executor_folders()) do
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
		local planned = editor.plan_new(context, reaper.GetCursorPosition())
		if not planned or not context then
			return nil
		end
		local executor_color = 0
		if context.folder ~= "" then
			for _, folder in ipairs(executor_folders()) do
				if folder.name == context.folder then
					local track = reaper.GetTrack(0, folder.index)
					executor_color = native_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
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
		local cues = collect_cues()
		table.sort(cues, function(left, right)
			return (left.time or 0) < (right.time or 0)
		end)
		return cues
	end

	function host.apply_cue_fields(marker_id, patch)
		local cue, item = cue_by_marker(marker_id)
		local marker = marker_record(marker_id)
		local stored = marker and marker.name or ""
		local edited = editor.edit_fields(cue or { folder = "" }, patch, marker_id, stored)
		if not edited.accepted or not marker then
			return edited
		end
		host.set_marker(marker_id, marker.pos, edited.name, marker.color or 0)
		if item then
			item_notes(item, encode_notes(edited.fields, marker_id))
			local take = reaper.GetActiveTake(item)
			if take then
				reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", edited.fields.cue_name or "", true)
			end
		end
		return edited
	end

	function host.rename_cues(cues, text, interval)
		local planned = editor.rename(cues, text, interval)
		for _, row in ipairs(planned) do
			if row.marker_id ~= nil then
				host.apply_cue_fields(row.marker_id, { cue_name = row.cue_name })
			end
		end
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
		for _, folder in ipairs(executor_folders()) do
			if folder.name == folder_name then
				track = reaper.GetTrack(0, folder.index)
			end
		end
		if not track or folder_name == "" then
			return false
		end
		reaper.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", stored)
		local cues = collect_cues()
		for _, cue in ipairs(cues) do
			if cue.folder == folder_name and (cue.cue_color or 0) == 0 and cue.marker_id then
				local marker = marker_record(cue.marker_id)
				if marker then
					host.set_marker(cue.marker_id, marker.pos, marker.name, colors.shown(0, stored))
				end
			end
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
}
