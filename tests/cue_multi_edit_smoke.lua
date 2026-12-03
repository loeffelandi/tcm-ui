-- Run by REAPER. Checks a shared fade, a Go command, and the Bump 3 interval, then removes what it added.
-- Writes /tmp/tcm-cue-multi-edit-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()
local editor = require("cue_editor")

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local created = {}

local function select_drums()
	for index = 0, reaper.CountTracks(0) - 1 do
		local row = host.track_row(index)
		if row and row.name == "Drums" then
			reaper.SetOnlyTrackSelected(reaper.GetTrack(0, index))
			return true
		end
	end
	return false
end

local function make(time)
	reaper.SetEditCurPos(time, false, false)
	local cue = host.create_cue_at_cursor()
	if cue then
		created[#created + 1] = cue
	end
	return cue
end

local function marker_named(id)
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == id then
			return marker.name
		end
	end
	return nil
end

local function cleanup()
	for index = 0, reaper.CountTracks(0) - 1 do
		local track = reaper.GetTrack(0, index)
		for item_index = reaper.CountTrackMediaItems(track) - 1, 0, -1 do
			local item = reaper.GetTrackMediaItem(track, item_index)
			local first, second = reaper.GetSetMediaItemInfo_String(item, "P_NOTES", "", false)
			local notes = type(second) == "string" and second or (type(first) == "string" and first or "")
			for _, cue in ipairs(created) do
				if notes:find("marker=" .. tostring(cue.marker_id), 1, true) then
					reaper.DeleteTrackMediaItem(track, item)
				end
			end
		end
	end
	for _, cue in ipairs(created) do
		reaper.DeleteProjectMarker(0, cue.marker_id, false)
	end
end

note(select_drums(), "drums selected")
local go = make(480)
local other = make(481)
if go then
	local edited = host.apply_cue_fields(go.marker_id, { command = "Go" })
	note(edited and edited.name == "{Main} <Go>", "Go writes {Main} <Go>")
end
if go and other then
	host.apply_cue_fields(go.marker_id, { fade = "2" })
	host.apply_cue_fields(other.marker_id, { fade = "2" })
	local first = marker_named(go.marker_id) or ""
	local second = marker_named(other.marker_id) or ""
	note(first:find("[fade=2]", 1, true) ~= nil and second:find("[fade=2]", 1, true) ~= nil, "both markers contain [fade=2]")
end

local batch = {}
for index = 1, 6 do
	local cue = make(500 + index)
	if cue then
		batch[#batch + 1] = { marker_id = cue.marker_id, time = 500 + index }
	end
end
local planned = editor.rename(batch, "Bump 3", 2)
local expected = { "Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", "Bump 4" }
local cycle_ok = #planned == 6
for index, name in ipairs(expected) do
	if not planned[index] or planned[index].cue_name ~= name then
		cycle_ok = false
	end
end
host.rename_cues(batch, "Bump 3", 2)
for index, row in ipairs(planned) do
	local stored = marker_named(row.marker_id) or ""
	if not stored:find(row.cue_name, 1, true) then
		cycle_ok = false
	end
end
note(cycle_ok, "Bump 3 interval repeats Bump 3, Bump 4")

local script = assert(io.open("/Users/Software/TCM-UI/scripts/tcm-cues.lua", "r")):read("*a")
note(script:find("ImGui_BeginTable", 1, true) ~= nil, "list is a table")
note(script:find("Befehl", 1, true) ~= nil, "command column")
note(script:find("ImGui_BeginCombo", 1, true) ~= nil, "command dropdown")

cleanup()

local out = assert(io.open("/tmp/tcm-cue-multi-edit-smoke.txt", "w"))
local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
	out:write(line .. "\n")
end
out:write(failed and "FAILED\n" or "ok\n")
out:close()
