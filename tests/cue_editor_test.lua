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

local source = assert(io.open("src/cue_editor.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local created = editor.plan_new({ name = "Drums", folder = "Main" }, 5)
eq(created.track, "Drums", "new cue track")
eq(created.time, 5, "new cue time")
eq(created.marker_name, "{Main}", "new cue marker name")
eq(created.cue_number, "", "new cue number stays empty")
eq(created.fields.command, "", "new command stays empty")
eq(created.fields.fade, "", "new fade stays empty")

eq(editor.plan_new(nil, 5), nil, "no selected track")

local outside = editor.plan_new({ name = "Video", folder = "" }, 8)
eq(outside.marker_name, "", "track outside an executor")
eq(outside.track, "Video", "outside track name")

local fade = editor.edit_fields({
	folder = "Main",
}, { fade = "2" }, 14, "{Main}")
eq(fade.accepted, true, "fade accepted")
eq(fade.marker_id, 14, "fade keeps the marker id")
eq(fade.name, "{Main} [fade=2]", "fade name")

local go = editor.edit_fields({
	folder = "Main",
}, { command = "Go", cue_number = "4", cue_name = "hit" }, 14, "{Main}")
eq(go.name, "{Main} <Go> 4 hit", "go cue name")
eq(go.marker_id, 14, "go cue keeps the marker id")

local off = editor.edit_fields({
	folder = "Main",
}, { command = "Off" }, 14, "{Main}")
eq(off.name, "{Main} <Off>", "off does not invent a cue number")

local kept = editor.edit_fields(nil, { fade = "2" }, 9, "{Wash} 1 Intro")
eq(kept.accepted, true, "edit without an item is accepted")
eq(kept.name, "{Wash} 1 Intro [fade=2]", "edit without an item keeps the other fields")
eq(kept.fields.cue_number, "1", "stored cue number stays")
eq(kept.fields.cue_name, "Intro", "stored cue name stays")

local unparsed = editor.edit_fields(nil, { fade = "2" }, 9, 'bad "name')
eq(unparsed.accepted, false, "unparsed marker is refused")
eq(unparsed.name, 'bad "name', "unparsed marker name stays")

local refused = editor.edit_fields({
	folder = "Main",
}, { command = "Bump" }, 14, "{Main}")
eq(refused.accepted, false, "bad command refused")
eq(refused.name, "{Main}", "bad command leaves the stored name")
eq(refused.marker_id, 14, "bad command keeps the marker id")

local moved = editor.move_time(14, "{Main} [fade=2]", 10)
eq(moved.marker_id, 14, "move keeps the marker id")
eq(moved.name, "{Main} [fade=2]", "move keeps the name")
eq(moved.time, 10, "move time")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
