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

same(editor.names("test 1", 3, nil), {
	"test 1", "test 2", "test 3",
}, "test 1 counts three")
same(editor.names("test 1x2", 3, nil), {
	"test 1", "test 2", "test 1",
}, "test 1x2 repeats")
same(editor.names("Bump 1x2", 6, nil), {
	"Bump 1", "Bump 2", "Bump 1", "Bump 2", "Bump 1", "Bump 2",
}, "syntax interval from 1")
same(editor.names("Bump 3x2", 6, nil), {
	"Bump 3", "Bump 4", "Bump 3", "Bump 4", "Bump 3", "Bump 4",
}, "syntax interval from 3")
same(editor.names("Hit", 6, nil), {
	"Hit", "Hit", "Hit", "Hit", "Hit", "Hit",
}, "a name without a number stays")

local function series(count, start, rest)
	local cues = {}
	for index = count, 1, -1 do
		cues[#cues + 1] = {
			marker_id = index,
			time = index,
			cue_number = index == 1 and start or (rest or ""),
		}
	end
	return cues
end

local function cue_numbers(cues, syntax)
	local planned = editor.number_cues(cues, syntax)
	local actual = {}
	for index, row in ipairs(planned) do
		actual[index] = row.cue_number
	end
	return actual, planned
end

local earlier = editor.number_cues({
	{ marker_id = 10, time = 10, cue_number = "8" },
	{ marker_id = 2, time = 2, cue_number = "1" },
}, "11")
eq(earlier[1].marker_id, 2, "renumber keeps the earlier marker")
eq(earlier[1].cue_number, "11", "earlier cue takes the syntax start")
eq(earlier[2].cue_number, "12", "later cue counts from the syntax")

local hit = { marker_id = 1, time = 1, cue_number = "1", cue_name = "hit" }
local lamp = { marker_id = 2, time = 2, cue_number = "4", cue_name = "lamp" }
local named = editor.number_cues({ lamp, hit }, "11")
eq(hit.cue_name, "hit", "renumber leaves the first name")
eq(lamp.cue_name, "lamp", "renumber leaves the later name")
eq(hit.marker_id, 1, "renumber leaves the first marker id")
eq(lamp.marker_id, 2, "renumber leaves the later marker id")
eq(named[1].cue_number, "11", "named cues take the start")
eq(named[2].cue_number, "12", "named cues count the later number")

same(cue_numbers(series(6, "9", "9"), "1"), {
	"1", "2", "3", "4", "5", "6",
}, "a plain start counts by one")
same(cue_numbers(series(6, "9", "9"), "1/0.01"), {
	"1", "1.01", "1.02", "1.03", "1.04", "1.05",
}, "a slash sets the step")
same(cue_numbers(series(3, "9", "9"), "1.5/0.5"), {
	"1.5", "2", "2.5",
}, "a step crosses a whole number")
same(cue_numbers(series(2, "9", "9"), "11x2/0.5"), {
	"11", "11.5",
}, "a block of two halves")
same(cue_numbers(series(4, "9", "9"), "11.2 x4/0.2"), {
	"11.2", "11.4", "11.6", "11.8",
}, "four fifths from 11.2")
same(cue_numbers(series(6, "9", "9"), "11.2 x4/0.2"), {
	"11.2", "11.4", "11.6", "11.8", "11.2", "11.4",
}, "a block of four repeats")

eq(editor.accept_edit("", "a", "cue"), "", "a letter does not appear")
eq(editor.accept_edit("1.001", "1.0012", "cue"), "1.001", "a fourth cue digit does not appear")
eq(editor.accept_edit("1.25", "1.253", "duration"), "1.25", "a third fade digit does not appear")
eq(editor.accept_edit("", "2.", "cue"), "2.", "a trailing separator can be typed")
eq(editor.accept_edit("", "2,5", "duration"), "2,5", "a comma can be typed")
eq(editor.accept_edit("1", "1/0.5", "cue"), "1", "a slash is rejected for one cue")
eq(editor.accept_edit("", "1/0.5", "syntax"), "1/0.5", "a slash is accepted for a selection")
eq(editor.accept_edit("asdf", "", "duration"), "", "backspace can clear asdf")
eq(editor.canonical_number("2,50", 2), "2.5", "a comma is stored as a point")
eq(editor.canonical_number("2.", 3), "2", "a trailing separator stores the whole number")
eq(editor.canonical_number("02", 3), "2", "leading zeros are dropped")

same(cue_numbers(series(4, "9", "9"), "1/0,5"), {
	"1", "1.5", "2", "2.5",
}, "a comma sets the same step")
same(cue_numbers(series(4, "9", "9"), "5.2X2"), {
	"5.2", "6.2", "5.2", "6.2",
}, "a capital X is the same block")

local kept = { "1", "9", "9", "9", "9", "9" }
for _, rejected in ipairs({ "1/0.009", "1/0", "1/-1", "abc", "1.0001" }) do
	same(cue_numbers(series(6, "1", "9"), rejected), kept, "text that is not syntax leaves " .. rejected)
end
same(cue_numbers(series(6, "1", "9"), ""), {
	"", "", "", "", "", "",
}, "empty clears the selection")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
