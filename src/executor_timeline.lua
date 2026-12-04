-- Plans Timecode Mate markers from executor folder cues.
-- The folder name is the executor. The sub-track name is overview only.
-- Item length, the take line, and the hover text are planned here too.

local syntax = require("marker_syntax")

local HALF = 0.5
local TAIL = 4
local EPS = 0.0005

local function trim(value)
	return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

local function item_line(cue)
	cue = cue or {}
	local number = trim(cue.cue_number)
	local name = trim(cue.cue_name)
	if number ~= "" and name ~= "" then
		return number .. " " .. name
	end
	if number ~= "" then
		return number
	end
	return name
end

local function hover_text(cue)
	cue = cue or {}
	return table.concat({
		"command " .. tostring(cue.command or ""),
		"cue command " .. tostring(cue.cue_command or ""),
		"fade " .. tostring(cue.fade or ""),
		"delay " .. tostring(cue.delay or ""),
		"marker " .. tostring(cue.marker_id or ""),
	}, "\n")
end

local function fade_seconds(cue)
	local fade = tonumber(cue and cue.fade)
	if not fade or fade ~= fade or fade < 0 then
		return 0
	end
	return fade
end

local function at_least_fade(base, fade)
	if fade > base then
		return fade
	end
	return base
end

local function short_length(fade)
	return at_least_fade(HALF, fade)
end

local function releases(cue)
	local command = trim(cue and cue.command)
	return command == "Off" or command == "Kill"
end

local function item_lengths(cues, mode, ending)
	local rows = {}
	for index, cue in ipairs(cues or {}) do
		rows[#rows + 1] = {
			index = index,
			time = tonumber(cue.time) or 0,
			cue = cue,
		}
	end
	table.sort(rows, function(left, right)
		if left.time == right.time then
			return left.index < right.index
		end
		return left.time < right.time
	end)
	local shared = {}
	for index, row in ipairs(rows) do
		if index > 1 and row.time == rows[index - 1].time then
			shared[row.time] = true
		end
	end
	local out = {}
	local hold = mode ~= "bump"
	for index, row in ipairs(rows) do
		local fade = fade_seconds(row.cue)
		local length
		if not hold or releases(row.cue) or shared[row.time] then
			length = short_length(fade)
		elseif index < #rows then
			local gap = rows[index + 1].time - row.time
			if gap <= 0 then
				length = short_length(fade)
			else
				length = at_least_fade(gap, fade)
			end
		else
			local tail = TAIL
			if ending ~= nil and ending > row.time then
				tail = ending - row.time
			end
			if tail <= 0 then
				length = short_length(fade)
			else
				length = at_least_fade(tail, fade)
			end
		end
		out[row.index] = length
	end
	return out
end

local function timecode_track(name)
	name = tostring(name or "")
	if name:sub(1, 2) == "TC" then
		return true
	end
	for word in name:gmatch("%w+") do
		if word == "LTC" then
			return true
		end
	end
	return false
end

local function program_end(items)
	for _, item in ipairs(items or {}) do
		if item.video and not timecode_track(item.track) then
			return (tonumber(item.position) or 0) + (tonumber(item.length) or 0)
		end
	end
	return nil
end

local function different(left, right)
	return math.abs((tonumber(left) or 0) - (tonumber(right) or 0)) > EPS
end

local function round_hundredth(value)
	local number = tonumber(value)
	if not number or number ~= number or number < 0 then
		return 0
	end
	return math.floor(number * 100 + 0.5 + 1e-9) / 100
end

local function duration_text(value)
	local text = tostring(value or "")
	if text:match("^%s*$") then
		return ""
	end
	local number = tonumber(text)
	if not number or number ~= number or number < 0 then
		return text
	end
	local formatted = string.format("%.2f", round_hundredth(number))
	formatted = formatted:gsub("0+$", ""):gsub("%.$", "")
	if formatted == "" then
		return "0"
	end
	return formatted
end

local function fade_in_for(length, fade)
	if fade <= 0 then
		return 0
	end
	if fade < length then
		return fade
	end
	return length
end

local function display_step(state)
	state = state or {}
	local planned = tonumber(state.planned) or HALF
	local fade = tonumber(state.fade) or 0
	if fade < 0 then
		fade = 0
	end
	local marker_id = state.marker_id
	if state.last_length == nil then
		return {
			kind = "apply",
			length = planned,
			fadein = fade_in_for(planned, fade),
			fade = state.stored_fade,
			marker_id = marker_id,
		}
	end
	if different(state.length, state.last_length) then
		return {
			kind = "edge",
			length = planned,
			fadein = fade_in_for(planned, fade),
			fade = state.stored_fade,
			marker_id = marker_id,
		}
	end
	if different(state.fadein, state.last_fadein) then
		local dragged = tonumber(state.fadein) or 0
		if dragged < 0 then
			dragged = 0
		end
		dragged = round_hundredth(dragged)
		local length = tonumber(state.length) or planned
		local next_planned = tonumber(state.planned_after) or planned
		if next_planned < length then
			length = next_planned
		end
		return {
			kind = "fade",
			length = length,
			fadein = fade_in_for(length, dragged),
			fade = dragged,
			marker_id = marker_id,
		}
	end
	return {
		kind = "apply",
		length = planned,
		fadein = fade_in_for(planned, fade),
		fade = state.stored_fade,
		marker_id = marker_id,
	}
end

local function mode_name(stored)
	if stored == "bump" then
		return "bump"
	end
	return "status"
end

local function toggled_mode(stored)
	if mode_name(stored) == "bump" then
		return "status"
	end
	return "bump"
end

local function mode_icon(stored)
	return "executor-" .. mode_name(stored) .. ".png"
end

local function contains(list, id)
	for _, existing in ipairs(list) do
		if existing == id then
			return true
		end
	end
	return false
end

local function plan(cues, owned_ids, existing_markers)
	local present = {}
	for _, marker in ipairs(existing_markers or {}) do
		present[marker.id] = true
	end
	local writes = {}
	local kept = {}
	for _, cue in ipairs(cues or {}) do
		local ok, name = syntax.write({
			executor = cue.folder or "",
			command = cue.command,
			cue_number = cue.cue_number,
			cue_name = cue.cue_name,
			cue_command = cue.cue_command,
			fade = cue.fade,
			delay = cue.delay,
		})
		local marker_id = cue.marker_id
		if marker_id ~= nil and not present[marker_id] then
			marker_id = nil
		end
		writes[#writes + 1] = {
			key = cue.key,
			marker_id = marker_id,
			time = cue.time,
			name = ok and name or nil,
		}
		if marker_id ~= nil then
			kept[marker_id] = true
		end
	end
	local deletes = {}
	for _, id in ipairs(owned_ids or {}) do
		if not kept[id] and present[id] and not contains(deletes, id) then
			deletes[#deletes + 1] = id
		end
	end
	return {
		writes = writes,
		deletes = deletes,
	}
end

return {
	plan = plan,
	item_line = item_line,
	hover_text = hover_text,
	item_lengths = item_lengths,
	timecode_track = timecode_track,
	program_end = program_end,
	display_step = display_step,
	duration_text = duration_text,
	round_hundredth = round_hundredth,
	mode_name = mode_name,
	toggled_mode = toggled_mode,
	mode_icon = mode_icon,
}
