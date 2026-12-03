-- Run by REAPER. Creates a Main folder, syncs one cue, then removes what it added.
-- Writes /tmp/tcm-executor-smoke.txt. Does not save the project.

local function root_dir()
	local source = debug.getinfo(1, "S").source
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	source = source:gsub("\\", "/")
	local dir = source:match("^(.*)/") or "."
	for _ = 1, 8 do
		local candidate = dir .. "/src/script_root.lua"
		local probe = io.open(candidate, "r")
		if probe then
			probe:close()
			return dofile(candidate)
		end
		local parent = dir:match("^(.*)/[^/]+$")
		if not parent or parent == "" then
			if dir == "." then
				break
			end
			dir = "."
		else
			dir = parent
		end
	end
	return nil
end

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local function snapshot_markers()
	local list = {}
	local index = 0
	while true do
		local retval, isrgn, _, _, name, id = reaper.EnumProjectMarkers3(0, index)
		if retval == 0 then
			break
		end
		if not isrgn then
			list[id] = name
		end
		index = index + 1
	end
	return list
end

local root = root_dir()
local before_count = 0
local before_markers = {}
local previous_owned = nil
local unrelated_id = nil
local cue_marker_id = nil
local host = nil

local function cleanup()
	if not host then
		return
	end
	local count = reaper.CountTracks(0)
	for index = count - 1, before_count, -1 do
		local track = reaper.GetTrack(0, index)
		if track then
			reaper.DeleteTrack(track)
		end
	end
	if cue_marker_id then
		reaper.DeleteProjectMarker(0, cue_marker_id, false)
	end
	if unrelated_id then
		reaper.DeleteProjectMarker(0, unrelated_id, false)
	end
	if previous_owned == nil then
		host.set_ext("executor-markers", "")
	else
		host.set_ext("executor-markers", previous_owned)
	end
end

if not root then
	note(false, "root")
else
	package.path = root .. "/src/?.lua;" .. package.path
	host = require("reaper_host").new()
	before_count = reaper.CountTracks(0)
	before_markers = snapshot_markers()
	previous_owned = host.get_ext("executor-markers")
	local ok, err = xpcall(function()
		unrelated_id = host.add_marker(0.25, "tcm-unrelated", 0)
		local start = host.add_executor_folder("Main", { "Drums", "Other" })
		local folder = host.track_row(start)
		local drums = host.track_row(start + 1)
		local other = host.track_row(start + 2)
		note(folder and folder.name == "Main" and folder.depth == 1, "folder " .. tostring(folder and folder.name))
		note(drums and drums.name == "Drums", "child " .. tostring(drums and drums.name))
		note(other and other.name == "Other" and other.depth == -1, "child " .. tostring(other and other.name))
		local _, position = host.add_cue_item(start + 1, 2, {
			command = "Go",
			cue_number = "1",
			cue_name = "hit",
		})
		note(position ~= nil and math.abs(position - 2) < 0.001, "item position " .. tostring(position))
		host.sync_executors()
		local after = snapshot_markers()
		local originals_ok = true
		for id, name in pairs(before_markers) do
			if after[id] ~= name then
				originals_ok = false
			end
		end
		note(after[unrelated_id] == "tcm-unrelated", "unrelated marker")
		note(originals_ok, "existing markers unchanged")
		for id, name in pairs(after) do
			if name == "{Main} <Go> 1 hit" and not before_markers[id] then
				cue_marker_id = id
			end
		end
		note(cue_marker_id ~= nil, "synced marker " .. tostring(cue_marker_id))
		local session = io.open(root .. "/src/session.lua", "r")
		local window = io.open(root .. "/scripts/tcm-ui.lua", "r")
		note(session ~= nil and window ~= nil, "workspace files stay")
		if session then
			session:close()
		end
		if window then
			window:close()
		end
	end, debug.traceback)
	if not ok then
		note(false, tostring(err))
	end
	cleanup()
end

local out = assert(io.open("/tmp/tcm-executor-smoke.txt", "w"))
out:write(table.concat(lines, "\n"))
out:write("\n")
out:close()
