package.path = "src/?.lua;" .. package.path

local program = require("program_item")

local function fail(message)
	io.stderr:write(message .. "\n")
	os.exit(1)
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

local source = assert(io.open("src/program_item.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("program item references the host")
end

eq(program.is_timecode_track("TC Mr24h"), true, "tc prefix")
eq(program.is_timecode_track("TC"), true, "tc alone")
eq(program.is_timecode_track("LTC"), true, "ltc word")
eq(program.is_timecode_track("bus LTC in"), true, "ltc inside")
eq(program.is_timecode_track("MYLTC"), false, "ltc glued on")
eq(program.is_timecode_track("Picture"), false, "picture track")

local items = {
	{ id = "tc", track = "TC Mr24h", video = false },
	{ id = "video", track = "Picture", video = true },
	{ id = "room", track = "Room", video = false },
}

local chosen = program.resolve(items, nil)
eq(chosen.id, "video", "video over timecode")

local kept, ok = program.accept(items, "video", "tc")
eq(ok, false, "timecode choice refused")
eq(kept, "video", "previous choice stays")
eq(program.resolve(items, kept).id, "video", "resolve keeps video")

local manual, accepted = program.accept(items, nil, "room")
eq(accepted, true, "audio choice accepted")
eq(program.resolve(items, manual).id, "room", "manual item")
eq(program.resolve(items, nil).id, "video", "clear returns to video")

local audio_only = {
	{ id = "bed", track = "Bed", video = false },
}
eq(program.resolve(audio_only, nil), nil, "no video yields nothing")
local refused, still = program.accept(audio_only, nil, "missing")
eq(still, false, "missing item refused")
eq(refused, nil, "no previous choice")
