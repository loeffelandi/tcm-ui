-- Plans a new cue and the marker name after a field or time edit.
-- The folder name is the executor. The item length is not a field.

local syntax = require("marker_syntax")
local timeline = require("executor_timeline")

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

local THOUSANDTH = 1000

local function trim_number(value)
	return (tostring(value or ""):match("^%s*(.-)%s*$"))
end

local function thousandths_of(text)
	text = trim_number(text)
	local whole, frac = text:match("^(%d+)%.(%d+)$")
	if whole then
		if #frac == 0 or #frac > 3 then
			return nil
		end
		return tonumber(whole) * THOUSANDTH + tonumber(frac .. string.rep("0", 3 - #frac))
	end
	whole = text:match("^(%d+)$")
	if whole then
		return tonumber(whole) * THOUSANDTH
	end
	return nil
end

local function first_above(previous, step)
	local remainder = previous % step
	if remainder == 0 then
		return previous + step
	end
	return previous + (step - remainder)
end

local function format_thousandths(value)
	local digits = string.format("%.0f", value)
	if #digits <= 3 then
		digits = string.rep("0", 4 - #digits) .. digits
	end
	local whole = digits:sub(1, #digits - 3)
	local frac = digits:sub(#digits - 2):gsub("0+$", "")
	if frac == "" then
		return whole
	end
	return whole .. "." .. frac
end

local function auto_cue(time, cues)
	time = tonumber(time) or 0
	local used = {}
	local numbered = {}
	local previous_time, next_time
	for _, cue in ipairs(cues or {}) do
		local value = thousandths_of(cue.cue_number)
		if value then
			used[value] = true
			local at = tonumber(cue.time) or 0
			numbered[#numbered + 1] = { time = at, value = value }
			if at < time and (previous_time == nil or at > previous_time) then
				previous_time = at
			end
			if at > time and (next_time == nil or at < next_time) then
				next_time = at
			end
		end
	end
	local lower, upper
	for _, row in ipairs(numbered) do
		if previous_time and row.time == previous_time and (lower == nil or row.value > lower) then
			lower = row.value
		end
		if next_time and row.time == next_time and (upper == nil or row.value < upper) then
			upper = row.value
		end
	end
	if lower and upper and lower >= upper then
		return "", ""
	end
	local steps = upper == nil and { THOUSANDTH } or { THOUSANDTH, 100, 10, 1 }
	for _, step in ipairs(steps) do
		local candidate = lower == nil and (step == THOUSANDTH and THOUSANDTH or step) or first_above(lower, step)
		local guard = 0
		while candidate > 0 and (upper == nil or candidate < upper) and guard < 100000 do
			if not used[candidate] then
				local number = format_thousandths(candidate)
				return number, "Cue " .. number
			end
			candidate = candidate + step
			guard = guard + 1
		end
	end
	return "", ""
end

local function plan_new(track, cursor, dialect, cues)
	if not track or not track.name or track.name == "" then
		return nil
	end
	local fields = empty_fields(track.folder)
	if track.folder and track.folder ~= "" then
		local mine = {}
		for _, cue in ipairs(cues or {}) do
			local folder = cue.folder or cue.executor or ""
			if folder == "" or folder == track.folder then
				mine[#mine + 1] = cue
			end
		end
		fields.cue_number, fields.cue_name = auto_cue(cursor or 0, mine)
	end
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
	fields.fade = timeline.duration_text(fields.fade)
	fields.delay = timeline.duration_text(fields.delay)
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

local function number_partial(text, places)
	if text == "" or text:match("^%d+$") then
		return true
	end
	local frac = text:match("^%d+[.,](%d*)$")
	return frac ~= nil and #frac <= places
end

local function slash_partial(body)
	local after = body:match("^%s*/(.*)$")
	if not after then
		return false
	end
	local step = after:match("^%s*(.*)$")
	return number_partial(step, 3)
end

local function syntax_partial(text)
	if text == "" then
		return true
	end
	local number, rest = text:match("^(%d+[.,]?%d*)(.*)$")
	if not number or not number_partial(number, 3) then
		return false
	end
	if rest == "" or rest:match("^%s+$") then
		return true
	end
	if rest:match("^%s*/") then
		return slash_partial(rest)
	end
	local after_x = rest:match("^[xX](.*)$") or rest:match("^%s+[xX](.*)$")
	if not after_x then
		return false
	end
	if after_x == "" or after_x:match("^%s+$") then
		return true
	end
	local block_rest = after_x:match("^%s*(.*)$")
	local block, tail = block_rest:match("^(%d+)(.*)$")
	if not block then
		return false
	end
	if tail == "" or tail:match("^%s+$") then
		return true
	end
	return slash_partial(tail)
end

local function partial(text, kind)
	if text == "" then
		return true
	end
	if kind == "cue" then
		return number_partial(text, 3)
	end
	if kind == "duration" then
		return number_partial(text, 2)
	end
	if kind == "syntax" then
		return syntax_partial(text)
	end
	return false
end

local function is_deletion(previous, proposed)
	if #proposed >= #previous then
		return false
	end
	local at = 1
	for index = 1, #proposed do
		local found = previous:find(proposed:sub(index, index), at, true)
		if not found then
			return false
		end
		at = found + 1
	end
	return true
end

local function accept_edit(previous, proposed, kind)
	previous = tostring(previous or "")
	proposed = tostring(proposed or "")
	if partial(proposed, kind) or is_deletion(previous, proposed) then
		return proposed
	end
	return previous
end

local function canonical_number(text, places)
	text = trim(text):gsub(",", ".")
	if text == "" then
		return nil
	end
	local whole, frac
	if text:match("^%d+%.$") or text:match("^%d+$") then
		whole = text:match("^(%d+)")
		frac = ""
	else
		whole, frac = text:match("^(%d+)%.(%d+)$")
		if not whole or #frac > places then
			return nil
		end
	end
	whole = whole:gsub("^0+", "")
	if whole == "" then
		whole = "0"
	end
	frac = frac:gsub("0+$", "")
	if frac == "" then
		return whole
	end
	return whole .. "." .. frac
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
	if #ordered == 0 then
		return {}
	end
	local typed = trim(syntax == nil and "" or tostring(syntax)):gsub(",", "."):gsub("X", "x")
	local function kept()
		local numbers = {}
		for index, cue in ipairs(ordered) do
			numbers[index] = cue.cue_number or ""
		end
		return pack(numbers)
	end
	if typed == "" then
		local numbers = {}
		for index = 1, #ordered do
			numbers[index] = ""
		end
		return pack(numbers)
	end
	local function too_fine(text)
		local frac = text and text:match("^%d+%.(%d+)$")
		return frac ~= nil and #frac > 3
	end
	local start_text, step_text, block_text = parse_renumber(typed)
	if not start_text or too_fine(start_text) or too_fine(step_text) then
		return kept()
	end
	local start_whole, start_frac = decimal_parts(start_text or "")
	local step_whole, step_frac = step_parts(step_text or "")
	local cycle = tonumber(block_text)
	if not start_whole or not step_whole or (block_text and (not cycle or cycle < 1)) then
		return kept()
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
	auto_cue = auto_cue,
	edit_fields = edit_fields,
	move_time = move_time,
	names = names,
	rename = rename,
	number_cues = number_cues,
	accept_edit = accept_edit,
	canonical_number = canonical_number,
}
