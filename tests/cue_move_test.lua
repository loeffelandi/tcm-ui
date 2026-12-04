local move = require("cue_move")
local harness = require("harness")
local fail, eq = harness.fail, harness.eq

local source = assert(io.open("src/cue_move.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local function cue(id, folder, subtrack, item)
	return {
		marker_id = id,
		folder = folder,
		subtrack = subtrack or "",
		link = "ok",
		item = item or { id = id },
		time = 2,
		command = "",
		cue_number = "1",
		cue_name = "hit",
		cue_command = "",
		fade = "",
		delay = "",
	}
end

local function tracks_main_video()
	return {
		{ name = "Main", depth = 0 },
		{ name = "Video", depth = 0 },
	}
end

local function plan_to(tracks, cues, executor, track, extra)
	local request = {
		cues = cues,
		tracks = tracks,
		targets = { cues[1].marker_id },
		executor = executor,
		track = track,
	}
	for key, value in pairs(extra or {}) do
		request[key] = value
	end
	return move.plan(request)
end

local item = { id = 3 }
local main = cue(3, "Main", "", item)
local planned = plan_to(tracks_main_video(), { main }, "Wash", "")
eq(planned.accepted, false, "a missing executor is refused")
eq(planned.message, "The executor is gone.", "the missing executor is named")

local wash_tracks = {
	{ name = "Wash", depth = 0 },
	{ name = "Main", depth = 0 },
}
local both = {
	main,
	cue(4, "Wash", "", { id = 4 }),
}
planned = plan_to(wash_tracks, both, "Wash", "")
eq(planned.accepted, true, "a move onto another executor is accepted")
eq(planned.noop, false, "a move onto another executor writes")
eq(#planned.moves, 1, "one cue moves")
eq(planned.moves[1].marker_id, 3, "the marker id stays")
eq(planned.moves[1].item, item, "the item stays")
eq(planned.moves[1].time, 2, "the time stays")
eq(planned.moves[1].name, "{Wash} 1 hit", "the marker uses the destination executor")

local drums_tracks = {
	{ name = "Main", depth = 1 },
	{ name = "Drums", depth = -1 },
	{ name = "Video", depth = 0 },
}
local on_main = cue(3, "Main", "", item)
planned = plan_to(drums_tracks, { on_main }, "Main", "Drums")
eq(planned.accepted, true, "a move inside the executor is accepted")
eq(planned.moves[1].name, nil, "the same executor keeps the marker name")
eq(planned.moves[1].time, 2, "the time stays on the same executor")

planned = plan_to(drums_tracks, { cue(3, "Main", "Drums", item) }, "Main", "Drums")
eq(planned.accepted, true, "a cue already on the track is accepted")
eq(planned.noop, true, "a cue already on the track is a no-op")
eq(#planned.moves, 0, "a no-op names no write")

local function nil_targets()
	return setmetatable({}, { __len = function() return 1 end })
end

planned = plan_to(drums_tracks, { on_main }, "Main", "Drums", { targets = nil_targets() })
eq(planned.accepted, false, "a nil id is refused")
eq(planned.message, "The marker is missing.", "a nil id names the marker")

planned = plan_to(drums_tracks, { on_main }, "Main", "Drums", { targets = { -2 } })
eq(planned.message, "The marker is missing.", "a negative id names the marker")

planned = plan_to(drums_tracks, { on_main }, "Main", "Drums", { targets = { 9 } })
eq(planned.message, "The cue is gone.", "a missing cue is named")

local unlinked = cue(3, "Main", "", item)
unlinked.link = "missing"
planned = plan_to(drums_tracks, { unlinked }, "Main", "Drums")
eq(planned.message, "The marker is missing.", "an unlinked cue names the marker")

local without_item = cue(3, "Main", "")
without_item.item = nil
planned = plan_to(drums_tracks, { without_item }, "Main", "Drums")
eq(planned.message, "The cue is gone.", "a cue without an item is gone")

planned = plan_to(drums_tracks, { on_main, cue(3, "Main", "Hats", { id = 8 }) }, "Main", "Drums")
eq(planned.message, "Another cue still uses this marker.", "a second item with the id is refused")

planned = plan_to(drums_tracks, { on_main }, "Main", "Drums", { shared = { [3] = true } })
eq(planned.message, "Another cue still uses this marker.", "a shared marker outside the rows is refused")

planned = plan_to(drums_tracks, { on_main }, "Main", "Gone")
eq(planned.message, "The track is gone.", "a missing track is named")

local second = cue(8, "Main", "", { id = 8 })
second.time = 5
second.cue_number = "2"
second.cue_name = "lamp"
planned = move.plan({
	cues = { on_main, second },
	tracks = drums_tracks,
	targets = { 3, 8 },
	executor = "Wash",
	track = "",
})
-- Wash is not an executor here.
eq(planned.message, "The executor is gone.", "Wash without a track is gone")

local with_wash = {
	{ name = "Wash", depth = 0 },
	{ name = "Main", depth = 1 },
	{ name = "Drums", depth = -1 },
}
local wash_cue = cue(4, "Wash", "", { id = 4 })
planned = move.plan({
	cues = { on_main, second, wash_cue },
	tracks = with_wash,
	targets = { 3, 8 },
	executor = "Wash",
	track = "",
})
eq(#planned.moves, 2, "both targets move")
eq(planned.moves[1].name, "{Wash} 1 hit", "the first marker is rewritten")
eq(planned.moves[2].name, "{Wash} 2 lamp", "the second marker is rewritten")
eq(planned.moves[2].time, 5, "the second cue keeps its time")

planned = move.plan({
	cues = { on_main, second },
	tracks = drums_tracks,
	targets = { 3 },
	executor = "Main",
	track = "Drums",
})
eq(#planned.moves, 1, "a target that is not selected stays")
eq(planned.moves[1].marker_id, 3, "only the target moves")

local named = move.clean_name("Main", { "Drums" }, "  Hats  ")
eq(named, "Hats", "spaces around a new name are dropped")
local empty_name, empty_message = move.clean_name("Main", { "Drums" }, "   ")
eq(empty_name, nil, "an empty name is refused")
eq(empty_message, "The track needs a name.", "an empty name is named")
local taken_name, taken_message = move.clean_name("Main", { "Drums" }, "Drums")
eq(taken_name, nil, "an existing child name is refused")
eq(taken_message, "A track with that name already exists.", "a taken name is named")
local folder_name, folder_message = move.clean_name("Main", { "Drums" }, "Main")
eq(folder_name, nil, "the executor name is refused")
eq(folder_message, "A track with that name already exists.", "the executor name is taken")

planned = move.plan({
	cues = { on_main },
	tracks = tracks_main_video(),
	targets = { 3 },
	executor = "Main",
	create = { name = "  ", color = 1 },
})
eq(planned.message, "The track needs a name.", "creating with an empty name is refused")
eq(planned.create, nil, "an empty name creates nothing")

planned = move.plan({
	cues = { cue(3, "Main", "Drums", item) },
	tracks = drums_tracks,
	targets = { 3 },
	executor = "Main",
	create = { name = "Drums", color = 1 },
})
eq(planned.message, "A track with that name already exists.", "creating a taken name is refused")

local function apply_placement(tracks, placement, child_name)
	local copy = {}
	for index, row in ipairs(tracks) do
		copy[index] = { name = row.name, depth = row.depth }
	end
	for _, edit in ipairs(placement.edits or {}) do
		copy[edit.index + 1].depth = edit.depth
	end
	table.insert(copy, placement.insert_at + 1, { name = child_name, depth = placement.depth })
	return copy
end

local function child_names(tracks, cues, executor)
	for _, entry in ipairs(move.collect(tracks, cues)) do
		if entry.name == executor then
			return entry.children
		end
	end
	return nil
end

local function outside(tracks, cues, name)
	for _, entry in ipairs(move.collect(tracks, cues)) do
		if entry.name == name then
			return false
		end
		for _, child in ipairs(entry.children) do
			if child == name then
				return false
			end
		end
	end
	return true
end

local plain = tracks_main_video()
local plain_place = move.place_child(plain, "Main")
local plain_after = apply_placement(plain, plain_place, "Drums")
eq(plain_after[1].depth, 1, "a plain executor becomes a folder")
eq(plain_after[2].name, "Drums", "the new child follows the executor")
eq(plain_after[2].depth, -1, "the new child closes the folder")
eq(plain_after[3].name, "Video", "video stays after the new child")
eq(plain_after[3].depth, 0, "video keeps its depth")
eq(outside(plain_after, { on_main }, "Video"), true, "video stays outside a plain executor")
local plain_children = child_names(plain_after, { on_main }, "Main")
eq(plain_children[#plain_children], "Drums", "the new child is the last child of a plain executor")

local closed = {
	{ name = "Main", depth = 1 },
	{ name = "Drums", depth = 0 },
	{ name = "Hats", depth = -1 },
	{ name = "Video", depth = 0 },
}
local closed_place = move.place_child(closed, "Main")
local closed_after = apply_placement(closed, closed_place, "Perc")
eq(closed_after[3].name, "Hats", "the previous closer stays")
eq(closed_after[3].depth, 0, "the previous closer gives up one level")
eq(closed_after[4].name, "Perc", "the new child follows the previous closer")
eq(closed_after[4].depth, -1, "the new child closes the existing folder")
eq(closed_after[5].name, "Video", "video stays after an existing folder")
eq(closed_after[5].depth, 0, "video keeps its depth after an existing folder")
eq(outside(closed_after, { on_main }, "Video"), true, "video stays outside an existing folder")
local closed_children = child_names(closed_after, { on_main }, "Main")
eq(closed_children[#closed_children], "Perc", "the new child is last in an existing folder")

local nested = {
	{ name = "Main", depth = 1 },
	{ name = "Drums", depth = 1 },
	{ name = "Hats", depth = -2 },
	{ name = "Video", depth = 0 },
}
local nested_place = move.place_child(nested, "Main")
local nested_after = apply_placement(nested, nested_place, "Perc")
eq(nested_after[3].depth, -1, "a closer of -2 becomes -1")
eq(nested_after[4].name, "Perc", "the new child follows a nested closer")
eq(nested_after[4].depth, -1, "the new child closes the executor")
eq(nested_after[5].name, "Video", "video stays after a nested folder")
eq(nested_after[5].depth, 0, "video keeps its depth after a nested folder")
eq(outside(nested_after, { on_main }, "Video"), true, "video stays outside a nested folder")
local nested_children = child_names(nested_after, { on_main }, "Main")
eq(nested_children[#nested_children], "Perc", "the new child is last after a nested folder")

planned = move.plan({
	cues = { on_main },
	tracks = tracks_main_video(),
	targets = { 3 },
	executor = "Main",
	create = { name = " Drums ", color = 4 },
})
eq(planned.accepted, true, "a new child is accepted")
eq(planned.create.name, "Drums", "the stored name is trimmed")
eq(planned.create.color, 4, "the new child keeps its color")
eq(planned.create.depth, -1, "the planned child depth is -1")
eq(planned.track, "Drums", "the cues move onto the new child")
eq(#planned.moves, 1, "the cue moves onto the new child")
eq(planned.moves[1].name, nil, "a new child of the same executor keeps the marker name")
eq(planned.depth_edits[1].depth, 1, "the plain executor depth becomes 1")

local listed = move.collect(wash_tracks, both)
eq(listed[1].name, "Wash", "executors stay in project order")
eq(listed[2].name, "Main", "the later executor follows")
local main_children = child_names(closed, { on_main }, "Main")
eq(main_children[1], "Drums", "the first child stays first")
eq(main_children[2], "Hats", "the second child follows")

local fake = require("fake_reaper")
local hostmod = require("reaper_host")
local colors = require("cue_color")

local function named_track(reaper, name)
	for index = 0, reaper.CountTracks(0) - 1 do
		local track = reaper.GetTrack(0, index)
		local _, got = reaper.GetSetMediaTrackInfo_String(track, "P_NAME", "", false)
		if got == name then
			return track, index
		end
	end
	return nil
end

local function marker_name(host, id)
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == id then
			return marker.name
		end
	end
	return nil
end

local function show(reaper, host)
	reaper.InsertTrackAtIndex(0, true)
	reaper.InsertTrackAtIndex(1, true)
	reaper.InsertTrackAtIndex(2, true)
	reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, 0), "P_NAME", "Main", true)
	reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, 1), "P_NAME", "Wash", true)
	reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, 2), "P_NAME", "Video", true)
	local main_id = host.add_marker(2, "{Main} 1 hit", 0)
	host.add_cue_item(0, 2, {
		command = "",
		cue_number = "1",
		cue_name = "hit",
		cue_command = "",
		fade = "",
		delay = "",
		marker_id = main_id,
	})
	local wash_id = host.add_marker(4, "{Wash} 2 lamp", 0)
	host.add_cue_item(1, 4, {
		command = "",
		cue_number = "2",
		cue_name = "lamp",
		cue_command = "",
		fade = "",
		delay = "",
		marker_id = wash_id,
	})
	host.list_cue_rows()
	local main_track = named_track(reaper, "Main")
	local item = reaper.GetTrackMediaItem(main_track, 0)
	return main_id, wash_id, item
end

local function fresh()
	local reaper = fake.new()
	_G.reaper = reaper
	return hostmod.new(), reaper
end

local host, reaper = fresh()
local main_id, _, item = show(reaper, host)
local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
local length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
local fadein = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN")
local blocks = #reaper.undo_blocks
local moved = host.move_cues({ targets = { main_id }, executor = "Wash", create = { name = " Drums ", color = 4 } })
eq(moved.accepted, true, "the host accepts the new child")
eq(#reaper.undo_blocks, blocks + 1, "the move adds one undo")
eq(reaper.undo_blocks[#reaper.undo_blocks], "TCM Move", "the undo is TCM Move")
local flags = reaper.undo_flags[#reaper.undo_flags]
eq(type(flags) == "number" and (flags & 1) ~= 0 and (flags & 4) ~= 0 and (flags & 8) ~= 0, true, "TCM Move records the track, the item, and the marker")
local drums = named_track(reaper, "Drums")
eq(reaper.GetTrackMediaItem(drums, 0), item, "the same item sits on the new child")
eq(reaper.GetMediaItemInfo_Value(item, "D_POSITION"), position, "the move keeps the position")
eq(reaper.GetMediaItemInfo_Value(item, "D_LENGTH"), 2, "the cue takes the gap to the next cue on Wash")
eq(reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN"), fadein, "the move keeps the fade-in")
eq(marker_name(host, main_id), "{Wash} 1 hit", "the applied marker uses Wash")
eq(reaper.GetMediaTrackInfo_Value(drums, "I_CUSTOMCOLOR"), colors.store_color(4), "the new child stores the track color")
eq(reaper.GetMediaTrackInfo_Value(named_track(reaper, "Wash"), "I_FOLDERDEPTH"), 1, "the first child makes Wash a folder")
eq(reaper.GetMediaTrackInfo_Value(drums, "I_FOLDERDEPTH"), -1, "the applied child closes Wash")
eq(reaper.GetMediaTrackInfo_Value(named_track(reaper, "Video"), "I_FOLDERDEPTH"), 0, "video stays outside Wash")
eq(reaper.Undo_DoUndo(), true, "TCM Move can be undone")
eq(named_track(reaper, "Drums"), nil, "undo removes the first child")
eq(reaper.GetMediaTrackInfo_Value(named_track(reaper, "Wash"), "I_FOLDERDEPTH"), 0, "undo leaves Wash plain")
local restored = reaper.GetTrackMediaItem(named_track(reaper, "Main"), 0)
eq(restored ~= nil, true, "undo puts the item back on Main")
eq(reaper.GetMediaItemInfo_Value(restored, "D_LENGTH"), length, "undo restores the length")
eq(marker_name(host, main_id), "{Main} 1 hit", "undo restores the marker name")
eq(reaper.CountTracks(0), 3, "undo leaves the original tracks")

host, reaper = fresh()
main_id = show(reaper, host)
local cleared = host.move_cues({ targets = { main_id }, executor = "Wash", create = { name = "Hats", color = 0 } })
eq(cleared.accepted, true, "a cleared color still creates the child")
eq(reaper.GetMediaTrackInfo_Value(named_track(reaper, "Hats"), "I_CUSTOMCOLOR"), 0, "a cleared color stores no custom color")

host, reaper = fresh()
main_id, _, item = show(reaper, host)
local same = host.move_cues({ targets = { main_id }, executor = "Main", track = "" })
eq(same.noop, true, "the host treats the current track as a no-op")
eq(#reaper.undo_blocks, 0, "a no-op adds no undo")
local refused = host.move_cues({ targets = { -1 }, executor = "Main", track = "" })
eq(refused.accepted, false, "a negative id is refused by the host")
eq(#reaper.undo_blocks, 0, "a refusal adds no undo")

host, reaper = fresh()
main_id = show(reaper, host)
reaper.fail_next_set = true
local failed = host.move_cues({ targets = { main_id }, executor = "Wash", create = { name = "Drums", color = 4 } })
eq(failed.accepted, false, "a failed marker write is refused")
eq(failed.message, "The marker write failed.", "the failed write names itself")
eq(host.take_note_notice(), "The marker write failed.", "the failed write sets the notice")
local kept = false
for _, name in ipairs(reaper.undo_blocks) do
	if name == "TCM Move" then
		kept = true
	end
end
eq(kept, false, "a failed write does not keep TCM Move")
eq(named_track(reaper, "Drums"), nil, "a failed write leaves no new track")
eq(reaper.GetTrackMediaItem(named_track(reaper, "Main"), 0) ~= nil, true, "a failed write leaves the cue on Main")
eq(marker_name(host, main_id), "{Main} 1 hit", "a failed write leaves the marker name")

host, reaper = fresh()
reaper.InsertTrackAtIndex(0, true)
reaper.InsertTrackAtIndex(1, true)
reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, 0), "P_NAME", "Main", true)
reaper.SetMediaTrackInfo_Value(reaper.GetTrack(0, 0), "I_FOLDERDEPTH", 1)
reaper.GetSetMediaTrackInfo_String(reaper.GetTrack(0, 1), "P_NAME", "Drums", true)
reaper.SetMediaTrackInfo_Value(reaper.GetTrack(0, 1), "I_FOLDERDEPTH", -1)
main_id = host.add_marker(2, "{Main} 1 hit", 0)
host.add_cue_item(0, 2, {
	command = "",
	cue_number = "1",
	cue_name = "hit",
	cue_command = "",
	fade = "",
	delay = "",
	marker_id = main_id,
})
local onto = host.move_cues({ targets = { main_id }, executor = "Main", track = "Drums" })
eq(onto.accepted, true, "the host moves onto an existing child")
eq(reaper.GetTrackMediaItem(named_track(reaper, "Drums"), 0) ~= nil, true, "the item sits on Drums")
eq(marker_name(host, main_id), "{Main} 1 hit", "an existing child keeps the marker name")
eq(reaper.undo_blocks[#reaper.undo_blocks], "TCM Move", "an existing child is one TCM Move")

harness.ok()
