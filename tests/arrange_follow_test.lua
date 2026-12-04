local follow = require("arrange_follow")

local harness = require("harness")
local eq = harness.eq

local source = assert(io.open("src/arrange_follow.lua", "r"))
local body = source:read("*a")
source:close()
if body:find("reaper.", 1, true) then
	harness.fail("module calls the host")
end

local moved = follow.marker_updates({
	{ key = "a", marker_id = 3, time = 10 },
}, {
	{ id = 3, pos = 3.75, name = "2 bump 1" },
})
eq(#moved, 1, "a moved item plans one marker update")
eq(moved[1].marker_id, 3, "the moved marker id")
eq(moved[1].time, 10, "the moved marker time")
eq(moved[1].name, "2 bump 1", "the moved marker keeps its name")

local still = follow.marker_updates({
	{ key = "a", marker_id = 3, time = 3.75 },
}, {
	{ id = 3, pos = 3.75, name = "2 bump 1" },
})
eq(#still, 0, "an item at the marker time plans no update")

local cue = {
	key = "a",
	time = 0,
	folder = "Main",
	fade = "2",
	marker_id = 1,
	command = "Go",
	cue_command = "",
	delay = "0",
}
local applied = follow.item_steps({ cue }, nil, nil, {
	a = { length = 1, fadein = 0 },
}, nil)
eq(applied[1].step.kind, "apply", "a new item applies the planned length")
eq(applied[1].write_fade, nil, "applying a length does not write the fade")

local edged = follow.item_steps({ cue }, nil, nil, {
	a = { length = 8, fadein = 2 },
}, {
	a = { length = 4, fadein = 2 },
})
eq(edged[1].step.kind, "edge", "a moved item edge is an edge step")
eq(edged[1].write_fade, nil, "an edge step does not write the fade")

local dragged = follow.item_steps({ cue }, nil, nil, {
	a = { length = 4, fadein = 3 },
}, {
	a = { length = 4, fadein = 2 },
})
eq(dragged[1].step.kind, "fade", "a fade-handle drag is a fade step")
eq(dragged[1].write_fade, "3", "a fade-handle drag stores the new fade")

local text = follow.hover_text(cue)
eq(text:find("command Go", 1, true) ~= nil, true, "hover text names the command")
eq(text:find("marker 1", 1, true) ~= nil, true, "hover text names the marker")

harness.ok()
