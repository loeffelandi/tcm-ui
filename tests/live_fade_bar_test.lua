local view = require("cue_list")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local cue = { time = 10, fade = "4", delay = "5" }
eq(view.fade_remaining(cue, 10, true), 0, "bar starts empty")
eq(view.fade_remaining(cue, 12, true), 0.5, "bar is half full")
eq(view.fade_remaining(cue, 14, true), nil, "ended fade")
eq(view.fade_remaining(cue, 9, true), nil, "cue has not started")
eq(view.fade_remaining({ time = 10, fade = "" }, 11, true), nil, "empty fade")
eq(view.fade_remaining({ time = 10, fade = "0" }, 11, true), nil, "zero fade")
eq(view.fade_remaining({ time = 10, fade = "ab" }, 11, true), nil, "fade is not a number")
eq(view.fade_remaining(cue, 12, false), nil, "live mode off")
eq(view.fade_remaining(cue, nil, true), nil, "a missing play position draws no bar")
eq(view.fade_remaining({ time = 10, fade = "2", delay = "5" }, 11, true), 0.5, "delay does not extend the bar")
eq(view.fade_remaining({ time = 10, fade = "2", delay = "5" }, 14, true), nil, "delay does not move the fade")

local later = view.time_text({ marker_id = 2, time = 20 })
eq(later, "00:00:20:00", "zeit stays the cue time")
local rows = {
	{ marker_id = 1, time = 10 },
	{ marker_id = 2, time = 20 },
}
eq(view.delta_text(rows, 2, 12, true), "-08:00", "countdown stays in delta")
local near = {
	{ marker_id = 1, time = 5 },
	{ marker_id = 2, time = 10.2 },
}
local filled = view.countdown_fill(near, 2, 8, true)
if math.abs(filled - (3 / 5.2)) > 0.0001 then
	fail("countdown fill is not the approach from the previous cue")
end
eq(view.countdown_fill(near, 2, 8, false), nil, "live off has no countdown bar")
eq(view.countdown_fill(near, 2, nil, true), nil, "a missing play position draws no countdown")
eq(view.delta_text(rows, 2, nil, true, "prev"), view.delta_text(rows, 2, 12, false, "prev"), "a missing play position keeps the gap")
eq(view.countdown_fill(near, 1, 8, true), nil, "a passed cue has no countdown bar")
local later_fill = view.countdown_fill({ { marker_id = 1, time = 5, folder = "Main" }, { marker_id = 2, time = 10.2, folder = "Main" }, { marker_id = 3, time = 12, folder = "Main" } }, 3, 8, true)
if math.abs(later_fill - (3 / 7)) > 0.0001 then
	fail("a later cue on the same executor does not restart")
end
local other_executor = {
	{ marker_id = 1, time = 5, folder = "Main" },
	{ marker_id = 2, time = 8, folder = "Wash" },
	{ marker_id = 3, time = 20, folder = "Main" },
}
local kept = view.countdown_fill(other_executor, 3, 10, true)
if math.abs(kept - (5 / 15)) > 0.0001 then
	fail("a cue on another executor restarts this bar")
end

local source = assert(io.open("src/cue_list.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local script = assert(io.open("src/cue_window/row.lua", "r"))
local script_body = script:read("*a")
script:close()
if not script_body:find("fade_remaining", 1, true) then
	fail("cue list does not draw from the fraction")
end
if not script_body:find('ProgressBar(ui.ctx, remaining, -1, 0, can_pin and "" or label)', 1, true) then
	fail("fade bar overlay rides the fill")
end
if not script_body:find("DrawList_AddText", 1, true) then
	fail("cue time is not pinned in the Zeit cell")
end
if not script_body:find("max_x - width", 1, true) or not script_body:find("row.track_color", 1, true) or not script_body:find("ui.roles.text or 0xFFFFFFFF, delta_value", 1, true) then
	fail("the countdown bar does not fill from the right in the track color")
end
if not script_body:find("ImGui_GetWindowContentRegionMin", 1, true) then
	fail("the played-cue frame still spans the reordered cell indexes")
end
if not script_body:find('ui.theme.icon_button(ui, "Jump to cue", "jump"', 1, true) or not script_body:find("ui.host.jump_to", 1, true) then
	fail("the row has no jump to cue button")
end
if not script_body:find("ui.roles.playhead or ui.roles.marked", 1, true) or not script_body:find("ui.roles.muted", 1, true) then
	fail("the current cue or a passed cue has no separate treatment")
end
if not script_body:find("DrawList_AddRect", 1, true) or not script_body:find("jump_tint", 1, true) then
	fail("the last played cue is not a frame and a colored jump triangle")
end
if script_body:find("RowBg0(), playhead", 1, true) then
	fail("the last played cue still fills the row")
end
if script_body:find("ImGui_Col_Button(), roles.play", 1, true) then
	fail("the jump button is filled with the play color")
end

harness.ok()
