-- Executor folders, their mode, and the mode icon.
-- The host owns the snapshot and calls these with the REAPER api.

local timeline = require("executor_timeline")

local MODE_STATE = "P_EXT:TCM_MODE"

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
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

local function read_mode(api, track)
	local first, second = api.GetSetMediaTrackInfo_String(track, MODE_STATE, "", false)
	return timeline.mode_name(text_result(first, second))
end

local function write_mode(api, track, value)
	api.GetSetMediaTrackInfo_String(track, MODE_STATE, timeline.mode_name(value), true)
end

local function icon_path(mode)
	return source_root() .. "/icons/" .. timeline.mode_icon(mode)
end

local function show_icon(api, track, mode)
	local path = icon_path(mode)
	local first, second = api.GetSetMediaTrackInfo_String(track, "P_ICON", "", false)
	if text_result(first, second) ~= path then
		api.GetSetMediaTrackInfo_String(track, "P_ICON", path, true)
	end
end

local function toggle_mode(api, track)
	local next_mode = timeline.toggled_mode(read_mode(api, track))
	write_mode(api, track, next_mode)
	show_icon(api, track, next_mode)
	return next_mode
end

local function show_folder_icons(api, folders)
	for _, folder in ipairs(folders or {}) do
		local track = folder.track or api.GetTrack(0, folder.index)
		if track then
			show_icon(api, track, read_mode(api, track))
		end
	end
end

local function ensure_folder(api, entry)
	if not entry or not entry.create then
		return nil
	end
	local start = api.CountTracks(0)
	api.InsertTrackAtIndex(start, true)
	local folder = api.GetTrack(0, start)
	api.GetSetMediaTrackInfo_String(folder, "P_NAME", entry.name, true)
	api.SetMediaTrackInfo_Value(folder, "I_FOLDERDEPTH", 1)
	return folder
end

local function folder_track(folders, folder_name)
	if folder_name == nil or folder_name == "" then
		return nil
	end
	for _, folder in ipairs(folders or {}) do
		if folder.name == folder_name then
			return folder.track
		end
	end
	return nil
end

local function child_track(api, folders, folder_name, child_name)
	if folder_name == nil or folder_name == "" or child_name == nil or child_name == "" then
		return nil
	end
	for _, folder in ipairs(folders or {}) do
		if folder.name == folder_name then
			for _, child in ipairs(folder.children or {}) do
				if child.name == child_name then
					return child.track or api.GetTrack(0, child.index)
				end
			end
		end
	end
	return nil
end

local function paint(api, track, stored)
	if not track then
		return false
	end
	api.SetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR", stored)
	return true
end

local function shown_color(api, track, custom_color)
	if not track then
		return 0
	end
	return custom_color(api.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
end

local function context(api, folders, track_name, project)
	local track = api.GetSelectedTrack(project or 0, 0)
	if not track then
		return nil
	end
	for _, folder in ipairs(folders or {}) do
		if folder.track == track then
			return { name = folder.name, folder = folder.name, index = folder.index }
		end
		for _, child in ipairs(folder.children or {}) do
			if child.track == track then
				return { name = child.name, folder = folder.name, index = child.index }
			end
		end
	end
	local count = api.CountTracks(project or 0)
	for index = 0, count - 1 do
		if api.GetTrack(project or 0, index) == track then
			local name = track_name and track_name(track) or ""
			return { name = name, folder = "", index = index }
		end
	end
	return nil
end

return {
	source_root = source_root,
	read_mode = read_mode,
	write_mode = write_mode,
	show_icon = show_icon,
	toggle_mode = toggle_mode,
	show_folder_icons = show_folder_icons,
	ensure_folder = ensure_folder,
	folder_track = folder_track,
	child_track = child_track,
	paint = paint,
	shown_color = shown_color,
	context = context,
}
