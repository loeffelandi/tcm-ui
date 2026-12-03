package.path = "src/?.lua;" .. package.path

local timeline = require("executor_timeline")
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
eq(loose_roles[1].folder, "Main", "cue track without children is an executor")
eq(#loose_folders, 1, "loose executor is listed")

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

local session = io.open("src/session.lua", "r")
local window = io.open("scripts/tcm-ui.lua", "r")
if not session or not window then
	fail("workspace files were removed")
else
	session:close()
	window:close()
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
