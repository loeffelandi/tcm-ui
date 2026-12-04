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

harness.ok()
