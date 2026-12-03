-- Run by REAPER. Lands one unlinked marker on the Main folder track, then removes that item and marker.
-- Writes /tmp/tcm-marker-landing-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local function track_named(name)
	local count = 0
	local first
	for index = 0, reaper.CountTracks(0) - 1 do
		local row = host.track_row(index)
		if row and row.name == name then
			count = count + 1
			if not first then
				first = index
			end
		end
	end
	return count, first
end

local function marker_name(id)
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == id then
			return marker.name
		end
	end
	return nil
end

local function find_item(marker_id)
	for index = 0, reaper.CountTracks(0) - 1 do
		local track = reaper.GetTrack(0, index)
		for item_index = 0, reaper.CountTrackMediaItems(track) - 1 do
			local item = reaper.GetTrackMediaItem(track, item_index)
			local first, second = reaper.GetSetMediaItemInfo_String(item, "P_NOTES", "", false)
			local notes = type(second) == "string" and second or (type(first) == "string" and first or "")
			if notes:find("marker=" .. tostring(marker_id), 1, true) then
				local row = host.track_row(index)
				return item, track, row and row.name or ""
			end
		end
	end
	return nil
end

local before_names = {}
for _, marker in ipairs(host.list_markers()) do
	before_names[marker.id] = marker.name
end
local marker_tracks_before = track_named("Marker")
local _, drums = track_named("Drums")
local _, other = track_named("Other")

local marker_id = host.add_marker(900, "folder-smoke", 0)
reaper.Undo_BeginBlock()
host.land_markers()
reaper.Undo_EndBlock("TCM Marker zeigen", -1)

local item, track, track_name = find_item(marker_id)
note(item ~= nil, "landed item")
note(track_name == "Main", "item is on Main (" .. tostring(track_name) .. ")")
note(marker_name(marker_id) == "folder-smoke", "new marker name unchanged")

local names_same = true
for id, name in pairs(before_names) do
	if marker_name(id) ~= name then
		names_same = false
	end
end
note(names_same, "existing marker names unchanged")
note(track_named("Marker") == marker_tracks_before, "no added Marker child")
note(drums ~= nil, "drums remains")
note(other ~= nil, "other remains")

if item and track then
	reaper.DeleteTrackMediaItem(track, item)
end
if marker_id then
	reaper.DeleteProjectMarker(0, marker_id, false)
end
note(find_item(marker_id) == nil, "smoke item removed")

local out = assert(io.open("/tmp/tcm-marker-landing-smoke.txt", "w"))
local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
	out:write(line .. "\n")
end
out:write(failed and "FAILED\n" or "ok\n")
out:close()
