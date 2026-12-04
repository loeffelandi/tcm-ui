local editor = require("cue_editor")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local source = assert(io.open("src/cue_editor.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local created = editor.plan_new({ name = "Drums", folder = "Main" }, 5)
eq(created.track, "Drums", "new cue track")
eq(created.time, 5, "new cue time")
eq(created.marker_name, "{Main} 1 Cue 1", "first cue marker name")
eq(created.cue_number, "1", "first cue number")
eq(created.fields.cue_name, "Cue 1", "first cue name")
eq(created.fields.command, "", "new command stays empty")
eq(created.fields.fade, "", "new fade stays empty")
eq(created.fields.delay, "", "new delay stays empty")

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

local rounded = editor.edit_fields({
	folder = "Main",
	fade = "2.399",
	delay = "1.236",
}, { cue_name = "rounded" }, 14, "{Main} rounded [fade=2.399] [delay=1.236]")
eq(rounded.accepted, true, "a rounded edit is accepted")
eq(rounded.fields.fade, "2.4", "an edit rounds the stored fade to hundredths")
eq(rounded.fields.delay, "1.24", "an edit rounds the stored delay to hundredths")
eq(rounded.name, "{Main} rounded [fade=2.4] [delay=1.24]", "the marker carries the rounded times")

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

local function on_main(time, cues)
	return editor.plan_new({ name = "Drums", folder = "Main" }, time, nil, cues)
end

local function numbered(time, number, folder)
	return { time = time, cue_number = number, folder = folder or "Main" }
end

local after_four = on_main(10, { numbered(1, "4") })
eq(after_four.cue_number, "5", "a cue after 4 is 5")
eq(after_four.fields.cue_name, "Cue 5", "a cue after 4 is named Cue 5")

eq(on_main(10, { numbered(1, "2.4") }).cue_number, "3", "a cue after 2.4 is 3")
eq(on_main(10, { numbered(1, "3"), numbered(5, "2.4") }).cue_number, "4", "a used whole number is skipped")

local shared = editor.plan_new({ name = "Other", folder = "Main" }, 5, nil, { numbered(1, "2") })
eq(shared.cue_number, "3", "a sub-track shares the executor")

local wash = editor.plan_new({ name = "Spot", folder = "Wash" }, 5, nil, { numbered(1, "4", "Main") })
eq(wash.cue_number, "1", "another executor starts at 1")
eq(wash.marker_name, "{Wash} 1 Cue 1", "wash marker name")

eq(on_main(5, { numbered(1, "Hit") }).cue_number, "1", "a non-numeric cue number is ignored")

eq(on_main(4, { numbered(1, "2"), numbered(8, "5") }).cue_number, "3", "a whole number fits between 2 and 5")
eq(on_main(4, { numbered(1, "2"), numbered(8, "3") }).cue_number, "2.1", "the first insert between 2 and 3 is 2.1")
eq(on_main(6, { numbered(1, "2"), numbered(4, "2.1"), numbered(8, "3") }).cue_number, "2.2", "the next tenth is 2.2")
eq(on_main(3, { numbered(1, "2"), numbered(5, "2.1"), numbered(8, "3") }).cue_number, "2.01", "a hundredth fits before 2.1")
eq(on_main(3, { numbered(1, "2"), numbered(5, "2.01"), numbered(8, "3") }).cue_number, "2.001", "a thousandth fits before 2.01")

local ladder = {
	numbered(3.11, "2"),
	numbered(3.15, "2.001"),
	numbered(3.20, "2.01"),
	numbered(3.29, "2.1"),
	numbered(5, "3"),
}
local next_thousandth = on_main(3.17, ladder)
eq(next_thousandth.cue_number, "2.002", "the next thousandth is 2.002")
eq(next_thousandth.fields.cue_name, "Cue 2.002", "a thousandth keeps three places")
eq(next_thousandth.marker_name, "{Main} 2.002 Cue 2.002", "thousandth marker name")

local blocked = on_main(3, { numbered(1, "2"), numbered(5, "2.001") })
eq(blocked.cue_number, "", "no grandMA number fits before 2.001")
eq(blocked.fields.cue_name, "", "no number leaves the name empty")
eq(blocked.marker_name, "{Main}", "an empty number writes the executor only")

eq(on_main(4, { numbered(2, "2"), numbered(2, "2.5"), numbered(8, "4") }).cue_number, "3", "the same earlier time uses its greatest number")
eq(on_main(4, { numbered(1, "5"), numbered(8, "3") }).cue_number, "", "an out-of-order gap has no number")

local other_slot = on_main(4, { numbered(1, "2"), numbered(8, "3"), numbered(4, "2.1", "Wash") })
eq(other_slot.cue_number, "2.1", "another executor does not block the slot")
eq(other_slot.fields.cue_name, "Cue 2.1", "trailing zeros are omitted")

harness.ok()
