package.path = "src/?.lua;" .. package.path

local frames = require("project_frame_rate")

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

local rate_25 = frames.plan(25)
local rate_30 = frames.plan(30)
eq(rate_25 and rate_25.base, 25, "25 base")
eq(rate_25 and rate_25.preset, 2, "25 preset")
eq(rate_25 and rate_25.drop, 0, "25 drop")
eq(rate_30 and rate_30.base, 30, "30 base")
eq(rate_30 and rate_30.preset, 5, "30 preset")
eq(rate_30 and rate_30.drop, 0, "30 drop")
eq(frames.plan(24), nil, "24 is not a choice")
eq(frames.plan(0), nil, "zero is not a choice")
eq(frames.display(nil), 30, "missing rate")
eq(frames.display(0), 30, "zero rate")
eq(frames.display(-1), 30, "negative rate")
eq(frames.display(24), 24, "another rate stays visible")

local source = assert(io.open("src/project_frame_rate.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local host = assert(io.open("src/reaper_host.lua", "r"))
local host_body = host:read("*a")
host:close()
if host_body:find("PROJECT_FPS", 1, true) then
	fail("host sets the rate through PROJECT_FPS")
end
if not host_body:find("projfrbase", 1, true) then
	fail("host does not write projfrbase")
end

local script = assert(io.open("scripts/tcm-cues.lua", "r"))
local script_body = script:read("*a")
script:close()
if not script_body:find("Framerate", 1, true) then
	fail("cue list has no Framerate control")
end
if not script_body:find("TCM Framerate", 1, true) then
	fail("cue list has no undo name")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
