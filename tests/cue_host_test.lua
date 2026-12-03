local harness = require("harness")
local eq = harness.eq
local fake = require("fake_reaper")
local hostmod = require("reaper_host")

local function fresh()
	local reaper = fake.new()
	_G.reaper = reaper
	reaper.InsertTrackAtIndex(0, true)
	return hostmod.new(), reaper
end

local function fields(marker_id, name)
	return {
		command = "",
		cue_number = "1",
		cue_name = name,
		cue_command = "",
		fade = "",
		delay = "",
		marker_id = marker_id,
	}
end

local function item_length(reaper, item_index)
	local track = reaper.GetTrack(0, 0)
	local item = reaper.GetTrackMediaItem(track, item_index)
	return reaper.GetMediaItemInfo_Value(item, "D_LENGTH")
end

local host, reaper = fresh()
reaper.fail_next_marker = true
eq(host.add_marker(1, "{Main} 1 missing", 0), -1, "marker add failure")
eq(#host.list_markers(), 0, "a failed add leaves no marker")

host, reaper = fresh()
host.add_cue_item(0, 3, fields(41, "old"))
local edited = host.apply_cue_fields(41, { cue_name = "new" })
eq(edited.accepted, true, "a missing marker still parses the edit")
eq(#host.list_markers(), 0, "a missing marker is not created")
eq(host.list_cue_rows()[1].cue_name, "old", "a missing marker keeps the item name")

host, reaper = fresh()
local shared = host.add_marker(1, "{Main} 1 one", 0)
host.add_cue_item(0, 1, fields(shared, "one"))
host.add_cue_item(0, 5, fields(shared, "two"))
eq(#host.list_cue_rows(), 2, "a duplicate marker id is two items")
host.apply_cue_fields(shared, { cue_name = "renamed" })
local rows = host.list_cue_rows()
eq(rows[1].cue_name, "renamed", "the first item owns the duplicate id")
eq(rows[2].cue_name, "two", "the later duplicate item is left alone")
eq(rows[1].marker_id, shared, "both rows still carry the id")
eq(rows[2].marker_id, shared, "the duplicate id is unchanged")

host, reaper = fresh()
host.begin_batch()
local _, position = host.add_cue_item(0, 4, fields(nil, "batched"))
eq(position, 4, "add inside a batch keeps the position")
eq(item_length(reaper, 0), 0, "add inside a batch leaves the default length")
host.end_batch()

host, reaper = fresh()
host.add_cue_item(0, 4, fields(nil, "planned"))
eq(item_length(reaper, 0), 4, "add outside a batch uses the planned length")

host, reaper = fresh()
local first = host.add_marker(1, "{Main} 1 early", 0)
local second = host.add_marker(5, "{Main} 2 late", 0)
host.add_cue_item(0, 1, fields(first, "early"))
host.add_cue_item(0, 5, fields(second, "late"))
host.begin_batch()
host.delete_cue(first)
host.delete_cue(second)
host.end_batch()
eq(#host.list_cue_rows(), 0, "a batched delete removes every cue")
eq(reaper.CountTrackMediaItems(reaper.GetTrack(0, 0)), 0, "a batched delete removes every item")

host, reaper = fresh()
local keep = host.add_marker(1, "{Main} 1 keep", 0)
local gone = host.add_marker(3, "{Main} 2 gone", 0)
host.add_cue_item(0, 1, fields(keep, "keep"))
host.add_cue_item(0, 3, fields(gone, "gone"))
host.begin_batch()
host.delete_cue(gone)
host.end_batch()
eq(#host.list_cue_rows(), 1, "a batched delete leaves the other cue")
eq(item_length(reaper, 0) > 0, true, "a batched delete still plans the remaining length")

host, reaper = fresh()
local follow_marker = host.add_marker(1, "{Main} 1 follow", 0)
host.add_cue_item(0, 1, fields(follow_marker, "follow"))
local follow_track = reaper.GetTrack(0, 0)
local follow_item = reaper.GetTrackMediaItem(follow_track, 0)
reaper.SetMediaItemSelected(follow_item, true)
local count, ids = host.selected_cue_markers()
eq(count, 1, "one selected item is counted")
eq(ids[1], follow_marker, "the selected cue item reports its marker")
local plain_item = reaper.AddMediaItemToTrack(follow_track)
reaper.SetMediaItemSelected(plain_item, true)
count, ids = host.selected_cue_markers()
eq(count, 2, "a cue and another item are two selected items")
eq(#ids, 1, "only the cue item reports a marker")
reaper.SetMediaItemSelected(follow_item, false)
count, ids = host.selected_cue_markers()
eq(count, 1, "the remaining selected item is counted")
eq(#ids, 0, "an item that is not a cue reports no marker")

harness.ok()
