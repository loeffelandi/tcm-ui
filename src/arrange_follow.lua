-- Pure plans for moving a marker, a cue item, or a fade handle, and for hover text.
-- The host applies the plan. This module does not touch REAPER.

local timeline = require("executor_timeline")
local landing = require("marker_landing")

local function fade_number(value)
	local fade = tonumber(value)
	if not fade or fade ~= fade or fade < 0 then
		return 0
	end
	return fade
end

local function fade_text(seconds)
	local text = string.format("%.3f", tonumber(seconds) or 0)
	text = text:gsub("0+$", ""):gsub("%.$", "")
	if text == "" or text == "-" then
		return "0"
	end
	return text
end

local function lengths_for(cues, modes, ending)
	local groups = {}
	local order = {}
	for _, cue in ipairs(cues or {}) do
		local folder = cue.folder or ""
		if not groups[folder] then
			groups[folder] = {}
			order[#order + 1] = folder
		end
		local list = groups[folder]
		list[#list + 1] = cue
	end
	local by_key = {}
	for _, folder in ipairs(order) do
		local list = groups[folder]
		local mode = modes and modes[folder] or nil
		local planned = timeline.item_lengths(list, mode, ending)
		for index, cue in ipairs(list) do
			by_key[cue.key] = planned[index]
		end
	end
	return by_key, groups
end

local function marker_updates(cues, markers)
	local links = {}
	for _, cue in ipairs(cues or {}) do
		if cue.marker_id ~= nil then
			links[#links + 1] = { marker_id = cue.marker_id, position = cue.time }
		end
	end
	return landing.follow(links, markers)
end

local function item_steps(cues, modes, ending, measured, written)
	local planned, groups = lengths_for(cues, modes, ending)
	local steps = {}
	for _, cue in ipairs(cues or {}) do
		local current = measured and measured[cue.key]
		if current then
			local want = planned[cue.key] or 0.5
			local current_length = current.length or 0
			local current_fadein = current.fadein or 0
			local last = written and written[cue.key]
			local planned_after = want
			local length_moved = last and math.abs(current_length - last.length) > 0.0005
			local fade_moved = last and math.abs(current_fadein - last.fadein) > 0.0005
			if fade_moved and not length_moved then
				local folder = cue.folder or ""
				local copy = {}
				local position = nil
				for index, other in ipairs(groups[folder] or {}) do
					if other.key == cue.key then
						position = index
						local clone = {}
						for key, value in pairs(other) do
							clone[key] = value
						end
						clone.fade = fade_text(current_fadein)
						copy[index] = clone
					else
						copy[index] = other
					end
				end
				local again = timeline.item_lengths(copy, modes and modes[folder], ending)
				if position and again[position] then
					planned_after = again[position]
				end
			end
			local step = timeline.display_step({
				length = current_length,
				fadein = current_fadein,
				planned = want,
				planned_after = planned_after,
				fade = fade_number(cue.fade),
				stored_fade = cue.fade,
				last_length = last and last.length or nil,
				last_fadein = last and last.fadein or nil,
				marker_id = cue.marker_id,
			})
			local write_fade = nil
			if step.kind == "fade" and cue.marker_id ~= nil then
				local text = fade_text(step.fade)
				if text ~= tostring(cue.fade or "") then
					write_fade = text
				end
			end
			steps[#steps + 1] = {
				key = cue.key,
				step = step,
				write_fade = write_fade,
			}
		end
	end
	return steps
end

local function hover_text(cue)
	return timeline.hover_text(cue)
end

return {
	fade_number = fade_number,
	fade_text = fade_text,
	marker_updates = marker_updates,
	item_steps = item_steps,
	hover_text = hover_text,
}
