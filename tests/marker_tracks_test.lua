package.path = "src/?.lua;" .. package.path

local tracks = require("marker_tracks")
local mr24 = require("mr24_fixture")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

local source = assert(io.open("src/marker_tracks.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local GREEN = 1
local BLUE = 2

local model = tracks.new()
eq(tracks.add_track(model, "Snare", GREEN, "Drums"), true, "add snare")
eq(tracks.add_track(model, "Kick", BLUE, "Drums"), true, "add kick")
eq(tracks.track(model, "Snare").name, "Snare", "snare name")
eq(tracks.track(model, "Kick").name, "Kick", "kick name")
eq(tracks.track(model, "Snare").color, GREEN, "snare color")
eq(tracks.track(model, "Kick").color, BLUE, "kick color")
eq(tracks.track(model, "Snare").executor, "Drums", "snare executor")
eq(tracks.track(model, "Kick").executor, "Drums", "kick executor")

eq(tracks.add_track(model, "Hat", GREEN, nil), true, "add hat")
eq(tracks.track(model, "Hat").executor, "", "hat has no executor")

eq(tracks.set_executor(model, "Snare", "Perc"), true, "replace executor")
eq(tracks.track(model, "Snare").executor, "Perc", "only perc")

local before = tracks.track(model, "Snare").color
eq(tracks.add_track(model, "Snare", BLUE, "Other"), false, "duplicate rejected")
eq(tracks.track(model, "Snare").color, before, "duplicate leaves color")
eq(tracks.track(model, "Snare").executor, "Perc", "duplicate leaves executor")
eq(tracks.add_track(model, "", GREEN, ""), false, "empty name rejected")

eq(tracks.set_executor(model, "Snare", "Drums"), true, "restore drums")

tracks.add_marker(model, 10, 0)
eq(tracks.assign(model, 10, "Snare"), true, "assign snare")
eq(tracks.track_of(model, 10), "Snare", "listed on snare")
local elsewhere = false
for _, name in ipairs({ "Kick", "Hat" }) do
	for _, id in ipairs(tracks.markers_on(model, name)) do
		if id == 10 then
			elsewhere = true
		end
	end
end
eq(elsewhere, false, "not on another track")
eq(tracks.marker_color(model, 10), GREEN, "new marker takes green")

eq(tracks.assign(model, 10, "Kick"), true, "move")
eq(tracks.track_of(model, 10), "Kick", "listed on kick")
eq(#tracks.markers_on(model, "Snare"), 0, "left snare")

eq(tracks.set_track_color(model, "Kick", BLUE), true, "recolor")
eq(tracks.marker_color(model, 10), BLUE, "marker follows recolor")

tracks.add_marker(model, 11, 4)
eq(tracks.track_of(model, 11), nil, "unassigned stays")
eq(tracks.set_track_color(model, "Kick", GREEN), true, "recolor again")
eq(tracks.marker_color(model, 11), 4, "unassigned color stays")

eq(tracks.delete_track(model, "Kick"), false, "populated delete refused")
eq(tracks.track_of(model, 10), "Kick", "marker stays on kick")
eq(tracks.assign(model, 10, "Snare"), true, "move off kick")
eq(tracks.delete_track(model, "Kick"), true, "empty delete")
eq(tracks.track(model, "Kick"), nil, "kick removed")

local plain = tracks.new()
for _, row in ipairs(mr24) do
	tracks.add_marker(plain, row.id, row.color)
end
eq(#mr24, 40, "mr24 count")
for _, row in ipairs(mr24) do
	eq(tracks.track_of(plain, row.id), nil, "mr24 unassigned " .. row.id)
	eq(tracks.marker_color(plain, row.id), row.color, "mr24 color " .. row.id)
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
