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
	local only = text:match("^(%d+)$")
	if only then
		return "", tonumber(only)
	end
	local words, number = text:match("^(.-)%s+(%d+)$")
	if number then
		return words, tonumber(number)
	end
	return text, nil
end

local function cue_name(words, number)
	if words == "" then
		return tostring(number)
	end
	return words .. " " .. tostring(number)
end

local function names(text, count, interval)
	local words, number = split_name(text)
	local span = tonumber(interval)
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

return {
	plan_new = plan_new,
	edit_fields = edit_fields,
	move_time = move_time,
	names = names,
	rename = rename,
}
