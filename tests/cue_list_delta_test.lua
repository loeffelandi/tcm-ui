local view = require("cue_list")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local source = assert(io.open("src/cue_list.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local cues = {
	{ marker_id = 1, time = 4 },
	{ marker_id = 5, time = 5 },
	{ marker_id = 7, time = 7 },
}

eq(view.gap_text(cues, 7), "02:00", "two seconds later")
eq(view.gap_text(cues, 1), "", "earliest cue")
eq(view.time_from_delta(cues, 1, "2"), nil, "editing the first delta")
eq(view.time_from_delta(cues, 7, "soon"), nil, "text is not a time")
eq(view.time_from_delta(cues, 7, "-2.2s"), nil, "countdown text is not a gap")
eq(view.time_from_delta(cues, 7, "3"), 8, "delta 3 after 5 seconds")
eq(view.gap_text(cues, 5, "next"), "02:00", "next gap to the following cue")
eq(view.gap_text(cues, 7, "next"), "", "latest cue in next mode")
eq(view.time_from_delta({ { marker_id = 1, time = 4 }, { marker_id = 2, time = 10 } }, 1, "3", "next"), 7, "next delta 3 before 10 seconds")

local cues_script = ""
for _, path in ipairs({ "src/cue_window/table.lua", "src/cue_window/row.lua" }) do
	local script = assert(io.open(path, "r"))
	cues_script = cues_script .. script:read("*a")
	script:close()
end
if not cues_script:find('heading("Time")', 1, true) then
	fail("cue list time heading is missing")
end
if not cues_script:find("Time after the previous cue", 1, true) or not cues_script:find("Time before the next cue", 1, true) then
	fail("delta heading does not state the direction")
end
if not cues_script:find("ImGui_TableHeader(ui.ctx, delta_label)\n\tif ui.reaper.ImGui_IsItemClicked(ui.ctx) then", 1, true) then
	fail("delta heading click is not read")
end
if not cues_script:find('ui.view.display_delta(scope.all_rows, marker_id, scope.position, ui.state.live, ui.state.delta_mode, scope.rate, state_count)', 1, true) or not cues_script:find('editing.cell(ui, marker_id, "delta", delta_value', 1, true) then
	fail("delta cell does not count down")
end

local tied = {
	{ marker_id = 8, time = 5 },
	{ marker_id = 3, time = 5 },
}
eq(view.gap_text(tied, 8), "00:00", "greater marker id")
eq(view.gap_text(tied, 3), "", "smaller marker id is first")

harness.ok()
