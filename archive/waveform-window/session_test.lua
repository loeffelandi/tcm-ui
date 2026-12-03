package.path = "src/?.lua;" .. package.path

local session = require("session")
local tracks = require("marker_tracks")
local timecode = require("timecode")
local mr24 = require("mr24_fixture")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
	os.exit(1)
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

for _, path in ipairs({ "src/session.lua", "src/timecode.lua", "src/marker_tracks.lua", "src/program_item.lua" }) do
	local source = assert(io.open(path, "r"))
	local body = source:read("*a")
	source:close()
	if body:lower():find("reaper", 1, true) then
		fail(path .. " references the host")
	end
end

local function make_host()
	local ext = {}
	local stored = {}
	local next_id = 1
	local host = {
		playing = false,
		play_pos = 0,
		edit_pos = 0,
		fps = 30,
		peaks = nil,
	}

	function host.get_ext(key)
		return ext[key]
	end

	function host.set_ext(key, value)
		ext[key] = value
	end

	function host.list_markers()
		local list = {}
		for id, marker in pairs(stored) do
			list[#list + 1] = { id = id, pos = marker.pos, name = marker.name, color = marker.color }
		end
		table.sort(list, function(a, b)
			return a.pos < b.pos
		end)
		return list
	end

	function host.set_marker(id, pos, name, color)
		local marker = stored[id]
		if not marker then
			fail("set missing marker " .. tostring(id))
		end
		marker.pos = pos
		marker.name = name
		marker.color = color
	end

	function host.add_marker(pos, name, color, want_id)
		local id = want_id or next_id
		if id >= next_id then
			next_id = id + 1
		end
		stored[id] = { pos = pos, name = name, color = color }
		return id
	end

	function host.is_playing()
		return host.playing
	end

	function host.play_position()
		return host.play_pos
	end

	function host.edit_position()
		return host.edit_pos
	end

	function host.set_edit_cursor(pos)
		host.edit_pos = pos
	end

	function host.frame_rate()
		return host.fps
	end

	function host.list_items()
		return host.items or {}
	end

	function host.selected_item()
		return host.selected
	end

	function host.peaks_for(item)
		return item.peaks
	end

	function host.selected_peaks()
		return host.peaks
	end

	return host, stored
end

local function regions_of(view)
	local found = {}
	for _, name in ipairs(view.regions) do
		found[name] = true
	end
	return found
end

local host, stored = make_host()
local empty = session.new(host)
empty:load()
local view = empty:view()
local found = regions_of(view)
eq(found.tracks, true, "empty tracks region")
eq(found.timeline, true, "empty timeline region")
eq(found.table, true, "empty table region")
eq(found.readout, true, "empty readout region")
eq(#view.tracks, 0, "empty track rows")
eq(#view.flags, 0, "empty flags")
eq(view.waveform_lanes, 0, "no lanes yet")

local RED = 3
local BLUE = 2
host, stored = make_host()
local show = session.new(host)
show:load()
eq(show:add_track("Snare", RED, "Drums"), true, "add snare")
eq(show:add_track("Kick", BLUE, ""), true, "add kick")
host.edit_pos = 2
local snare_id = show:add_on_track("Snare")
eq(show:edit(snare_id, { cue_name = "hit", fade = "1.5" }), true, "edit snare")
host.edit_pos = 4
local kick_id = show:add_on_track("Kick")
view = show:view()
eq(view.tracks[1].title, "Snare", "snare title")
eq(view.tracks[1].color, RED, "snare swatch")
eq(view.tracks[1].secondary, "Drums", "snare secondary")
eq(view.tracks[2].title, "Kick", "kick title")
eq(view.tracks[2].secondary, "", "kick has no executor text")
eq(view.chips[1].color, view.tracks[1].color, "chip color")
eq(view.chips[2].name, "Kick", "chip order")
eq(#view.lanes, 2, "one lane per track")
eq(view.lanes[1].name, "Snare", "snare lane")
eq(view.lanes[2].name, "Kick", "kick lane")
eq(view.lanes[1].flags[1].fraction < view.lanes[2].flags[1].fraction, true, "snare flag left of kick")
eq(view.flags[1].fraction < view.flags[2].fraction, true, "flags share one axis")
eq(view.flags[1].color, RED, "snare flag color")
eq(view.flags[2].color, BLUE, "kick flag color")

local snare_row
for _, row in ipairs(view.rows) do
	if row.track == "Snare" then
		snare_row = row
	end
end
eq(snare_row.time, timecode.format(2, 30), "table time")
eq(snare_row.track, "Snare", "table track")
eq(snare_row.label, "hit", "table label")
eq(snare_row.fade, "1.5", "table fade")

host.add_marker(6, "Hero", 8)
show:load()
view = show:view()
eq(view.lanes[1].name, "Snare", "snare stays above neutral")
eq(view.lanes[3].neutral, true, "neutral lane last")
eq(#view.lanes[3].flags, 1, "unassigned flag in neutral lane")

eq(show:hide("Kick", true), true, "hide kick")
view = show:view()
eq(#view.lanes, 2, "kick lane removed")
eq(view.lanes[1].name, "Snare", "snare lane remains")
local kick_lane = false
for _, lane in ipairs(view.lanes) do
	if lane.name == "Kick" then
		kick_lane = true
	end
end
eq(kick_lane, false, "no kick lane")
local kick_hidden = false
for _, row in ipairs(view.tracks) do
	if row.name == "Kick" then
		kick_hidden = row.hidden
	end
end
eq(kick_hidden, true, "kick stays listed")
for _, flag in ipairs(view.flags) do
	if flag.id == kick_id then
		fail("hidden kick flag remains")
	end
end
for _, row in ipairs(view.rows) do
	if row.id == kick_id then
		fail("hidden kick row remains")
	end
end

eq(show:activate(snare_id), true, "activate flag")
eq(show.selected, snare_id, "row selected")
eq(host.edit_pos, 2, "edit cursor moved")

host.items = {
	{ id = "tc", track = "TC Mr24h", video = false, position = 0, length = 8, peaks = { 1 } },
	{ id = "video", track = "Picture", video = true, position = 0, length = 8, peaks = { 0.2, 0.9 } },
}
view = show:view()
eq(view.lanes[1].peaks[1], 0.2, "video peaks")
eq(view.lanes[1].peaks == view.lanes[2].peaks, true, "same peaks on every lane")
eq(view.lanes[1].peaks == host.items[1].peaks, false, "timecode peaks unused")
host.selected = host.items[1]
eq(show:set_guide(), false, "timecode refused")
eq(show:view().lanes[1].peaks[1], 0.2, "peaks unchanged")
host.items[3] = { id = "room", track = "Room", video = false, position = 1, length = 3, peaks = { 0.5 } }
host.selected = host.items[3]
eq(show:set_guide(), true, "set guide")
view = show:view()
eq(view.lanes[1].peaks[1], 0.5, "manual peaks")
eq(view.program.position, 1, "manual position")
show:clear_guide()
view = show:view()
eq(view.lanes[1].peaks[1], 0.2, "clear returns to video")
eq(#view.flags > 0, true, "flags remain")

local reopened = session.new(host)
reopened:load()
eq(tracks.track(reopened.model, "Snare").executor, "Drums", "reopened executor")
eq(tracks.track(reopened.model, "Snare").color, RED, "reopened color")
eq(tracks.track_of(reopened.model, snare_id), "Snare", "reopened membership")
eq(stored[snare_id].color, RED, "saved marker color")

host, stored = make_host()
host.add_marker(10, "", 0, 5)
local cues = session.new(host)
cues:load()
eq(cues:edit(5, { cue_number = "3.5" }), true, "set cue 3.5")
eq(stored[5].name:find("3.5", 1, true) ~= nil, true, "name contains 3.5")
eq(stored[5] ~= nil, true, "marker 5 still exists")
local before = stored[5].name
eq(cues:edit(5, { command = "Flash" }), false, "flash rejected")
eq(stored[5].name, before, "flash leaves the name")
before = stored[5].name
eq(cues:edit(5, { cue_command = 'Go Executor "smoke"' }), false, "quote rejected")
eq(stored[5].name, before, "quote leaves the name")

host.playing = true
host.play_pos = 12.5
host.edit_pos = 1
cues:add_track("Snare", RED, "Drums")
local played = cues:add_on_track("Snare")
eq(stored[played].pos, 12.5, "playing uses play cursor")
eq(stored[played].color, RED, "playing marker takes track color")
host.playing = false
host.edit_pos = 3
local stopped = cues:add_on_track("Snare")
eq(stored[stopped].pos, 3, "stopped uses edit cursor")

host, stored = make_host()
local examples = session.new(host)
examples:load()
examples:add_track("Blinders", 4, "blinders")
host.edit_pos = 1
local blinders = examples:add_on_track("Blinders")
examples:edit(blinders, { command = "Go", cue_number = "1" })
eq(stored[blinders].name, "{blinders} <Go> 1", "blinders example")
examples:add_track("Wash", 5, "Wash pos")
local wash = examples:add_on_track("Wash")
examples:edit(wash, { cue_number = "0.1", fade = 0 })
eq(stored[wash].name, "{Wash pos} 0.1 [fade=0]", "wash example")
examples:add_track("Blackout", 6, "")
local blackout = examples:add_on_track("Blackout")
examples:edit(blackout, { command = "Off" })
eq(stored[blackout].name, "<Off>", "off example")
eq(tracks.track_of(examples.model, blackout), "Blackout", "off stays on its track")

host, stored = make_host()
host.playing = false
host.edit_pos = 3600
local clock = session.new(host)
clock:load()
view = clock:view()
eq(view.readout, "01:00:00:00", "stopped at one hour")
eq(view.playhead, 3600, "playhead is the edit cursor")
eq(view.play_fraction >= 0 and view.play_fraction <= 1, true, "playhead stays visible")

host.playing = true
host.play_pos = 5
view = clock:view()
eq(view.readout, timecode.format(5, 30), "playing readout")
eq(view.playhead, 5, "playing playhead")
eq(view.play_fraction >= 0 and view.play_fraction <= 1, true, "playing playhead stays visible")

host.fps = nil
view = clock:view()
eq(view.readout, timecode.format(5, 30), "unset rate uses 30")

host, stored = make_host()
for _, row in ipairs(mr24) do
	host.add_marker(row.pos, row.name, row.color, row.id)
end
host.items = {
	{ id = "tc", track = "TC Mr24h", video = false, position = 0, length = 601, peaks = { 0.1 } },
	{ id = "video", track = "Picture", video = true, position = 0, length = 132, peaks = { 0.3, 0.6 } },
}
local plain = session.new(host)
plain:load()
view = plain:view()
eq(#view.lanes, 1, "mr24 one lane")
eq(view.lanes[1].neutral, true, "mr24 neutral lane")
eq(#view.lanes[1].flags, 40, "mr24 lane flags")
eq(view.lanes[1].peaks[1], 0.3, "mr24 video peaks")
eq(#view.flags, 40, "mr24 flags")
eq(#view.rows, 40, "mr24 rows")
for _, flag in ipairs(view.flags) do
	if not flag.neutral or flag.track ~= "" then
		fail("mr24 flag has a track")
	end
end
for _, row in ipairs(view.rows) do
	if row.track ~= "" then
		fail("mr24 row has a track")
	end
end
eq(tracks.marker_color(plain.model, 1), 8, "hero color kept")
eq(plain.markers[13].fields.cue_number, "50.5", "mr24 cue 50.5")
eq(plain.markers[8].fields.cue_number, "", "bump 1 is a name")

local ghost_model = tracks.new()
tracks.add_track(ghost_model, "A", 1, "1")
tracks.add_marker(ghost_model, 99, 1)
tracks.assign(ghost_model, 99, "A")
host.set_ext("tracks", tracks.export_tracks(ghost_model))
host.set_ext("membership", tracks.export_membership(ghost_model))
local ghost = session.new(host)
ghost:load()
eq(ghost:recolor("A", 5), true, "recolor skips a missing marker")
eq(ghost:delete_track("A"), true, "a missing marker does not block delete")

host, stored = make_host()
host.add_marker(1, "Hero", 1, 3)
local stray = session.new(host)
stray:load()
stray:add_track("A", 1, "1")
tracks.assign(stray.model, 99, "A")
eq(stray:recolor("A", 4), true, "recolor ignores a marker the project does not have")
eq(stored[3].color, 1, "an unrelated marker keeps its color")

local script = assert(io.open("scripts/tcm-ui.lua", "r"))
local ui = script:read("*a")
script:close()
if not ui:find("ImGui_Begin", 1, true) then
	fail("window is not opened")
end
if not ui:find("view.lanes", 1, true) then
	fail("window does not draw lanes")
end
if ui:find("WindowFlags_NoDocking", 1, true) then
	fail("window refuses docking")
end
if ui:find("Main_OnCommand", 1, true) then
	fail("window closes the arrange view")
end
if ui:find("BeginTable", 1, true) then
	fail("window draws a marker table")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
