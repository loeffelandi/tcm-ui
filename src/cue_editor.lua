-- Plans a new cue and the marker name after a field or time edit.
-- The folder name is the executor. The item length is not a field.

local syntax = require("marker_syntax")

local function empty_fields(executor)
	return {
		executor = executor or "",
		command = "",
		cue_number = "",
		cue_name = "",
		cue_command = "",
		fade = "",
		delay = "",
	}
end

local function plan_new(track, cursor, dialect)
	if not track or not track.name or track.name == "" then
		return nil
	end
	local fields = empty_fields(track.folder)
	local ok, name = syntax.write_for(fields, dialect)
	return {
		track = track.name,
		time = cursor or 0,
		fields = fields,
		marker_name = ok and name or "",
		cue_number = fields.cue_number,
	}
end

local function copy_fields(cue)
	return {
		executor = cue.folder or cue.executor or "",
		command = cue.command or "",
		cue_number = cue.cue_number or "",
		cue_name = cue.cue_name or "",
		cue_command = cue.cue_command or "",
		fade = cue.fade or "",
		delay = cue.delay or "",
	}
end

local function parsed_base(stored_name, marker_id, dialect)
	local ok, fields
	if syntax.choice(dialect) == "ma3" then
		ok, fields = syntax.parse_ma3(stored_name or "", marker_id)
	else
		ok, fields = syntax.parse(stored_name or "", marker_id)
	end
	if not ok then
		return nil
	end
	return fields
end

local function edit_fields(cue, patch, marker_id, stored_name, dialect)
	local base = cue
	if cue == nil then
		base = parsed_base(stored_name, marker_id, dialect)
		if not base then
			return {
				accepted = false,
				marker_id = marker_id,
				name = stored_name or "",
			}
		end
	end
	local fields = copy_fields(base or {})
	for key, value in pairs(patch or {}) do
		fields[key] = value
	end
	local ok, name = syntax.write_for(fields, dialect)
	if not ok then
		return {
			accepted = false,
			marker_id = marker_id,
			name = stored_name or "",
		}
	end
	return {
		accepted = true,
		marker_id = marker_id,
		name = name,
		fields = fields,
	}
end

local function split_name(text)
	text = tostring(text or "")
	local words, number, span = text:match("^(.-)%s+(%d+)x(%d+)$")
	if not number then
		number, span = text:match("^(%d+)x(%d+)$")
		words = ""
	end
	span = tonumber(span)
	if number and span and span >= 1 then
		return words, tonumber(number), span
	end
	local only = text:match("^(%d+)$")
	if only then
		return "", tonumber(only), nil
	end
	words, number = text:match("^(.-)%s+(%d+)$")
	if number then
		return words, tonumber(number), nil
	end
	return text, nil, nil
end

local function cue_name(words, number)
	if words == "" then
		return tostring(number)
	end
	return words .. " " .. tostring(number)
end

local function names(text, count, interval)
	local words, number, inline = split_name(text)
	local span = tonumber(interval)
	if not (span and span >= 1) then
		span = inline
	end
	local cycle = span and span >= 1 and number ~= nil
	local result = {}
	for index = 1, count do
		if number == nil then
			result[index] = text or ""
		elseif cycle then
			result[index] = cue_name(words, number + ((index - 1) % span))
		else
			result[index] = cue_name(words, number + index - 1)
		end
	end
	return result
end

