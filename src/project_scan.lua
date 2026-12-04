-- One read of the open project: tracks, cue items, markers, and the program item.

local timeline = require("executor_timeline")
local cue_fields = require("cue_fields")
local colors = require("cue_color")

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
end

local function track_name(track)
	local first, second = reaper.GetTrackName(track)
	local name = text_result(first, second)
	if name ~= "" then
		return name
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

local function source_type(source)
	if not source or not reaper.GetMediaSourceType then
		return ""
	end
	local kind = reaper.GetMediaSourceType(source, "")
	if type(kind) == "string" then
		return kind
	end
	return ""
end

local function video_item(item)
	if not reaper.GetActiveTake or not reaper.GetMediaItemTake_Source then
		return false
	end
	local take = reaper.GetActiveTake(item)
	if not take then
		return false
	end
	return source_type(reaper.GetMediaItemTake_Source(take)) == "VIDEO"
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
			local folder = { name = row.name, index = row.index, track = row.track, children = {} }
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
					track = row.track,
				}
			end
			if delta > 0 then
				for _ = 1, delta do
					stack[#stack + 1] = row.name
					open[#open + 1] = folder
				end
			end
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

local function read_markers(project)
	local list = {}
	local index = 0
	while true do
		local retval, isrgn, pos, _, name, id, color = reaper.EnumProjectMarkers3(project or 0, index)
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

local function scan(mode_of, project)
	local rows = {}
	local handle = project or 0
	local count = reaper.CountTracks(handle)
	for index = 0, count - 1 do
		local track = reaper.GetTrack(handle, index)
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
	local modes = {}
	local program_item = nil
	local moves = {}
	for index, row in ipairs(rows) do
		local role = roles[index]
		local pending = {}
		local n_items = reaper.CountTrackMediaItems(row.track)
		for item_index = 0, n_items - 1 do
			local item = reaper.GetTrackMediaItem(row.track, item_index)
			if not program_item and video_item(item) and not timeline.timecode_track(row.name) then
				program_item = item
			end
			local fields, marker_id, move = cue_fields.read(item)
			if move then
				moves[#moves + 1] = move
			end
			if fields and cue_fields.is_cue(fields) then
				pending[#pending + 1] = {
					item = item,
					fields = fields,
					marker_id = marker_id,
				}
			end
		end
		if not role and #pending > 0 then
			folders[#folders + 1] = { name = row.name, index = row.index, track = row.track, children = {} }
			role = { folder = row.name, subtrack = "" }
		end
		if role then
			if role.subtrack == "" then
				folder_color[role.folder] = colors.custom_color(reaper.GetMediaTrackInfo_Value(row.track, "I_CUSTOMCOLOR"))
				modes[role.folder] = mode_of and mode_of(row.track) or nil
			end
			local executor_color = folder_color[role.folder] or 0
			local track_color = colors.custom_color(reaper.GetMediaTrackInfo_Value(row.track, "I_CUSTOMCOLOR"))
			for _, pending_item in ipairs(pending) do
				local item_fields = pending_item.fields
				local key = item_guid(pending_item.item)
				cues[#cues + 1] = {
					key = key,
					time = reaper.GetMediaItemInfo_Value(pending_item.item, "D_POSITION"),
					marker_id = pending_item.marker_id,
					id_text = tostring(pending_item.marker_id or ""),
					folder = role.folder,
					subtrack = role.subtrack,
					command = item_fields.command,
					cue_number = item_fields.cue_number,
					cue_name = item_fields.cue_name,
					cue_command = item_fields.cue_command,
					fade = timeline.duration_text(item_fields.fade),
					delay = timeline.duration_text(item_fields.delay),
					cue_color = colors.custom_color(reaper.GetMediaItemInfo_Value(pending_item.item, "I_CUSTOMCOLOR")),
					executor_color = executor_color,
					track_color = track_color,
				}
				items_by_key[key] = pending_item.item
			end
		end
	end
	return cues, items_by_key, folders, modes, program_item, moves
end

return {
	assign_tracks = assign_tracks,
	read_markers = read_markers,
	scan = scan,
	track_name = track_name,
	item_guid = item_guid,
}
