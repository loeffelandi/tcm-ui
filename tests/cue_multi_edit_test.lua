package.path = "src/?.lua;" .. package.path

local editor = require("cue_editor")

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

local function same(actual, expected, message)
	eq(#actual, #expected, message .. " count")
	for index, name in ipairs(expected) do
		eq(actual[index], name, message .. " " .. index)
	end
end

local source = assert(io.open("src/cue_editor.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

same(editor.names("Bump", 6, nil), {
	"Bump", "Bump", "Bump", "Bump", "Bump", "Bump",
}, "six bumps")

same(editor.names("Bump 1", 6, nil), {
	"Bump 1", "Bump 2", "Bump 3", "Bump 4", "Bump 5", "Bump 6",
}, "count up")

local ordered = editor.rename({
	{ marker_id = 10, time = 10 },
	{ marker_id = 2, time = 2 },
}, "Bump 1", nil)
eq(ordered[1].time, 2, "earlier cue first")
eq(ordered[1].cue_name, "Bump 1", "earlier cue name")
eq(ordered[2].cue_name, "Bump 2", "later cue name")
eq(ordered[1].marker_id, 2, "earlier marker id")

same(editor.names("Hit", 6, 2), {
	"Hit", "Hit", "Hit", "Hit", "Hit", "Hit",
}, "interval without a number")

same(editor.names("Bump 1", 6, 2), {
	"Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", "Bump 2",
}, "interval from 1")

same(editor.names("Bump 3", 6, 2), {
	"Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", "Bump 4",
}, "interval from 3")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
