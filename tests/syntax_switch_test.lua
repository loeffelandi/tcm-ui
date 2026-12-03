package.path = "src/?.lua;" .. package.path

local syntax = require("marker_syntax")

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

local source = assert(io.open("src/marker_syntax.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local wrote, name = syntax.write_ma3({
	executor = "Lights",
	cue_number = "5",
	cue_name = "Chorus",
	command = "Go",
	fade = "2",
	delay = "0.5",
})
eq(wrote, true, "manual write ok")
eq(name, "5 Chorus {Lights} 2/0.5", "manual example")
if name:find("<", 1, true) then
	fail("grandMA3 name contains the timecode command")
end

wrote, name = syntax.write_ma3({ cue_command = "Top" })
eq(wrote, true, "command write ok")
if not name:find("[Top]", 1, true) then
	fail("cue command is not bracketed")
end
if name:find("/", 1, true) then
	fail("cue command name contains a slash pair")
end

wrote, name = syntax.write_ma3({ fade = "2" })
eq(wrote, true, "fade write ok")
if not name:match("2/0$") then
	fail("a fade of 2 does not end in 2/0: " .. tostring(name))
end

local ok, fields = syntax.parse_ma3("5 Chorus {Lights} 2/0.5", 4)
eq(ok, true, "manual parse ok")
eq(fields.cue_number, "5", "manual cue number")
eq(fields.cue_name, "Chorus", "manual cue name")
eq(fields.executor, "Lights", "manual track")
eq(fields.fade, "2", "manual fade")
eq(fields.delay, "0.5", "manual delay")
eq(fields.command, "", "manual command stays out of the name")

ok, fields = syntax.parse("{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]", 3)
eq(ok, true, "grandMA2 parse ok")
eq(fields.command, "Go", "Go stays on the cue")
wrote, name = syntax.write_ma3(fields)
eq(name, "5 Chorus {Lights} 2/0.5", "switch to grandMA3")
eq(fields.command, "Go", "Go still stored")
wrote, name = syntax.write(fields)
eq(name, "{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]", "return to grandMA2")

local planned = syntax.plan_switch({
	{
		cue = true,
		id = 3,
		executor = "Lights",
		command = "Go",
		cue_number = "5",
		cue_name = "Chorus",
		fade = "2",
		delay = "0.5",
	},
	{ cue = false, id = 8, name = "Hero" },
}, "ma3")
eq(#planned, 1, "only the cue is rewritten")
eq(planned[1].id, 3, "cue marker id")
eq(planned[1].name, "5 Chorus {Lights} 2/0.5", "rewritten grandMA3 name")
eq(planned[1].command, "Go", "rewrite keeps Go")
for _, row in ipairs(planned) do
	if row.name == "Hero" then
		fail("Hero is in the rewrite set")
	end
end

planned = syntax.plan_switch({
	{
		cue = true,
		id = 3,
		executor = "Lights",
		command = "Go",
		cue_number = "5",
		cue_name = "Chorus",
		fade = "2",
		delay = "0.5",
	},
}, "ma2")
eq(planned[1].name, "{Lights} <Go> 5 Chorus [fade=2] [delay=0.5]", "plan returns to grandMA2")

eq(syntax.choice(nil), "ma2", "missing choice")
eq(syntax.choice(""), "ma2", "empty choice")
eq(syntax.choice("ma3"), "ma3", "grandMA3 choice")

local script = assert(io.open("scripts/tcm-cues.lua", "r"))
local cues = script:read("*a")
script:close()
for _, needle in ipairs({ "Syntax", "grandMA2", "grandMA3", "TCM Syntax" }) do
	if not cues:find(needle, 1, true) then
		fail("cue list is missing " .. needle)
	end
end

if failures > 0 then
	os.exit(1)
end
print("ok")
