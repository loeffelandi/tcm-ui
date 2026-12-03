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
	{ marker_id = 1, time = 4 },
	{ marker_id = 5, time = 5 },
	{ marker_id = 7, time = 7 },
}

eq(view.gap_text(cues, 7), "2.000", "two seconds later")
eq(view.gap_text(cues, 1), "", "earliest cue")
eq(view.time_from_delta(cues, 1, "2"), nil, "editing the first delta")
eq(view.time_from_delta(cues, 7, "soon"), nil, "text is not a time")
eq(view.time_from_delta(cues, 7, "3"), 8, "delta 3 after 5 seconds")

local tied = {
	{ marker_id = 8, time = 5 },
	{ marker_id = 3, time = 5 },
}
eq(view.gap_text(tied, 8), "0.000", "greater marker id")
eq(view.gap_text(tied, 3), "", "smaller marker id is first")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
