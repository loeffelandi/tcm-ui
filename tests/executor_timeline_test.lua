local timeline = require("executor_timeline")
local mr24 = require("fixtures.mr24")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local source = assert(io.open("src/executor_timeline.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local function markers_of(rows)
	local list = {}
	for _, row in ipairs(rows) do
		list[#list + 1] = { id = row.id, name = row.name }
	end
	return list
end

local existing = markers_of(mr24)
existing[#existing + 1] = { id = 50, name = "old" }
existing[#existing + 1] = { id = 60, name = "other" }

local function cue(fields)
	return {
		key = fields.key or "cue",
		time = fields.time or 2,
		marker_id = fields.marker_id,
		folder = fields.folder or "Main",
		subtrack = fields.subtrack,
		command = fields.command,
		cue_number = fields.cue_number,
		cue_name = fields.cue_name,
		cue_command = fields.cue_command,
		fade = fields.fade,
		delay = fields.delay,
	}
end

local hit = timeline.plan({
	cue({
		key = "drums",
		marker_id = 50,
		subtrack = "Drums",
		command = "Go",
		cue_number = "1",
		cue_name = "hit",
	}),
}, { 50 }, existing)
eq(hit.writes[1].name, "{Main} <Go> 1 hit", "drums cue uses Main")
eq(hit.writes[1].marker_id, 50, "drums marker id")
eq(#hit.deletes, 0, "drums cue deletes nothing")
eq(hit.writes[1].name:find("Drums", 1, true), nil, "sub-track name is not the executor")

local other = timeline.plan({
	cue({
		key = "other",
		time = 4,
		marker_id = 60,
		subtrack = "Other",
		cue_number = "0.1",
		fade = "0",
	}),
}, { 60 }, existing)
eq(other.writes[1].name, "{Main} 0.1 [fade=0]", "other cue uses Main")

local off = timeline.plan({
	cue({
		subtrack = "Drums",
		command = "Off",
	}),
}, {}, existing)
eq(off.writes[1].name, "{Main} <Off>", "off invents no cue number")

local moved = timeline.plan({
	cue({
		key = "drums",
		marker_id = 50,
		subtrack = "Other",
		command = "Go",
		cue_number = "1",
		cue_name = "hit",
	}),
}, { 50 }, existing)
eq(moved.writes[1].marker_id, 50, "move keeps the marker id")
eq(moved.writes[1].name, "{Main} <Go> 1 hit", "move keeps Main")

local renamed = timeline.plan({
	cue({
		key = "drums",
		marker_id = 50,
		folder = "Wash",
		subtrack = "Drums",
		command = "Go",
		cue_number = "1",
		cue_name = "hit",
	}),
}, { 50 }, existing)
eq(renamed.writes[1].name, "{Wash} <Go> 1 hit", "rename rewrites the executor")

local removed = timeline.plan({
	cue({
		key = "kept",
		marker_id = 60,
		subtrack = "Other",
		cue_number = "0.1",
		fade = "0",
	}),
}, { 50, 60 }, existing)
eq(#removed.deletes, 1, "one owned marker deleted")
eq(removed.deletes[1], 50, "deleted cue's marker")
eq(removed.writes[1].marker_id, 60, "remaining cue stays")

local missing = timeline.plan({
	cue({
		key = "gone",
		marker_id = 77,
		cue_number = "1",
		cue_name = "hit",
	}),
}, { 77 }, existing)
eq(missing.writes[1].marker_id, nil, "missing marker is created again")
eq(missing.writes[1].name, "{Main} 1 hit", "missing marker still has a name")
eq(#missing.deletes, 0, "a missing marker is not deleted")

local hostmod = require("reaper_host")
local roles, folders = hostmod.assign_tracks({
	{ name = "Main", index = 0, depth = 1 },
	{ name = "Drums", index = 1, depth = 0 },
	{ name = "Other", index = 2, depth = -1 },
})
eq(roles[1].folder, "Main", "flat folder")
eq(roles[1].subtrack, "", "folder track has no sub-track")
eq(roles[2].subtrack, "Drums", "first child")
eq(roles[3].folder, "Main", "closing child stays in the folder")
eq(#folders[1].children, 2, "flat folder has two children")

local nested_roles, nested_folders = hostmod.assign_tracks({
	{ name = "Main", index = 0, depth = 1 },
	{ name = "Bus", index = 1, depth = 1 },
	{ name = "Kick", index = 2, depth = -1 },
	{ name = "Other", index = 3, depth = -1 },
})
eq(nested_roles[3].folder, "Main", "nested cue uses the outer executor")
eq(nested_roles[4].folder, "Main", "track after a nested folder stays inside")
eq(#nested_folders[1].children, 3, "outer folder keeps every child")

local loose_roles, loose_folders = hostmod.assign_tracks({
	{ name = "Main", index = 0, depth = 0, has_cues = true },
})
eq(loose_roles[1], nil, "a cue flag on a plain track is not an executor")
eq(#loose_folders, 0, "a cue flag adds no folder")

local plain_roles, plain_folders = hostmod.assign_tracks({
	{ name = "Video", index = 0, depth = 0, has_cues = false },
})
eq(plain_roles[1], nil, "a plain track is not an executor")
eq(#plain_folders, 0, "a plain track adds no folder")

local shifted_roles = hostmod.assign_tracks({
	{ name = "Audio", index = 0, depth = 0 },
	{ name = "TC", index = 1, depth = 0 },
	{ name = "Main", index = 2, depth = 1 },
	{ name = "Marker", index = 3, depth = 0 },
	{ name = "Drums", index = 4, depth = 0 },
	{ name = "Other", index = 5, depth = 0 },
	{ name = "Test", index = 6, depth = -1 },
})
eq(shifted_roles[3].subtrack, "", "Main stays the folder track")
eq(shifted_roles[4].subtrack, "Marker", "Marker stays on its own track")
eq(shifted_roles[6].subtrack, "Other", "Other stays on its own track")
eq(shifted_roles[1], nil, "a leading audio track is not an executor")

local untouched = timeline.plan({}, {}, markers_of(mr24))
eq(#untouched.writes, 0, "no cues write nothing")
eq(#untouched.deletes, 0, "Mr24 markers are not deleted")
eq(#mr24, 40, "fixture has 40 markers")

eq(timeline.item_line({ cue_number = "4", cue_name = "hit" }), "4 hit", "number and name")
eq(timeline.item_line({ cue_number = "4", cue_name = "" }), "4", "number only")
eq(timeline.item_line({ cue_number = "", cue_name = "hit" }), "hit", "name only")
eq(timeline.item_line({ cue_number = "", cue_name = "" }), "", "neither number nor name")
local drawn = timeline.item_line({
	cue_number = "4",
	cue_name = "hit",
	command = "Go",
	cue_command = "Black",
	fade = "2",
	delay = "0.5",
	marker_id = 19,
})
eq(drawn, "4 hit", "line omits the stored fields")

local hover = timeline.hover_text({
	command = "Go",
	cue_command = "Black",
	fade = "2",
	delay = "0.5",
	marker_id = 19,
})
eq(hover, "command Go\ncue command Black\nfade 2\ndelay 0.5\nmarker 19", "hover names the stored fields")

local function length_at(cues, index, mode, ending)
	return timeline.item_lengths(cues, mode, ending)[index]
end

eq(length_at({
	{ time = 10, fade = "", command = "Go" },
	{ time = 30, fade = "", command = "Go" },
}, 1, "status", nil), 20, "twenty seconds until the next cue")
eq(length_at({
	{ time = 10, fade = "", command = "Go", subtrack = "Drums" },
	{ time = 18, fade = "", command = "Go", subtrack = "Wash" },
}, 1, "status", nil), 8, "next cue is on another sub-track")
local off_lengths = timeline.item_lengths({
	{ time = 10, fade = "", command = "Go" },
	{ time = 30, fade = "", command = "Off" },
}, "status", 100)
eq(off_lengths[1], 20, "cue ends at Off")
eq(off_lengths[2], 0.5, "Off stays half a second")
local kill_lengths = timeline.item_lengths({
	{ time = 10, fade = "", command = "Go" },
	{ time = 30, fade = "2", command = "Kill" },
}, "status", 100)
eq(kill_lengths[1], 20, "cue ends at Kill")
eq(kill_lengths[2], 2, "Kill uses the longer fade")
local tied = timeline.item_lengths({
	{ time = 10, fade = "", command = "Go" },
	{ time = 10, fade = "", command = "Go" },
}, "status", 100)
eq(tied[1], 0.5, "shared time stays half a second")
eq(tied[2], 0.5, "the other shared cue stays half a second")
eq(length_at({
	{ time = 0, fade = "", delay = "5", command = "Go" },
	{ time = 20, fade = "", command = "Go" },
}, 1, "status", nil), 20, "delay does not change the length")
eq(length_at({
	{ time = 10, fade = "", command = "Go" },
}, 1, "status", 100), 90, "one cue covers the rest of the song")
eq(length_at({
	{ time = 10, fade = "", command = "Go" },
}, 1, "status", nil), 4, "no program end leaves four seconds")
eq(length_at({
	{ time = 10, fade = "", command = "Go" },
}, 1, "status", 10), 4, "a program end that is not later leaves four seconds")
eq(length_at({
	{ time = 0, fade = "10", command = "Go" },
	{ time = 6, fade = "", command = "Go" },
}, 1, "status", nil), 10, "a longer fade widens the item")
local bump = timeline.item_lengths({
	{ time = 10, fade = "", command = "Go" },
	{ time = 30, fade = "", command = "Go" },
}, "bump", 100)
eq(bump[1], 0.5, "a bump does not fill the gap")
eq(bump[2], 0.5, "the last bump ignores the program end")
eq(length_at({
	{ time = 10, fade = "3", command = "Go" },
}, 1, "bump", 100), 3, "a longer fade widens the bump")
eq(length_at({
	{ time = 10, fade = "", command = "Go" },
	{ time = 30, fade = "", command = "Go" },
}, 1, nil, nil), 20, "a missing mode is status")

eq(timeline.timecode_track("TC"), true, "a TC track is timecode")
eq(timeline.timecode_track("TC 1"), true, "a TC prefix is timecode")
eq(timeline.timecode_track("Room LTC"), true, "LTC as a word is timecode")
eq(timeline.timecode_track("LTCX"), false, "LTC inside a word is not timecode")
eq(timeline.timecode_track("Video"), false, "a video track is not timecode")
eq(timeline.program_end({
	{ track = "TC", video = true, position = 0, length = 50 },
	{ track = "Video", video = false, position = 0, length = 10 },
	{ track = "Video", video = true, position = 1, length = 99 },
}), 100, "the program ends at the first video off a timecode track")
eq(timeline.program_end({
	{ track = "Room LTC", video = true, position = 0, length = 40 },
}), nil, "a timecode video is not the program")

local host_source = assert(io.open("src/reaper_host.lua", "r"))
local host_body = host_source:read("*a")
host_source:close()
local items_source = assert(io.open("src/cue_items.lua", "r"))
local items_body = items_source:read("*a")
items_source:close()

local function slice(body, start_text, stop_text)
	local start_at = body:find(start_text, 1, true)
	if not start_at then
		return nil
	end
	local stop_at = body:find(stop_text, start_at + #start_text, true)
	if not stop_at then
		return body:sub(start_at)
	end
	return body:sub(start_at, stop_at - 1)
end

local create_body = slice(items_body, "local function create_cue_item", "\n\tlocal function ")
local add_body = slice(items_body, "function host.add_cue_item", "\n\tfunction host.")
if not create_body or not create_body:find("timeline.item_line", 1, true) or not add_body or not add_body:find("create_cue_item", 1, true) or not add_body:find("apply_planned_lengths", 1, true) then
	fail("add_cue_item does not write the take name and the planned length")
end
local delete_body = slice(items_body, "function host.delete_cue", "\n\tfunction host.")
if not delete_body or not delete_body:find("apply_planned_lengths", 1, true) then
	fail("delete_cue does not apply the planned length")
end
if not delete_body or not delete_body:find("drop_cue_from_snapshot", 1, true) then
	fail("delete_cue keeps a deleted item in the batch snapshot")
end
if not items_body:find('ValidatePtr2(0, item, "MediaItem*")', 1, true) then
	fail("planned lengths do not check a live media item")
end
local fields_source = assert(io.open("src/cue_fields.lua", "r"))
local fields_body = fields_source:read("*a")
fields_source:close()
if not fields_body:find('local ITEM_STATE = "P_EXT:TCM"', 1, true) or not fields_body:find("ITEM_STATE, encoded", 1, true) then
	fail("cue fields are not stored on the item extended state")
end
local edits_source = assert(io.open("src/cue_edits.lua", "r"))
local edits_body = edits_source:read("*a")
edits_source:close()
local scan_source = assert(io.open("src/project_scan.lua", "r"))
local scan_body = scan_source:read("*a")
scan_source:close()
if not (items_body:find("cue_fields.write", 1, true) or edits_body:find("cue_fields.write", 1, true)) or not scan_body:find("cue_fields.read", 1, true) then
	fail("the host does not delegate cue field storage")
end

local listed = timeline.display_step({
	length = 20,
	fadein = 0,
	planned = 20,
	fade = 2,
	last_length = 20,
	last_fadein = 0,
	marker_id = 19,
	stored_fade = "0",
})
eq(listed.kind, "apply", "the list sets the handle")
eq(listed.fadein, 2, "fade 2 puts the handle at 2 seconds")
eq(listed.marker_id, 19, "setting the handle keeps the marker")
local handle = timeline.display_step({
	length = 20,
	fadein = 3,
	planned = 20,
	planned_after = 20,
	fade = 2,
	last_length = 20,
	last_fadein = 2,
	marker_id = 19,
	stored_fade = "2",
})
eq(handle.kind, "fade", "the handle sets the fade")
eq(handle.fade, 3, "dragged handle stores 3")
eq(handle.length, 20, "the handle does not grow the item")
eq(handle.marker_id, 19, "the handle keeps the marker id")
local none = timeline.display_step({
	length = 20,
	fadein = 2,
	planned = 20,
	fade = 0,
	last_length = 20,
	last_fadein = 2,
	marker_id = 19,
	stored_fade = "0",
})
eq(none.kind, "apply", "fade 0 is applied")
eq(none.fadein, 0, "fade 0 has no curve")
local edge = timeline.display_step({
	length = 8,
	fadein = 1,
	planned = 20,
	fade = 2,
	last_length = 20,
	last_fadein = 2,
	marker_id = 19,
	stored_fade = "2",
})
eq(edge.kind, "edge", "a dragged edge is reset")
eq(edge.length, 20, "the edge returns to the rule")
eq(edge.fade, "2", "the edge does not change the fade")
eq(edge.marker_id, 19, "the edge keeps the marker")
local own = timeline.display_step({
	length = 20,
	fadein = 2,
	planned = 20,
	fade = 2,
	last_length = 20,
	last_fadein = 2,
	marker_id = 19,
	stored_fade = "2",
})
eq(own.kind, "apply", "the loop's own write is not an edit")
local rounded = timeline.display_step({
	length = 20,
	fadein = 1.239,
	planned = 20,
	planned_after = 20,
	fade = 1.2,
	last_length = 20,
	last_fadein = 1.2,
	marker_id = 19,
	stored_fade = "1.2",
})
eq(rounded.kind, "fade", "a rounded drag is still a fade step")
eq(rounded.fade, 1.24, "a dragged handle rounds to hundredths")
eq(rounded.fadein, 1.24, "the rounded handle is the cue fade")
eq(timeline.duration_text("2.399"), "2.4", "a stored fade rounds to hundredths")
eq(timeline.duration_text("2.3994878079774"), "2.4", "a dragged fade rounds to hundredths")
eq(timeline.duration_text("1.005"), "1.01", "a half hundredth rounds up")
eq(timeline.duration_text(""), "", "an empty fade stays empty")
eq(timeline.duration_text("abc"), "abc", "a non-number stays")

local follow_body = slice(items_body, "function host.follow_cue_items", "\n\tfunction host.")
if not follow_body or not follow_body:find("arrange.item_steps", 1, true) then
	fail("follow_cue_items does not apply the display step")
end
local arrange_follow_source = assert(io.open("src/arrange_follow.lua", "r"))
local arrange_follow_body = arrange_follow_source:read("*a")
arrange_follow_source:close()
if not arrange_follow_body:find("timeline.display_step", 1, true) then
	fail("the arrange plan does not apply the display step")
end
if not arrange_follow_body:find("timeline.hover_text", 1, true) then
	fail("the arrange plan does not build the hover text")
end
local hover_body = slice(items_body, "function host.show_cue_hover", "\n\tfunction host.")
if not hover_body or not hover_body:find("arrange.hover_text", 1, true) then
	fail("show_cue_hover does not show the hover text")
end
local arrange_source = assert(io.open("scripts/tcm-arrange.lua", "r"))
local arrange_body = arrange_source:read("*a")
arrange_source:close()
if not arrange_body:find("host.follow_cue_items()", 1, true) then
	fail("the arrange loop does not follow cue items")
end
if not arrange_body:find("host.show_cue_hover()", 1, true) then
	fail("the arrange loop does not show the cue hover")
end
if not arrange_body:find("\noffset_overlapping_items()\n", 1, true) or not arrange_body:find("Options: Offset overlapping media items vertically", 1, true) then
	fail("the arrange script does not offset overlapping items at start")
end
local offset_body = slice(items_body, "function host.enable_overlap_offset", "\n\tfunction host.")
if not items_body:find("Options: Offset overlapping media items vertically", 1, true) or not offset_body or not offset_body:find("GetToggleCommandState(command) == 0", 1, true) then
	fail("the cue list does not enable the overlap offset only when it is off")
end
local cues_source = assert(io.open("scripts/tcm-cues.lua", "r"))
local cues_body = cues_source:read("*a")
cues_source:close()
if not cues_body:find("\nhost.enable_overlap_offset()\n", 1, true) then
	fail("the cue list does not enable the overlap offset at start")
end
if not cues_body:find("host.follow_cue_items()", 1, true) then
	fail("the cue window does not follow cue fades")
end

eq(timeline.mode_name(nil), "status", "a missing choice is status")
eq(timeline.mode_name(""), "status", "an empty choice is status")
eq(timeline.mode_name("bump"), "bump", "stored bump stays bump")
eq(timeline.toggled_mode(nil), "bump", "status toggles to bump")
eq(timeline.toggled_mode("status"), "bump", "an explicit status toggles to bump")
eq(timeline.toggled_mode("bump"), "status", "bump toggles to status")
eq(timeline.mode_icon(nil), "executor-status.png", "the icon shows status")
eq(timeline.mode_icon("bump"), "executor-bump.png", "the icon shows bump")
for _, name in ipairs({ timeline.mode_icon(nil), timeline.mode_icon("bump") }) do
	local icon = io.open("icons/" .. name, "rb")
	if not icon then
		fail("missing track icon " .. name)
	else
		icon:close()
	end
end
if not scan_body:find("modes[role.folder] = mode_of", 1, true) then
	fail("item lengths do not read the folder mode")
end
local toggle_body = slice(host_body, "function host.toggle_executor_mode", "\n\tfunction host.")
if not toggle_body or not toggle_body:find("tracks.toggle_mode", 1, true) or not toggle_body:find("context.folder", 1, true) then
	fail("toggle_executor_mode does not toggle the folder")
end
local tracks_source = assert(io.open("src/executor_tracks.lua", "r"))
local tracks_body = tracks_source:read("*a")
tracks_source:close()
if not tracks_body:find("timeline.toggled_mode", 1, true) or not tracks_body:find("show_icon", 1, true) then
	fail("the track module does not toggle the mode and icon")
end
local mode_script = assert(io.open("scripts/tcm-executor-mode.lua", "r"))
local mode_body = mode_script:read("*a")
mode_script:close()
if not mode_body:find("host.toggle_executor_mode()", 1, true) then
	fail("the mode action does not toggle the selected executor")
end
local install_script = assert(io.open("scripts/install.sh", "r"))
local install_body = install_script:read("*a")
install_script:close()
if not install_body:find('write_loader "tcm-executor-mode.lua" "tcm-executor-mode.lua"', 1, true) then
	fail("the mode action is not installed")
end

harness.ok()
