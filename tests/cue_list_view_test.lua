package.path = "src/?.lua;" .. package.path

local view = require("cue_list")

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

local source = assert(io.open("src/cue_list.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local cues = {
	{ marker_id = 2, time = 2, folder = "Main", cue_number = "", cue_name = "hit", command = "" },
	{ marker_id = 8, time = 10, folder = "Wash", cue_number = "4", cue_name = "lamp", command = "Go" },
	{ marker_id = 9, time = 10.2, folder = "Main", cue_number = "", cue_name = "later", command = "" },
}

local found = view.visible(cues, "hi", false, nil)
eq(#found, 1, "search keeps hit")
eq(found[1].marker_id, 2, "search cue")
eq(found[1].hit and found[1].hit.field, "cue_name", "highlight field")
eq(found[1].hit and found[1].hit.start, 1, "highlight start")
eq(found[1].hit and found[1].hit.length, 2, "highlight length")

eq(#view.visible(cues, "", false, nil), 3, "empty search hides nothing")

local main_only = view.visible(cues, "", true, "Main")
eq(#main_only, 2, "Main filter count")
eq(main_only[1].folder, "Main", "Main filter first")
eq(main_only[2].folder, "Main", "Main filter second")
eq(#view.visible(cues, "", false, "Main"), 3, "filter off shows Wash")

eq(view.last_played(cues, 5), 2, "cue at 2 is marked")
eq(view.last_played(cues, 5) == 8, false, "cue at 10 is not marked")
eq(view.last_played(cues, 1), nil, "before every cue")

eq(view.time_text({ marker_id = 9, time = 10.2 }, 8, true, 2), "-2.2s", "countdown")
eq(view.time_text({ marker_id = 2, time = 5 }, 8, true, 2), "5.000", "marked cue keeps its time")
eq(view.time_text({ marker_id = 9, time = 10.2 }, 8, false, nil), "10.200", "live off shows the cue time")

local visible_rows = view.visible(cues, "", true, "Main")
local chosen = view.select_all(visible_rows)
eq(chosen[2], true, "select all keeps the first visible cue")
eq(chosen[9], true, "select all keeps the second visible cue")
eq(chosen[8], nil, "select all skips the hidden cue")
local cleared = view.deselect_all()
eq(next(cleared), nil, "deselect all")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
