-- Decides whether the cue window submits a frame.
-- The loop reads the playhead only while playback runs or live mode is on.

local PLAY_GAP = 1 / 12
local IDLE_GAP = 0.5

local function new()
	return {
		last_draw = nil,
		last_state = nil,
		last_playhead = nil,
		last_width = nil,
		last_height = nil,
		last_dock = nil,
		mouse_x = nil,
		mouse_y = nil,
		keys = nil,
	}
end

local function observe(reaper, state, sample)
	sample.input = sample.input and true or false
	if reaper.GetMousePosition then
		local x, y = reaper.GetMousePosition()
		if state.mouse_x ~= nil and (x ~= state.mouse_x or y ~= state.mouse_y) then
			sample.input = true
		end
		state.mouse_x = x
		state.mouse_y = y
	end
	if reaper.JS_VKeys_GetState then
		local keys = reaper.JS_VKeys_GetState(0)
		if type(keys) == "string" then
			if state.keys ~= nil and keys ~= state.keys then
				sample.input = true
			end
			state.keys = keys
		end
	end
	if sample.width == nil then
		sample.width = state.last_width
	end
	if sample.height == nil then
		sample.height = state.last_height
	end
	if sample.dock == nil then
		sample.dock = state.last_dock
	end
	return sample
end

local function wants(state, sample)
	local now = tonumber(sample.now) or 0
	local draw = false
	if sample.input or sample.popup or sample.text or sample.fade then
		draw = true
	elseif sample.state_count ~= state.last_state then
		draw = true
	elseif sample.width ~= state.last_width or sample.height ~= state.last_height or sample.dock ~= state.last_dock then
		draw = true
	elseif not sample.playing and sample.playhead ~= state.last_playhead then
		draw = true
	else
		local gap = sample.playing and PLAY_GAP or IDLE_GAP
		if state.last_draw == nil or now - state.last_draw >= gap - 1e-9 then
			draw = true
		end
	end
	if draw then
		state.last_draw = now
		state.last_state = sample.state_count
		state.last_width = sample.width
		state.last_height = sample.height
		state.last_dock = sample.dock
		state.last_playhead = sample.playhead
	end
	return draw
end

local function keep(reaper, ctx)
	if reaper.ImGui_ValidatePtr and not reaper.ImGui_ValidatePtr(ctx, "ImGui_Context*") then
		return false
	end
	if reaper.ImGui_GetFrameCount then
		reaper.ImGui_GetFrameCount(ctx)
	end
	return true
end

local function note_window(state, width, height, dock)
	state.last_width = width
	state.last_height = height
	state.last_dock = dock
end

return {
	new = new,
	observe = observe,
	keep = keep,
	wants = wants,
	note_window = note_window,
	play_gap = PLAY_GAP,
	idle_gap = IDLE_GAP,
}