local function rename(cues, text, interval)
	local ordered = {}
	for _, cue in ipairs(cues or {}) do
		ordered[#ordered + 1] = cue
	end
	table.sort(ordered, function(left, right)
		return (left.time or 0) < (right.time or 0)
	end)
	local planned = names(text, #ordered, interval)
	local rows = {}
	for index, cue in ipairs(ordered) do
		rows[index] = {
			marker_id = cue.marker_id,
			time = cue.time,
			cue_name = planned[index],
		}
	end
	return rows
end

local function move_time(marker_id, name, time)
	return {
		marker_id = marker_id,
		name = name or "",
		time = time,
	}
end

local function trim(value)
	return (tostring(value or ""):match("^%s*(.-)%s*$"))
end

local function decimal_parts(text)
	local whole, frac = text:match("^(%d+)%.(%d+)$")
	if whole then
		return whole, frac
	end
	whole = text:match("^(%d+)$")
	if whole then
		return whole, ""
	end
	return nil
end

local function scaled(whole, frac, scale)
	return tonumber(whole .. frac .. string.rep("0", scale - #frac))
end

local function below_hundredth(whole, frac)
	local scale = math.max(#frac, 2)
	return scaled(whole, frac, scale) < scaled("0", "01", scale)
end

local function step_parts(step)
	local text = trim(step)
	if text == "" then
		return "1", ""
	end
	local whole, frac = decimal_parts(text)
	if not whole or below_hundredth(whole, frac) then
		return nil
	end
	return whole, frac
end

local function format_scaled(value, scale)
	if scale == 0 then
		return string.format("%.0f", value)
	end
	local digits = string.format("%.0f", value)
	if #digits <= scale then
		digits = string.rep("0", scale - #digits + 1) .. digits
	end
	local whole = digits:sub(1, #digits - scale)
	local frac = digits:sub(#digits - scale + 1):gsub("0+$", "")
	if frac == "" then
		return whole
	end
	return whole .. "." .. frac
end

local function stored_number(cue)
	if cue.cue_number == nil then
		return ""
	end
	return tostring(cue.cue_number)
end

local function parse_renumber(text)
	text = trim(text)
	local start, block, step = text:match("^(%d+%.?%d*)%s*x%s*(%d+)%s*/%s*(%d+%.?%d*)$")
	if start then
		return start, step, block
	end
	start, step = text:match("^(%d+%.?%d*)%s*/%s*(%d+%.?%d*)$")
	if start then
		return start, step, nil
	end
	start, block = text:match("^(%d+%.?%d*)%s*x%s*(%d+)$")
	if start then
		return start, "1", block
	end
	start = text:match("^(%d+%.?%d*)$")
	if start then
		return start, "1", nil
	end
	return nil
end

local function number_cues(cues, syntax)
	local ordered = {}
	for _, cue in ipairs(cues or {}) do
		ordered[#ordered + 1] = cue
	end
	table.sort(ordered, function(left, right)
		return (left.time or 0) < (right.time or 0)
	end)
	local function pack(numbers)
		local rows = {}
		for index, cue in ipairs(ordered) do
			rows[index] = {
				marker_id = cue.marker_id,
				time = cue.time,
				cue_number = numbers[index],
			}
		end
		return rows
	end
	local function unchanged()
		local numbers = {}
		for index, cue in ipairs(ordered) do
			numbers[index] = stored_number(cue)
		end
		return pack(numbers)
	end
	if #ordered == 0 then
		return {}
	end
	local start_text, step_text, block_text = parse_renumber(syntax)
	local start_whole, start_frac = decimal_parts(start_text or "")
	local step_whole, step_frac = step_parts(step_text or "")
	local cycle = tonumber(block_text)
	if block_text and (not cycle or cycle < 1) then
		return unchanged()
	end
	if not start_whole or not step_whole then
		return unchanged()
	end
	local scale = math.max(#start_frac, #step_frac)
	local start_i = scaled(start_whole, start_frac, scale)
	local step_i = scaled(step_whole, step_frac, scale)
	local numbers = {}
	for index = 1, #ordered do
		local steps = index - 1
		if cycle then
			steps = (index - 1) % cycle
		end
		numbers[index] = format_scaled(start_i + steps * step_i, scale)
	end
	return pack(numbers)
end

return {
	plan_new = plan_new,
	edit_fields = edit_fields,
	move_time = move_time,
	names = names,
	rename = rename,
	number_cues = number_cues,
}
