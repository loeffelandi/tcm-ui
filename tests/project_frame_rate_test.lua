local frames = require("project_frame_rate")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local rate_25 = frames.plan(25)
local rate_30 = frames.plan(30)
eq(rate_25 and rate_25.base, 25, "25 base")
eq(rate_25 and rate_25.drop, 0, "25 drop")
eq(rate_30 and rate_30.base, 30, "30 base")
eq(rate_30 and rate_30.drop, 0, "30 drop")
eq(rate_25 and rate_25.preset, nil, "25 writes no time-display preset")
eq(rate_30 and rate_30.preset, nil, "30 writes no time-display preset")
eq(frames.plan(24), nil, "24 is not a choice")
eq(frames.plan(0), nil, "zero is not a choice")
eq(frames.display(nil), 30, "missing rate")
eq(frames.display(0), 30, "zero rate")
eq(frames.display(-1), 30, "negative rate")
eq(frames.display(24), 24, "another rate stays visible")

local warning_2997 = frames.warning(29.97)
eq(type(warning_2997), "string", "29.97 warns")
if not warning_2997:find("30 fps", 1, true) then
	fail("29.97 does not name 30 fps")
end
if not warning_2997:find("Drop-Frame", 1, true) then
	fail("29.97 does not name drop-frame")
end
local warning_24 = frames.warning(24)
if not warning_24 or not warning_24:find("24 fps", 1, true) then
	fail("24 does not name 24 fps")
end
eq(frames.warning(25), nil, "25 is silent")
eq(frames.warning(30), nil, "30 is silent")
eq(frames.warning(nil), nil, "missing rate is silent")
eq(frames.warning(0), nil, "zero is silent")
eq(frames.warning(-1), nil, "negative is silent")

local toolbar = require("cue_window.toolbar")
local window_state = require("cue_window.state")
local function render_status(rate, state)
	local texts = {}
	state = state or window_state.new()
	local ui = {
		ctx = {},
		state = state,
		frames = frames,
		host = {
			frame_rate = function()
				return rate
			end,
			bound_label = function()
				return "Mr24.RPP"
			end,
			duplicate_count = function()
				return 0
			end,
		},
		reaper = {
			ImGui_Text = function(_, text)
				texts[#texts + 1] = text
			end,
		},
	}
	toolbar.status(ui, nil)
	return texts, state
end
local texts, state = render_status(29.97)
eq(#texts, 1, "29.97 shows one warning line")
eq(state.edits_allowed, true, "the warning leaves edits allowed")
texts = render_status(25, state)
eq(#texts, 0, "25 clears the warning")
eq(state.edits_allowed, true, "edits stay allowed after clearing")

local view = require("cue_list")
eq(view.time_text({ time = 0.5 }, 29.97), "00:00:00:15", "29.97 keeps the 30 fps clock")
eq(view.time_text({ time = 0.5 }, 24), "00:00:00:12", "24 keeps the 24 fps clock")

local source = assert(io.open("src/project_frame_rate.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local host = assert(io.open("src/reaper_host.lua", "r"))
local host_body = host:read("*a")
host:close()
if host_body:find("PROJECT_FPS", 1, true) then
	fail("host sets the rate through PROJECT_FPS")
end
if not host_body:find("projfrbase", 1, true) then
	fail("host does not write projfrbase")
end
if host_body:find("projtimemode2", 1, true) then
	fail("host changes the time display when it sets the frame rate")
end

local fake = require("fake_reaper")
local hostmod = require("reaper_host")
_G.reaper = fake.new()
local fake_host = hostmod.new()
eq(fake_host.set_frame_rate(25), true, "25 is accepted")
eq(fake_host.frame_rate(), 25, "25 is the project rate")
eq(_G.reaper.config.projfrbase, 25, "projfrbase is 25")
eq(_G.reaper.config.projfrdrop, 0, "the rate is non-drop")
eq(_G.reaper.config.projtimemode2, nil, "the time display stays untouched")

local script = assert(io.open("src/cue_window/toolbar.lua", "r"))
local script_body = script:read("*a")
script:close()
if not script_body:find("Framerate", 1, true) then
	fail("cue list has no Framerate control")
end
if not script_body:find("TCM Framerate", 1, true) then
	fail("cue list has no undo name")
end

harness.ok()
