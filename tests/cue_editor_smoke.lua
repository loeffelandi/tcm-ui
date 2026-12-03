-- Run by REAPER. Creates one cue on Drums, edits it, then removes that cue.
-- Writes /tmp/tcm-cue-editor-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local drums
for index = 0, reaper.CountTracks(0) - 1 do
	local row = host.track_row(index)
	if row and row.name == "Drums" then
		drums = reaper.GetTrack(0, index)
	end
end
if drums then
	reaper.SetOnlyTrackSelected(drums)
else
	reaper.Main_OnCommand(40297, 0)
end
reaper.SetEditCurPos(5, false, false)

reaper.Undo_BeginBlock()
local created = host.create_cue_at_cursor()
reaper.Undo_EndBlock("TCM Event anlegen", -1)
note(created ~= nil, "cue created")
if created then
	note(math.abs(created.time - 5) < 0.001, "item time 5")
	note(created.name == "{Main}", "marker name {Main}")
	note(created.cue_number == "", "empty cue number")
	local on_drums = false
	if drums then
		for item_index = 0, reaper.CountTrackMediaItems(drums) - 1 do
			local item = reaper.GetTrackMediaItem(drums, item_index)
			local pos = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
			if math.abs(pos - 5) < 0.001 then
				on_drums = true
			end
		end
	end
	note(on_drums, "item is on Drums")
	local edited = host.apply_cue_fields(created.marker_id, { fade = "2" })
	note(edited and edited.name == "{Main} [fade=2]", "fade rewrites the same marker")
	note(edited and edited.marker_id == created.marker_id, "fade keeps id " .. tostring(created.marker_id))
	local moved = host.apply_cue_time(created.marker_id, 10)
	note(moved and math.abs(moved.time - 10) < 0.001, "time 10")
	note(moved and moved.marker_id == created.marker_id, "time keeps the id")
	local marker_pos, marker_name
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == created.marker_id then
			marker_pos = marker.pos
			marker_name = marker.name
		end
	end
	note(marker_pos and math.abs(marker_pos - 10) < 0.001, "marker is at 10 seconds")
	note(marker_name == "{Main} [fade=2]", "time keeps the name")
	if drums then
		for item_index = reaper.CountTrackMediaItems(drums) - 1, 0, -1 do
			local item = reaper.GetTrackMediaItem(drums, item_index)
			local notes_a, notes_b = reaper.GetSetMediaItemInfo_String(item, "P_NOTES", "", false)
			local notes = type(notes_b) == "string" and notes_b or (type(notes_a) == "string" and notes_a or "")
			if notes:find("marker=" .. tostring(created.marker_id), 1, true) then
				reaper.DeleteTrackMediaItem(drums, item)
			end
		end
	end
	reaper.DeleteProjectMarker(0, created.marker_id, false)
end

local script = assert(io.open("/Users/Software/TCM-UI/scripts/tcm-cues.lua", "r")):read("*a")
note(script:find("Zeit", 1, true) ~= nil, "list shows Zeit")
note(script:find("Executor", 1, true) ~= nil, "list shows Executor")
note(script:find("Befehl", 1, true) ~= nil, "list shows Befehl")
note(script:find("Fade", 1, true) ~= nil, "list shows Fade")
local waveform = assert(io.open("/Users/Software/TCM-UI/scripts/tcm-ui.lua", "r")):read("*a")
note(waveform:find("tcm-new-cue", 1, true) == nil, "waveform script has no new-cue action")

local out = assert(io.open("/tmp/tcm-cue-editor-smoke.txt", "w"))
local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
	out:write(line .. "\n")
end
out:write(failed and "FAILED\n" or "ok\n")
out:close()
