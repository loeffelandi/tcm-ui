local landing = require("marker_landing")
local mr24 = require("fixtures.mr24")
local fake = require("fake_reaper")
local hostmod = require("reaper_host")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local source = assert(io.open("src/marker_landing.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local function markers_of(rows)
	local list = {}
	for _, row in ipairs(rows) do
		list[#list + 1] = { id = row.id, pos = row.pos, name = row.name }
	end
	return list
end

local main = { { name = "Main" } }
local landed = landing.plan(main, markers_of(mr24), {})
eq(#landed.items, 40, "forty Mr24 items")
eq(#landed.tracks, 1, "no child track")
eq(landed.tracks[1].name, "Main", "items use Main")
eq(landed.tracks[1].marker_track, nil, "no marker child")
eq(landed.tracks[1].create, false, "Main already exists")
local hero = landed.items[1]
eq(hero.marker_id, 1, "hero id")
eq(hero.time, 1.099, "hero time")
eq(hero.name, "Hero", "hero stored name")
eq(hero.folder, "Main", "hero folder")
eq(hero.track, "Main", "hero track")

local empty_found = false
for _, item in ipairs(landed.items) do
	if item.marker_id == 19 then
		empty_found = true
		eq(item.name, "", "empty marker name")
		eq(item.time, 24.043, "empty marker time")
		eq(item.track, "Main", "empty marker lands on the folder")
	end
end
if not empty_found then
	fail("empty marker was not planned")
end

local skipped = landing.plan(main, markers_of(mr24), { 3 })
eq(#skipped.items, 39, "linked marker is skipped")
for _, item in ipairs(skipped.items) do
	if item.marker_id == 3 then
		fail("linked marker 3 was planned")
	end
end

local wash = landing.plan({
	{ name = "Main" },
	{ name = "Wash" },
}, {
	{ id = 99, pos = 4, name = "{Wash} <Go> 1 lamp" },
}, {})
eq(wash.items[1].folder, "Wash", "named executor uses its folder")
eq(wash.items[1].track, "Wash", "named executor lands on the folder track")
eq(wash.items[1].name, "{Wash} <Go> 1 lamp", "wash name stays")

local empty = landing.plan({}, {}, {})
eq(#empty.tracks, 0, "an empty project plans no track")
eq(#empty.items, 0, "an empty project plans no item")

local linked_only = landing.plan({}, {
	{ id = 7, pos = 2, name = "Hero" },
}, { 7 })
eq(#linked_only.tracks, 0, "only linked markers plan no track")
eq(#linked_only.items, 0, "only linked markers plan no item")

local created = landing.plan({}, {
	{ id = 7, pos = 2, name = "Hero" },
}, {})
eq(#created.tracks, 1, "created plan has no child")
eq(created.tracks[1].name, "Main", "missing folder is Main")
eq(created.tracks[1].create, true, "missing folder is created")
eq(created.tracks[1].marker_track, nil, "created plan has no marker child")
eq(created.items[1].folder, "Main", "item lands on created Main")
eq(created.items[1].track, "Main", "created item uses the folder track")

local mixed = landing.plan({}, {
	{ id = false, pos = 1, name = "no" },
	{ id = -1, pos = 2, name = "neg" },
	{ id = 0, pos = 3, name = "zero" },
	{ pos = 4, name = "missing" },
	{ id = 4, pos = 5, name = "kept" },
}, {})
eq(#mixed.items, 1, "a bad marker id is skipped")
eq(mixed.items[1].marker_id, 4, "the positive id is planned")
eq(mixed.items[1].name, "kept", "the kept marker name")

local moved = landing.follow({
	{ marker_id = 3, position = 10, length = 0.5 },
}, {
	{ id = 3, pos = 3.75, name = "2 bump 1" },
})
eq(#moved, 1, "moved marker updates")
eq(moved[1].marker_id, 3, "moved marker id")
eq(moved[1].time, 10, "moved marker time")
eq(moved[1].name, "2 bump 1", "moved marker name")

local length_only = landing.follow({
	{ marker_id = 3, position = 3.75, length = 4 },
}, {
	{ id = 3, pos = 3.75, name = "2 bump 1" },
})
eq(#length_only, 0, "length does not move the marker")

local function land_one_marker(reaper)
	_G.reaper = reaper
	local host = hostmod.new()
	reaper.AddProjectMarker2(0, false, 1, 0, "Hero", -1, 0)
	host.land_markers()
	return reaper
end

local childless = land_one_marker(fake.new())
eq(childless.CountTracks(0), 1, "landing creates one track")
local childless_main = childless.GetTrack(0, 0)
local _, childless_name = childless.GetTrackName(childless_main)
eq(childless_name, "Main", "the created track is Main")
eq(childless.CountTrackMediaItems(childless_main), 1, "the marker lands on Main")
eq(childless.GetMediaTrackInfo_Value(childless_main, "I_FOLDERDEPTH"), 0, "a childless Main stays a plain track")

local folder = fake.new()
_G.reaper = folder
folder.InsertTrackAtIndex(0, true)
local folder_main = folder.GetTrack(0, 0)
folder.GetSetMediaTrackInfo_String(folder_main, "P_NAME", "Main", true)
folder.SetMediaTrackInfo_Value(folder_main, "I_FOLDERDEPTH", 1)
folder.InsertTrackAtIndex(1, true)
local folder_drums = folder.GetTrack(0, 1)
folder.GetSetMediaTrackInfo_String(folder_drums, "P_NAME", "Drums", true)
folder.SetMediaTrackInfo_Value(folder_drums, "I_FOLDERDEPTH", -1)
local folder_host = hostmod.new()
folder.AddProjectMarker2(0, false, 2, 0, "Hero", -1, 0)
folder_host.land_markers()
eq(folder.CountTracks(0), 2, "landing adds no second Main")
eq(folder.CountTrackMediaItems(folder_main), 1, "the marker lands on the folder")
eq(folder.GetMediaTrackInfo_Value(folder_main, "I_FOLDERDEPTH"), 1, "Main with a child stays a folder")

local function arm_lane(reaper, shown)
	reaper.lane_hidden = not shown
	reaper.lane_commands = 0
	reaper.CF_EnumerateActions = function(_, index)
		if index == 0 then
			return 40326, "Ruler: Show/hide all project markers"
		end
		return 0, ""
	end
	reaper.GetToggleCommandState = function(command)
		if command ~= 40326 or reaper.lane_hidden then
			return 0
		end
		return 1
	end
	reaper.Main_OnCommand = function(command)
		if command == 40326 then
			reaper.lane_commands = reaper.lane_commands + 1
			reaper.lane_hidden = true
		end
	end
end

local function track_named(reaper, name)
	for index = 0, reaper.CountTracks(0) - 1 do
		local track = reaper.GetTrack(0, index)
		local _, got = reaper.GetTrackName(track)
		if got == name then
			return track
		end
	end
	return nil
end

local function marker_named(reaper, id)
	local index = 0
	while true do
		local count, _, _, _, name, marker_id = reaper.EnumProjectMarkers3(0, index)
		if count == 0 then
			return nil
		end
		if marker_id == id then
			return name
		end
		index = index + 1
	end
end

local function stored_marker(item)
	local _, text = reaper.GetSetMediaItemInfo_String(item, "P_EXT:TCM", "", false)
	local id = text:match("marker=(%d+)")
	if id then
		return tonumber(id)
	end
	return nil
end

local shown = fake.new()
_G.reaper = shown
arm_lane(shown, true)
shown.InsertTrackAtIndex(0, true)
local video = shown.GetTrack(0, 0)
shown.GetSetMediaTrackInfo_String(video, "P_NAME", "Video", true)
shown.AddMediaItemToTrack(video)
local hero = shown.AddProjectMarker2(0, false, 1.5, 0, "Hero", -1, 0)
local hit = shown.AddProjectMarker2(0, false, 4, 0, "4 hit", -1, 0)
local shown_host = hostmod.new()
shown_host.place_unlinked_markers()
eq(shown.CountTracks(0), 2, "landing adds Main beside the video track")
eq(shown.CountTrackMediaItems(video), 1, "the video track keeps its item")
local main = track_named(shown, "Main")
eq(main ~= nil, true, "Main exists")
eq(shown.GetMediaTrackInfo_Value(main, "I_FOLDERDEPTH"), 0, "Main stays a plain track")
eq(shown.CountTrackMediaItems(main), 2, "both markers land on Main")
eq(stored_marker(shown.GetTrackMediaItem(main, 0)), hero, "the first item stores its marker")
eq(stored_marker(shown.GetTrackMediaItem(main, 1)), hit, "the second item stores its marker")
eq(marker_named(shown, hero), "Hero", "the hero name stays")
eq(marker_named(shown, hit), "4 hit", "the hit name stays")
eq(#shown.undo_blocks, 1, "one undo step")
eq(shown.undo_blocks[1], "TCM Show markers", "the undo step is named")
eq(shown.lane_hidden, true, "the lane is hidden")
shown_host.place_unlinked_markers()
eq(shown.CountTrackMediaItems(main), 2, "a second pass adds no item")
eq(#shown.undo_blocks, 1, "a second pass adds no undo step")
shown.DeleteTrackMediaItem(main, shown.GetTrackMediaItem(main, 0))
shown_host.place_unlinked_markers()
eq(shown.CountTrackMediaItems(main), 2, "a deleted item is landed again")
eq(#shown.undo_blocks, 2, "the restored item is one undo step")

local wash_project = fake.new()
_G.reaper = wash_project
arm_lane(wash_project, true)
wash_project.InsertTrackAtIndex(0, true)
local wash = wash_project.GetTrack(0, 0)
wash_project.GetSetMediaTrackInfo_String(wash, "P_NAME", "Wash", true)
wash_project.SetMediaTrackInfo_Value(wash, "I_FOLDERDEPTH", 1)
wash_project.InsertTrackAtIndex(1, true)
local lamps = wash_project.GetTrack(0, 1)
wash_project.GetSetMediaTrackInfo_String(lamps, "P_NAME", "Lamps", true)
wash_project.SetMediaTrackInfo_Value(lamps, "I_FOLDERDEPTH", -1)
local wash_host = hostmod.new()
wash_project.AddProjectMarker2(0, false, 2, 0, "{Wash} 1 lamp", -1, 0)
wash_host.place_unlinked_markers()
eq(track_named(wash_project, "Main"), nil, "Wash does not create Main")
eq(wash_project.CountTrackMediaItems(wash), 1, "the marker lands on Wash")

local quiet = fake.new()
_G.reaper = quiet
arm_lane(quiet, true)
local quiet_host = hostmod.new()
quiet_host.place_unlinked_markers()
eq(quiet.CountTracks(0), 0, "an empty pass creates no track")
eq(#quiet.undo_blocks, 0, "an empty pass adds no undo step")
eq(quiet.lane_hidden, true, "an empty pass hides the lane")

local bare = fake.new()
_G.reaper = bare
bare.AddProjectMarker2(0, false, 1, 0, "Hero", -1, 0)
local bare_host = hostmod.new()
bare_host.place_unlinked_markers()
eq(bare.CountTrackMediaItems(track_named(bare, "Main")), 1, "items remain when the lane cannot be hidden")

local other = fake.new()
_G.reaper = other
arm_lane(other, true)
local active = "other"
function other.EnumProjects(index)
	if index == -1 then
		return active
	end
	if index == 0 then
		return "bound", "/shows/Video.RPP"
	end
	return nil
end
local other_host = hostmod.new()
other_host.bind_project("bound", "Video.RPP")
other.AddProjectMarker2(0, false, 1, 0, "Hero", -1, 0)
other_host.place_unlinked_markers()
eq(other.CountTracks(0), 0, "another tab creates no track")
eq(#other.undo_blocks, 0, "another tab adds no undo step")
eq(other.lane_commands, 0, "another tab leaves the lane")
eq(other.lane_hidden, false, "the lane stays shown")

local opened = false
local open_calls = 0
local function open_frame(active)
	local run
	opened, run = landing.open_once(opened, active)
	if run then
		open_calls = open_calls + 1
	end
end
open_frame(false)
eq(opened, false, "an inactive frame does not consume the open pass")
eq(open_calls, 0, "an inactive frame does not run")
open_frame(true)
open_frame(true)
eq(opened, true, "the first active frame takes the open pass")
eq(open_calls, 1, "two active frames call the pass once")

local cues = assert(io.open("scripts/tcm-cues.lua", "r"))
local cues_body = cues:read("*a")
cues:close()
if not cues_body:find("marker_landing.open_once(markers_opened, host.project_matches())", 1, true) then
	fail("the cue list does not arm the open pass")
end
if not cues_body:find("host.place_unlinked_markers()", 1, true) then
	fail("the cue list does not place markers")
end

harness.ok()
