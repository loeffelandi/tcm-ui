package.path = "src/?.lua;" .. package.path

local timecode = require("timecode")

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

local source = assert(io.open("src/timecode.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

eq(timecode.format(1, 30), "00:00:01:00", "one second at 30")
eq(timecode.format(1, 25), "00:00:01:00", "one second at 25")
eq(timecode.format(1, nil), "00:00:01:00", "fallback at one second")
eq(timecode.format(1, 0), "00:00:01:00", "zero rate uses 30")
eq(timecode.format(1 / 30, nil), "00:00:00:01", "one frame at 30")
eq(timecode.format(3600, 30), "01:00:00:00", "one hour")
eq(timecode.format(1, 29.97), "00:00:01:00", "one second at 29.97")
eq(timecode.format(30, 29.97), "00:00:30:00", "thirty seconds at 29.97")
eq(timecode.format(60, 23.976), "00:01:00:00", "one minute at 23.976")
eq(timecode.format(1, 24), "00:00:01:00", "one second at 24")

local start_at, length = timecode.fit(0, 10, 3600)
eq(start_at, 3590, "playhead enters the span")
eq(length, 10, "span length stays")
eq(start_at <= 3600 and 3600 <= start_at + length, true, "playhead inside")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
