local harness = require("harness")
local eq = harness.eq
local gate = require("cue_window.redraw")

local function quiet(now)
	return {
		now = now,
		playing = false,
		live = false,
		playhead = nil,
		state_count = 4,
		width = 1100,
		height = 680,
		dock = 0,
		popup = false,
		text = false,
		fade = false,
		input = false,
	}
end

local function settled()
	local state = gate.new()
	local sample = quiet(10)
	eq(gate.wants(state, sample), true, "the first frame draws")
	sample.now = 10.1
	eq(gate.wants(state, sample), false, "an unchanged window draws nothing")
	return state, sample
end

local state, sample = settled()
sample.input = true
eq(gate.wants(state, sample), true, "input draws one frame")

state, sample = settled()
sample.state_count = 5
eq(gate.wants(state, sample), true, "a project change draws one frame")

state, sample = settled()
sample.playhead = 2
eq(gate.wants(state, sample), true, "a playhead change draws one frame")

state, sample = settled()
sample.width = 900
eq(gate.wants(state, sample), true, "a width change draws one frame")

state, sample = settled()
sample.dock = 3
eq(gate.wants(state, sample), true, "a dock change draws one frame")

state, sample = settled()
sample.popup = true
eq(gate.wants(state, sample), true, "a popup draws one frame")

state, sample = settled()
sample.text = true
eq(gate.wants(state, sample), true, "a text field draws one frame")

local function count_draws(sample, steps, step)
	local draws = 0
	for _ = 1, steps do
		sample.now = sample.now + step
		if gate.wants(state, sample) then
			draws = draws + 1
		end
	end
	return draws
end

state, sample = settled()
sample.fade = true
sample.playing = true
sample.playhead = 1
local fade_draws = count_draws(sample, 30, 0.01)
eq(fade_draws, 30, "a fade draws every deferred frame")

state, sample = settled()
sample.playing = true
sample.playhead = 1
local play_draws = 0
for step = 1, 1000 do
	sample.now = 10 + step * 0.01
	sample.playhead = step
	if gate.wants(state, sample) then
		play_draws = play_draws + 1
	end
end
if play_draws > 120 then
	harness.fail("playback draws more than twelve times a second: " .. play_draws)
end
if play_draws < 100 then
	harness.fail("playback draws fewer than ten times a second: " .. play_draws)
end

state, sample = settled()
local idle_draws = count_draws(sample, 1000, 0.01)
if idle_draws > 20 then
	harness.fail("an idle window draws more than twice a second: " .. idle_draws)
end

local touched = nil
local alive = gate.keep({
	ImGui_ValidatePtr = function(ctx, kind)
		return ctx == "ctx" and kind == "ImGui_Context*"
	end,
	ImGui_GetFrameCount = function(ctx)
		touched = ctx
	end,
}, "ctx")
eq(alive, true, "an idle frame keeps the context")
eq(touched, "ctx", "an idle frame touches the context")
local dead = gate.keep({
	ImGui_ValidatePtr = function()
		return false
	end,
	ImGui_GetFrameCount = function()
		touched = "dead"
	end,
}, "ctx")
eq(dead, false, "a destroyed context is not touched")
eq(touched, "ctx", "a destroyed context does not reach GetFrameCount")

local loop_source = assert(io.open("scripts/tcm-cues.lua", "r"))
local loop_body = loop_source:read("*a")
loop_source:close()
local skip_at = loop_body:find("if not redraw.wants(gate, sample) then", 1, true)
local skip_stop = loop_body:find("input.scope(ui", skip_at or 1, true)
local skip_body = skip_at and loop_body:sub(skip_at, skip_stop)
if not skip_body or not skip_body:find("redraw.keep(reaper, ctx)", 1, true) then
	harness.fail("an idle frame does not keep the context")
end
if not skip_body or not skip_body:find("if not dock_latched then", 1, true) then
	harness.fail("a docked window still skips Begin")
end
if loop_body:find("redraw.wants(gate, sample) and dock_latched", 1, true) then
	harness.fail("the idle gate skips Begin after the dock latch")
end

harness.ok()
