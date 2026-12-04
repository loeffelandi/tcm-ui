local scan = require("project_scan")
local fields = require("cue_fields")
local fake = require("fake_reaper")
local mr24 = require("fixtures.mr24")

local harness = require("harness")
local eq = harness.eq

local function fresh()
	local reaper = fake.new()
	_G.reaper = reaper
	function reaper.GetMediaItemTake_Source(take)
		return take and take.source
	end
	function reaper.GetMediaSourceType(source)
		if type(source) == "table" then
			return source.kind or ""
		end
		return ""
	end
	return reaper
end

local function name_track(reaper, index, name, depth)
	reaper.InsertTrackAtIndex(index, true)
	local track = reaper.GetTrack(0, index)
	reaper.GetSetMediaTrackInfo_String(track, "P_NAME", name, true)
	reaper.SetMediaTrackInfo_Value(track, "I_FOLDERDEPTH", depth)
	return track
end

local function cue_item(reaper, track, position, marker_id, cue_name)
	local item = reaper.AddMediaItemToTrack(track)
	reaper.SetMediaItemInfo_Value(item, "D_POSITION", position)
	local encoded = fields.encode({
		command = "",
		cue_number = "",
		cue_name = cue_name,
		cue_command = "",
		fade = "",
		delay = "",
	}, marker_id)
	reaper.GetSetMediaItemInfo_String(item, fields.state_key, encoded, true)
	return item
end

local reaper = fresh()
local cues, _, folders = scan.scan()
eq(#cues, 0, "an empty project has no cue")
eq(#folders, 0, "an empty project has no folder")

reaper = fresh()
name_track(reaper, 0, "Video", 0)
local video = reaper.AddMediaItemToTrack(reaper.GetTrack(0, 0))
video.take.source = { kind = "VIDEO" }
local main = name_track(reaper, 1, "Main", 1)
name_track(reaper, 2, "Drums", 0)
name_track(reaper, 3, "Other", -1)
for _, row in ipairs(mr24) do
	local marker_id = reaper.AddProjectMarker2(0, false, row.pos, 0, row.name, -1, 0)
	cue_item(reaper, main, row.pos, marker_id, row.cue_name)
end
local program
cues, _, folders, _, program = scan.scan()
eq(#cues, 40, "the Mr24 shape yields 40 cues")
eq(folders[1].name, "Main", "the Mr24 folder is Main")
eq(#folders[1].children, 2, "Main keeps Drums and Other")
eq(program ~= nil, true, "the video item is the program")

reaper = fresh()
local folder = name_track(reaper, 0, "Main", 1)
local drums = name_track(reaper, 1, "Drums", 0)
name_track(reaper, 2, "Other", -1)
local on_folder = reaper.AddProjectMarker2(0, false, 1, 0, "folder", -1, 0)
local on_child = reaper.AddProjectMarker2(0, false, 2, 0, "child", -1, 0)
cue_item(reaper, folder, 1, on_folder, "on Main")
cue_item(reaper, drums, 2, on_child, "on Drums")
cues = scan.scan()
eq(cues[1].folder, "Main", "a folder cue uses the folder")
eq(cues[1].subtrack, "", "a folder cue has no sub-track")
eq(cues[2].folder, "Main", "a child cue stays in the folder")
eq(cues[2].subtrack, "Drums", "a child cue names its sub-track")

reaper = fresh()
local loose = name_track(reaper, 0, "Loose", 0)
local loose_id = reaper.AddProjectMarker2(0, false, 4, 0, "loose", -1, 0)
cue_item(reaper, loose, 4, loose_id, "plain")
cues, _, folders = scan.scan()
eq(#cues, 1, "a plain track with a cue is one cue")
eq(cues[1].folder, "Loose", "a plain cue track becomes its own executor")
eq(cues[1].cue_name, "plain", "the plain cue keeps its name")
eq(#folders, 1, "the plain cue track is one folder")

reaper = fresh()
local plain_main = name_track(reaper, 0, "Main", 0)
local plain_main_id = reaper.AddProjectMarker2(0, false, 3, 0, "plain", -1, 0)
cue_item(reaper, plain_main, 3, plain_main_id, "plain")
cues, _, folders = scan.scan()
eq(#cues, 1, "a plain Main with a cue is one cue")
eq(cues[1].folder, "Main", "a plain track carrying a cue is the executor Main")
eq(cues[1].subtrack, "", "a plain executor has no sub-track")
eq(cues[1].cue_name, "plain", "the plain executor cue keeps its name")
eq(#folders, 1, "a plain executor is one folder entry")
eq(folders[1].name, "Main", "the plain executor entry keeps its name")
eq(#folders[1].children, 0, "the plain executor entry has no children")

reaper = fresh()
local rounded_track = name_track(reaper, 0, "Main", 0)
local rounded_id = reaper.AddProjectMarker2(0, false, 5, 0, "{Main} 1 rounded", -1, 0)
local rounded_item = reaper.AddMediaItemToTrack(rounded_track)
reaper.SetMediaItemInfo_Value(rounded_item, "D_POSITION", 5)
local rounded_fields = fields.encode({
	command = "",
	cue_number = "1",
	cue_name = "rounded",
	cue_command = "",
	fade = "2.399",
	delay = "1.236",
}, rounded_id)
reaper.GetSetMediaItemInfo_String(rounded_item, fields.state_key, rounded_fields, true)
cues = scan.scan()
eq(cues[1].fade, "2.4", "a stored fade is read rounded to hundredths")
eq(cues[1].delay, "1.24", "a stored delay is read rounded to hundredths")

harness.ok()
