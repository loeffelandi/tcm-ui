-- Run by REAPER on a project. Creates a Main folder, adds one cue item, then removes both.
-- Writes /tmp/tcm-executor-smoke.txt. Does not save the project.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
	source = source:sub(2)
end
source = source:gsub("\\", "/")
local dir = source:match("^(.*)/") or "."
local root = dir:match("^(.*)/[^/]+$") or "."
package.path = root .. "/src/?.lua;" .. package.path

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local function track_name(track)
	local first, second = reaper.GetTrackName(track)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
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

local before_count = reaper.CountTracks(0)
local before_markers = snapshot_markers()
local unrelated_id = nil
local host = require("reaper_host").new()

local function cleanup()
	if unrelated_id then
		reaper.DeleteProjectMarker(0, unrelated_id, false)
	end
	local count = reaper.CountTracks(0)
	for index = count - 1, before_count, -1 do
		local track = reaper.GetTrack(0, index)
		if track then
			reaper.DeleteTrack(track)
		end
	end
end

local ok, err = xpcall(function()
	unrelated_id = host.add_marker(0.25, "tcm-unrelated", 0)
	local start = reaper.CountTracks(0)
	reaper.InsertTrackAtIndex(start, true)
	local folder = reaper.GetTrack(0, start)
	reaper.GetSetMediaTrackInfo_String(folder, "P_NAME", "Main", true)
	reaper.SetMediaTrackInfo_Value(folder, "I_FOLDERDEPTH", 1)
	reaper.InsertTrackAtIndex(start + 1, true)
	local drums = reaper.GetTrack(0, start + 1)
	reaper.GetSetMediaTrackInfo_String(drums, "P_NAME", "Drums", true)
	reaper.InsertTrackAtIndex(start + 2, true)
	local other = reaper.GetTrack(0, start + 2)
	reaper.GetSetMediaTrackInfo_String(other, "P_NAME", "Other", true)
	reaper.SetMediaTrackInfo_Value(other, "I_FOLDERDEPTH", -1)
	note(track_name(folder) == "Main", "folder Main")
	note(track_name(drums) == "Drums", "child Drums")
	note(track_name(other) == "Other", "child Other")
	local _, position = host.add_cue_item(start + 1, 2, {
		command = "Go",
		cue_number = "1",
		cue_name = "hit",
	})
	note(position ~= nil and math.abs(position - 2) < 0.001, "item position " .. tostring(position))
	local after = snapshot_markers()
	local originals_ok = true
	for id, name in pairs(before_markers) do
		if after[id] ~= name then
			originals_ok = false
		end
	end
	note(after[unrelated_id] == "tcm-unrelated", "unrelated marker")
	note(originals_ok, "existing markers unchanged")
end, debug.traceback)
if not ok then
	note(false, tostring(err))
end
cleanup()

local out = assert(io.open("/tmp/tcm-executor-smoke.txt", "w"))
local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
	out:write(line .. "\n")
end
out:write(failed and "FAILED\n" or "ok\n")
out:close()
