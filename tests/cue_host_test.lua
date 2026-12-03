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
eq(host.add_marker(1, "{Main} 1 missing", 0), nil, "marker add failure")
eq(#host.list_markers(), 0, "a failed add leaves no marker")

host, reaper = fresh()
host.add_cue_item(0, 3, fields(41, "old"))
local edited = host.apply_cue_fields(41, { cue_name = "new" })
eq(edited.accepted, false, "an unlinked row refuses the edit")
eq(edited.reason, "unlinked", "the refusal names the missing link")
eq(#host.list_markers(), 0, "a missing marker is not created")
eq(host.list_cue_rows()[1].cue_name, "old", "a missing marker keeps the item name")
eq(host.list_cue_rows()[1].link, "missing", "the row is unlinked")
local timed = host.apply_cue_time(41, 9)
eq(timed.reason, "unlinked", "a time edit on an unlinked row is refused")
eq(host.list_cue_rows()[1].time, 3, "a refused time edit leaves the item")
local colored = host.set_cue_color(41, 2)
eq(colored.reason, "unlinked", "a color edit on an unlinked row is refused")
local created = host.relink_cue(41)
eq(type(created), "number", "re-create assigns a marker id")
local restored = host.list_cue_rows()[1]
eq(restored.link, "ok", "re-create restores the link")
eq(restored.marker_id, created, "the item stores the new id")
eq(restored.time, 3, "re-create keeps the item time")
eq(#reaper.undo_blocks, 1, "re-create is one undo step")
eq(reaper.undo_blocks[1], "TCM Re-create marker", "the undo step is named in English")

host, reaper = fresh()
local shared = host.add_marker(1, "{Main} 1 one", 0)
host.add_cue_item(0, 1, fields(shared, "one"))
host.add_cue_item(0, 5, fields(shared, "two"))
eq(#host.list_cue_rows(), 1, "a duplicate marker id is one row")
eq(host.duplicate_count(), 1, "the copy is one ignored duplicate")
host.apply_cue_fields(shared, { cue_name = "renamed" })
local rows = host.list_cue_rows()
eq(rows[1].cue_name, "renamed", "the first item owns the duplicate id")
eq(rows[1].link, "ok", "the owner stays linked")
eq(rows[1].marker_id, shared, "the owner keeps the id")
host.delete_cue(shared)
eq(#host.list_markers(), 1, "a shared marker stays")
rows = host.list_cue_rows()
eq(#rows, 1, "the other item owns the marker")
eq(rows[1].cue_name, "two", "the later item becomes the owner")
eq(rows[1].link, "ok", "the remaining item is linked")
eq(rows[1].marker_id, shared, "the remaining item keeps the id")
eq(host.duplicate_count(), 0, "one remaining item is not a duplicate")

host, reaper = fresh()
eq(host.add_cue_item(0, 4, fields(nil, "batched")), nil, "a nil marker id creates no item")
eq(reaper.CountTrackMediaItems(reaper.GetTrack(0, 0)), 0, "a refused cue leaves no item")
local failed = host.add_marker(1, "{Main} 1 gone", 0)
reaper.DeleteProjectMarker(0, failed, false)
host.begin_batch()
eq(host.set_marker(failed, 2, "cached", 0), false, "a missing marker update fails")
eq(#host.list_markers(), 0, "a failed update caches no marker")
host.end_batch()
local kept = host.add_marker(1, "{Main} 1 kept", 0)
host.add_cue_item(0, 1, fields(kept, "kept"))
reaper.fail_next_marker = true
eq(host.insert_cue_at(kept, 2), false, "a failed marker add creates no cue")
eq(#host.list_cue_rows(), 1, "the failed add leaves the existing row")
eq(host.list_cue_rows()[1].link, "ok", "the existing row stays linked")
eq(#host.list_markers(), 1, "the failed add caches no marker")

host, reaper = fresh()
local early = host.add_marker(0, "{Main} 1 early", 0)
local late = host.add_marker(4, "{Main} 2 late", 0)
host.add_cue_item(0, 0, fields(early, "early"))
host.add_cue_item(0, 4, fields(late, "late"))
host.begin_batch()
local between = host.insert_cue_at(early, 2)
host.end_batch()
eq(type(between), "number", "add between cues creates a marker")
local between_length = nil
local gap_track = reaper.GetTrack(0, 0)
for index = 0, reaper.CountTrackMediaItems(gap_track) - 1 do
	local gap_item = reaper.GetTrackMediaItem(gap_track, index)
	local gap_pos = reaper.GetMediaItemInfo_Value(gap_item, "D_POSITION")
	if math.abs(gap_pos - 2) < 0.001 then
		between_length = reaper.GetMediaItemInfo_Value(gap_item, "D_LENGTH")
	end
end
eq(between_length, 2, "a batched add uses the gap, not half a second")

host, reaper = fresh()
local planned_id = host.add_marker(4, "{Main} 1 planned", 0)
host.add_cue_item(0, 4, fields(planned_id, "planned"))
eq(item_length(reaper, 0), 4, "add outside a batch uses the planned length")
eq(#host.list_cue_rows(), 1, "a linked cue is one row")

host, reaper = fresh()
local plain = reaper.AddMediaItemToTrack(reaper.GetTrack(0, 0))
reaper.GetSetMediaItemInfo_String(plain, "P_EXT:TCM", "cue_name=plain\ncommand=Go\n", true)
eq(#host.list_cue_rows(), 0, "an item without a marker id is not a cue")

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
eq(#host.list_markers(), 0, "a batched delete removes every marker")

host, reaper = fresh()
local keep = host.add_marker(1, "{Main} 1 keep", 0)
local gone = host.add_marker(3, "{Main} 2 gone", 0)
host.add_cue_item(0, 1, fields(keep, "keep"))
host.add_cue_item(0, 3, fields(gone, "gone"))
host.begin_batch()
host.delete_cue(gone)
host.end_batch()
eq(#host.list_cue_rows(), 1, "a batched delete leaves the other cue")
eq(#host.list_markers(), 1, "deleting one cue removes only its marker")
eq(item_length(reaper, 0) > 0, true, "a batched delete still plans the remaining length")

host, reaper = fresh()
local landed = host.land_markers()
eq(#landed.items, 0, "an empty project lands no item")
eq(reaper.CountTracks(0), 1, "landing nothing creates no track")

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

host, reaper = fresh()
local legacy_id = host.add_marker(3, "old name", 0)
local legacy_item = reaper.AddMediaItemToTrack(reaper.GetTrack(0, 0))
reaper.SetMediaItemInfo_Value(legacy_item, "D_POSITION", 3)
reaper.GetSetMediaItemInfo_String(legacy_item, "P_NOTES", "keep this\ncommand=Go\ncue_name=spot\nmarker=" .. legacy_id, true)
local before = #reaper.undo_blocks
local legacy_rows = host.list_cue_rows()
eq(#legacy_rows, 1, "a legacy item is a cue")
eq(legacy_rows[1].cue_name, "spot", "the legacy name is read")
eq(legacy_rows[1].link, "ok", "the legacy marker stays linked")
eq(legacy_rows[1].time, 3, "the item time stays")
eq(#reaper.undo_blocks, before + 1, "the move is one undo step")
eq(reaper.undo_blocks[#reaper.undo_blocks], "TCM Migrate", "the undo step is named in English")
local _, legacy_notes = reaper.GetSetMediaItemInfo_String(legacy_item, "P_NOTES", "", false)
eq(legacy_notes, "keep this", "other note text stays")
local _, legacy_state = reaper.GetSetMediaItemInfo_String(legacy_item, "P_EXT:TCM", "", false)
eq(legacy_state:find("cue_name=spot", 1, true) ~= nil, true, "the extended state carries the name")
eq(legacy_state:find("marker=" .. legacy_id, 1, true) ~= nil, true, "the extended state carries the marker id")
local legacy_marker = host.list_markers()[1]
eq(legacy_marker.name, "old name", "the marker name stays")
eq(legacy_marker.pos, 3, "the marker time stays")
reaper.SetMediaTrackInfo_Value(reaper.GetTrack(0, 0), "I_CUSTOMCOLOR", 1)
host.list_cue_rows()
eq(#reaper.undo_blocks, before + 1, "a second read adds no undo step")

host, reaper = fresh()
local held_id = host.add_marker(3, "held", 0)
local held_item = reaper.AddMediaItemToTrack(reaper.GetTrack(0, 0))
reaper.SetMediaItemInfo_Value(held_item, "D_POSITION", 3)
reaper.GetSetMediaItemInfo_String(held_item, "P_NOTES", "command=Go\ncue_name=later\nmarker=" .. held_id, true)
host.begin_batch()
host.list_cue_rows()
host.end_batch()
eq(#reaper.undo_blocks, 0, "a batched read does not migrate")
host.list_cue_rows()
eq(#reaper.undo_blocks, 1, "the next quiet read migrates")
eq(reaper.undo_blocks[1], "TCM Migrate", "the quiet read names the undo step")

harness.ok()
