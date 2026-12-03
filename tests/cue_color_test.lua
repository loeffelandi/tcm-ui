package.path = "src/?.lua;" .. package.path

local colors = require("cue_color")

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

local green, red, blue = 1, 2, 3
eq(colors.shown(0, green), green, "first cue follows the executor")
eq(colors.shown(0, green), green, "second cue follows the executor")
eq(colors.shown(red, green), red, "cue color wins")
eq(colors.shown(red, blue), red, "owned cue stays red")
eq(colors.shown(0, blue), blue, "unowned cue follows the new executor")
eq(colors.shown(0, green), green, "color 0 has no color of its own")

local source = assert(io.open("src/cue_color.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
