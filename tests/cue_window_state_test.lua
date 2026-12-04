local window_state = require("cue_window.state")
local editing = require("cue_window.editing")

local harness = require("harness")
local eq = harness.eq

local source = assert(io.open("src/cue_window/state.lua", "r"))
local body = source:read("*a")
source:close()
if body:find("reaper_host", 1, true) or body:find("reaper.", 1, true) then
	harness.fail("state reaches the host or REAPER")
end

local state = window_state.new()
eq(window_state.selection_count(state), 0, "an empty selection counts nothing")
state.selected[4] = true
state.selected[9] = false
eq(window_state.selection_count(state), 1, "a false flag is not a selection")
state.selected[9] = true
eq(window_state.selection_count(state), 2, "two flags are two selections")

local cleared = window_state.new()
cleared.selected[4] = true
cleared.selected[9] = false
cleared.selected[-7] = true
cleared.anchor = 4
window_state.clear(cleared)
eq(window_state.selection_count(cleared), 0, "a clear drops every id")
eq(cleared.anchor, nil, "a clear drops the range start")
eq(cleared.selected[4], nil, "a clear drops a normal id")
eq(cleared.selected[9], nil, "a clear drops a false flag")
eq(cleared.selected[-7], nil, "a clear drops a negative id")

local function positions(map)
	return function(index)
		return map[index]
	end
end
eq(window_state.bottom_dock_id(positions({ [2] = 0 })), ~2, "a bottom index becomes its complement")
eq(window_state.bottom_dock_id(positions({ [0] = 1, [1] = 3 })), -1, "no bottom uses the first docker")
eq(window_state.bottom_dock_id(nil), -1, "a missing query uses the first docker")
eq(window_state.bottom_dock_id(positions({ [0] = -1, [3] = 0 })), ~3, "an unknown position is skipped")
eq(window_state.bottom_dock_id(positions({ [4] = 0, [1] = 0 })), ~1, "the lowest bottom index wins")

local rows = {
	{ marker_id = 4 },
	{ marker_id = 9 },
	{ marker_id = 12 },
}
local one = window_state.target_ids(state, rows, 12)
eq(#one, 1, "an unselected edit stays on that row")
eq(one[1], 12, "the unselected edit keeps its id")
local many = window_state.target_ids(state, rows, 4)
eq(#many, 2, "a selected edit covers the selection")
eq(many[1], 4, "the first selected id stays in row order")
eq(many[2], 9, "the second selected id stays in row order")
local wrapped = {
	ordered = rows,
	at = {},
}
local from_wrap = window_state.target_ids(state, wrapped, 9)
eq(from_wrap[2], 9, "a row index uses its ordered list")

local seen = {}
local function commit(label, fn)
	seen.label = label
	fn()
end
local host = {
	apply_cue_fields = function(marker_id, patch)
		seen[#seen + 1] = { marker_id = marker_id, command = patch.command }
		return { accepted = true }
	end,
}
eq(window_state.apply_patch(state, rows, 4, { command = "Go" }, commit, host), true, "a linked patch is accepted")
eq(seen.label, "TCM Cue", "the patch undo name stays")
eq(#seen, 2, "the patch writes each selected row")
eq(seen[1].marker_id, 4, "the first write is the first selected row")
eq(seen[2].command, "Go", "the patch reaches the second row")

host.apply_cue_fields = function()
	return { accepted = false, reason = "unlinked", message = "gone" }
end
eq(window_state.apply_patch(state, rows, 4, { command = "Off" }, commit, host), false, "an unlinked patch is refused")
eq(state.notice, "gone", "the refusal keeps the host message")

host.apply_cue_fields = function()
	return { accepted = false, reason = "unlinked" }
end
window_state.apply_patch(state, rows, 4, { command = "Off" }, commit, host)
eq(state.notice, "The marker is missing.", "a bare unlinked refusal uses the marker message")

eq(editing.opens_on_click("click", true, false), true, "a second click edits the field")
eq(editing.opens_on_click("click", false, false), false, "the first click only selects")
eq(editing.opens_on_click("click", false, true), true, "a double-click edits the field")
eq(editing.opens_on_click("shift", true, true), false, "shift-click does not edit")
eq(editing.opens_on_click("command", true, false), false, "command-click does not edit")

harness.ok()
