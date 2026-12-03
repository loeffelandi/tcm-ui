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

local function png_header(path)
	local file = assert(io.open(path, "rb"))
	local data = file:read("*a")
	file:close()
	return string.unpack(">I4I4BB", data, 17)
end

local status_width, status_height, status_depth, status_color = png_header("icons/executor-status.png")
eq(status_width, 128, "the status icon is 128 wide")
eq(status_height, 128, "the status icon is 128 high")
eq(status_depth, 8, "the status icon is 8 bit")
eq(status_color, 6, "the status icon is RGBA")

local bump_width, bump_height, bump_depth, bump_color = png_header("icons/executor-bump.png")
eq(bump_width, 128, "the bump icon is 128 wide")
eq(bump_height, 128, "the bump icon is 128 high")
eq(bump_depth, 8, "the bump icon is 8 bit")
eq(bump_color, 6, "the bump icon is RGBA")

local status_bytes = assert(io.open("icons/executor-status.png", "rb")):read("*a")
local bump_bytes = assert(io.open("icons/executor-bump.png", "rb")):read("*a")
if status_bytes == bump_bytes then
	harness.fail("the two mode icons are identical")
end

local folder_list = {
	{ name = "Main", index = 0, track = main },
}
eq(tracks.folder_track(folder_list, "Main"), main, "the folder is found by name")
eq(tracks.folder_track(folder_list, "Nope"), nil, "an unknown executor has no track")
local named_mode = tracks.toggle_mode(reaper, tracks.folder_track(folder_list, "Main"))
eq(named_mode, "bump", "a toggle by executor name flips the mode")
eq(tracks.read_mode(reaper, main), "bump", "the toggle by name stores the mode")

local host_source = assert(io.open("src/reaper_host.lua", "r")):read("*a")
if not host_source:find("function host.executor_mode", 1, true) or not host_source:find("function host.set_executor_mode_at", 1, true) then
	harness.fail("the host has no per-executor mode setter")
end
local cell_source = assert(io.open("src/cue_window/toolbar.lua", "r")):read("*a")
if not cell_source:find("set_executor_mode_at", 1, true) or not cell_source:find("ExecConfig", 1, true) then
	harness.fail("the toolbar has no executor config dropdown")
end

harness.ok()
