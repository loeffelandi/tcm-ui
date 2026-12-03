package.path = "src/?.lua;" .. package.path

local view = require("cue_list")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. tostring(expected) .. ", got " .. tostring(actual))
	end
end

local cue = { time = 10, fade = "4", delay = "5" }
eq(view.fade_remaining(cue, 10, true), 0, "bar starts empty")
eq(view.fade_remaining(cue, 12, true), 0.5, "bar is half full")
eq(view.fade_remaining(cue, 14, true), nil, "ended fade")
eq(view.fade_remaining(cue, 9, true), nil, "cue has not started")
eq(view.fade_remaining({ time = 10, fade = "" }, 11, true), nil, "empty fade")
eq(view.fade_remaining({ time = 10, fade = "0" }, 11, true), nil, "zero fade")
eq(view.fade_remaining({ time = 10, fade = "ab" }, 11, true), nil, "fade is not a number")
eq(view.fade_remaining(cue, 12, false), nil, "live mode off")
eq(view.fade_remaining({ time = 10, fade = "2", delay = "5" }, 11, true), 0.5, "delay does not extend the bar")
eq(view.fade_remaining({ time = 10, fade = "2", delay = "5" }, 14, true), nil, "delay does not move the fade")

local later = view.time_text({ marker_id = 2, time = 20 }, 12, true, 1)
eq(later, "20.000", "zeit stays the cue time")
local rows = {
	{ marker_id = 1, time = 10 },
	{ marker_id = 2, time = 20 },
}
eq(view.delta_text(rows, 2, 12, true), "-8.0s", "countdown stays in delta")

local source = assert(io.open("src/cue_list.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local script = assert(io.open("scripts/tcm-cues.lua", "r"))
local script_body = script:read("*a")
script:close()
if not script_body:find("fade_remaining", 1, true) then
	fail("cue list does not draw from the fraction")
end
if not script_body:find('ProgressBar(ctx, remaining, -1, 0, can_pin and "" or label)', 1, true) then
	fail("fade bar overlay rides the fill")
end
if not script_body:find("DrawList_AddText", 1, true) then
	fail("cue time is not pinned in the Zeit cell")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
