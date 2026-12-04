local syntax = require("marker_syntax")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local source = assert(io.open("src/marker_syntax.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local function parsed(name, marker_number)
	local ok, fields, id = syntax.parse(name, marker_number)
	if not ok then
		fail("parse failed for " .. string.format("%q", name))
		return nil, marker_number
	end
	return fields, id
end

local fields, id = parsed("<Go> 1 {blinders}", 9)
eq(fields.executor, "blinders", "reordered executor")
eq(fields.command, "Go", "reordered command")
eq(fields.cue_number, "1", "reordered cue number")
eq(fields.cue_name, "", "reordered cue name")
eq(fields.cue_command, "", "reordered cue command")
eq(fields.fade, "", "reordered fade")
eq(fields.delay, "", "reordered delay")
eq(id, 9, "reordered marker number")
local wrote, name = syntax.write(fields)
eq(wrote, true, "reordered write ok")
eq(name, "{blinders} <Go> 1", "canonical reordered name")

fields = parsed("smoke [Top Executor smoke]")
eq(fields.cue_name, "smoke", "cue name")
eq(fields.cue_command, "Top Executor smoke", "cue command")

fields, id = parsed("3.5", 5)
eq(fields.cue_number, "3.5", "decimal cue number")
eq(fields.cue_name, "", "decimal cue name")
eq(id, 5, "decimal marker number")

fields = parsed("2 up [delay = 1.5]")
eq(fields.cue_number, "2", "delay cue number")
eq(fields.cue_name, "up", "delay cue name")
eq(fields.delay, "1.5", "delay value")

fields = parsed("")
eq(fields.executor, "", "empty executor")
eq(fields.cue_number, "", "empty cue number")
eq(fields.cue_name, "", "empty cue name")
eq(fields.cue_command, "", "empty cue command")
eq(fields.fade, "", "empty fade")
eq(fields.delay, "", "empty delay")
eq(fields.command, "", "empty command")

fields, id = parsed("2 bump 1", 3)
eq(fields.cue_number, "2", "leading cue number")
eq(fields.cue_name, "bump 1", "leading cue name")
eq(id, 3, "leading marker number")

fields, id = parsed("bump 1", 8)
eq(fields.cue_number, "", "later number cue")
eq(fields.cue_name, "bump 1", "later number name")
eq(id, 8, "later number marker")

fields, id = parsed("50.5 wushh", 13)
eq(fields.cue_number, "50.5", "plain decimal cue")
eq(fields.cue_name, "wushh", "plain decimal name")
eq(id, 13, "plain decimal marker")

wrote, name = syntax.write({
	executor = "Wash pos",
	cue_number = "0.1",
	fade = 0,
})
eq(wrote, true, "fade write ok")
eq(name, "{Wash pos} 0.1 [fade=0]", "fade without spaces")

fields, id = parsed("<Off>", 13)
eq(fields.command, "Off", "off command")
eq(fields.cue_number, "", "off cue number")
wrote, name = syntax.write(fields)
eq(name, "<Off>", "off written name")
eq(id, 13, "off marker number")

fields = parsed("<off>")
eq(fields.command, "Off", "lower case off")
wrote, name = syntax.write(fields)
eq(name, "<Off>", "canonical off")

fields = parsed("<GOTO> 4")
eq(fields.command, "Goto", "upper case goto")
eq(fields.cue_number, "4", "goto cue number")

local ok
ok, name, id = syntax.apply("Hero", { command = "Flash" }, 1)
eq(ok, false, "flash rejected")
eq(name, "Hero", "flash leaves the name")
eq(id, 1, "flash marker number")

ok, name, id = syntax.apply("", { cue_number = "3.5" }, 5)
eq(ok, true, "cue edit ok")
eq(id, 5, "cue edit keeps marker number")
eq(name:find("3.5", 1, true) ~= nil, true, "cue edit writes 3.5")

fields, id = parsed("Hero", 1)
eq(fields.cue_number, "", "hero cue number")
eq(fields.cue_name, "Hero", "hero cue name")
wrote, name = syntax.write(fields)
eq(name:find("1", 1, true), nil, "hero write omits marker number")
eq(id, 1, "hero marker number")

ok, name = syntax.apply("hit", { executor = "Drums" }, 4)
eq(ok, true, "drums save ok")
eq(name:find("{Drums}", 1, true) ~= nil, true, "drums executor written")

ok, name = syntax.apply("", {}, 4)
eq(ok, true, "no executor save ok")
eq(name, "", "no executor name")
eq(name:find("{", 1, true), nil, "no opening brace")
eq(name:find("}", 1, true), nil, "no closing brace")

local stored = "smoke"
ok, name = syntax.apply(stored, { cue_command = 'Go Executor "smoke"' }, 2)
eq(ok, false, "quote rejected")
eq(name, stored, "quote leaves the name")

ok, name = syntax.apply("Hero", { cue_name = 'say "hi"' }, 1)
eq(ok, false, "quoted cue name rejected")
eq(name, "Hero", "quoted cue name leaves the name")

ok, name = syntax.apply("Hero", { cue_name = "a{b}" }, 1)
eq(ok, false, "brace in cue name rejected")
eq(name, "Hero", "brace leaves the name")

ok, name = syntax.write({ cue_name = "x", fade = "1]" })
eq(ok, false, "fade bracket rejected")
ok, name = syntax.apply("Hero", { fade = "1]" }, 1)
eq(ok, false, "bad fade rejected")
eq(name, "Hero", "bad fade leaves the name")
ok, name = syntax.apply("Hero", { cue_number = "A1" }, 1)
eq(ok, false, "cue number text rejected")
eq(name, "Hero", "cue number text leaves the name")
ok, name = syntax.apply("Hero", { cue_number = "1 2" }, 1)
eq(ok, false, "spaced cue number rejected")
eq(name, "Hero", "spaced cue number leaves the name")
ok, name = syntax.write({ cue_name = "2024" })
eq(ok, true, "numeric name still writes")
ok = syntax.write_ma3({ fade = "1]" })
eq(ok, false, "ma3 fade bracket rejected")

stored = "1 hit [fade=1] [fade=2]"
ok = syntax.parse(stored, 6)
eq(ok, false, "two fades rejected")
eq(stored, "1 hit [fade=1] [fade=2]", "two fades leave the stored name")

ok = syntax.parse("<Go> <Off>", 6)
eq(ok, false, "two commands rejected")

ok = syntax.parse("{A} {B}", 6)
eq(ok, false, "two executors rejected")

ok = syntax.parse("1 2 hit", 6)
eq(ok, false, "two cue numbers rejected")

ok = syntax.parse("{} {Main}", 6)
eq(ok, false, "an empty executor does not leave room for a second")

ok = syntax.parse("[] [Top]", 6)
eq(ok, false, "an empty cue command does not leave room for a second")

ok = syntax.parse("[fade=] [fade=2]", 6)
eq(ok, false, "an empty fade does not leave room for a second")

ok = syntax.parse_ma3("{} {Main}", 6)
eq(ok, false, "an empty ma3 executor does not leave room for a second")

ok = syntax.parse_ma3("[] [Top]", 6)
eq(ok, false, "an empty ma3 cue command does not leave room for a second")

ok = syntax.parse_ma3("2/0 3/0", 6)
eq(ok, false, "a second ma3 fade pair is rejected")

local mr24 = require("fixtures.mr24")

eq(#mr24, 40, "mr24 count")
local leading = 0
local empty_names = 0
for _, row in ipairs(mr24) do
	fields, id = parsed(row.name, row.id)
	eq(id, row.id, "mr24 marker " .. row.id)
	eq(fields.cue_number, row.cue, "mr24 cue " .. row.id)
	eq(fields.cue_name, row.cue_name, "mr24 name " .. row.id)
	eq(fields.executor, "", "mr24 executor " .. row.id)
	eq(fields.cue_command, "", "mr24 command text " .. row.id)
	eq(fields.fade, "", "mr24 fade " .. row.id)
	eq(fields.delay, "", "mr24 delay " .. row.id)
	eq(fields.command, "", "mr24 timecode command " .. row.id)
	if row.cue ~= "" then
		leading = leading + 1
	end
	if row.name == "" then
		empty_names = empty_names + 1
	end
end
eq(leading, 6, "mr24 leading cue numbers")
eq(empty_names, 6, "mr24 empty names")

harness.ok()
