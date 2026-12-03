local tracks = require("executor_tracks")
local fake = require("fake_reaper")

local harness = require("harness")
local eq = harness.eq

local reaper = fake.new()
_G.reaper = reaper
local created = tracks.ensure_folder(reaper, { name = "Main", create = true })
eq(reaper.CountTracks(0), 1, "a new folder is one track")
eq(reaper.GetMediaTrackInfo_Value(created, "I_FOLDERDEPTH"), 1, "a new folder has depth 1")
local _, created_name = reaper.GetTrackName(created)
eq(created_name, "Main", "a new folder is named")
eq(tracks.ensure_folder(reaper, { name = "Skip", create = false }), nil, "an existing folder is not created again")
eq(reaper.CountTracks(0), 1, "a skipped create adds no track")

local mode_track = reaper.GetTrack(0, 0)
eq(tracks.read_mode(reaper, mode_track), "status", "a new track is status")
local toggled = tracks.toggle_mode(reaper, mode_track)
eq(toggled, "bump", "a mode toggle leaves status")
eq(tracks.read_mode(reaper, mode_track), "bump", "the toggled mode is stored")
eq(tracks.toggle_mode(reaper, mode_track), "status", "the next toggle returns to status")

reaper.InsertTrackAtIndex(1, true)
local main = reaper.GetTrack(0, 0)
local drums = reaper.GetTrack(0, 1)
reaper.GetSelectedTrack = function()
	return drums
end
local selected = tracks.context(reaper, {
	{
		name = "Main",
		index = 0,
		track = main,
		children = {
			{ name = "Drums", index = 1, track = drums },
		},
	},
}, function()
	return "Drums"
end)
eq(selected.name, "Drums", "the selected child keeps its name")
eq(selected.folder, "Main", "the selected child keeps its folder")
eq(selected.index, 1, "the selected child keeps its index")

harness.ok()
