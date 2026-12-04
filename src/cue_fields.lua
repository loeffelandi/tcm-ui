-- Cue fields stored on an item. The extended state is the record.
-- The notes keep the same lines, plus any text that is not a cue field.

local editor = require("cue_editor")

local STORE_KEYS = { "command", "cue_number", "cue_name", "cue_command", "fade", "delay" }
local NOTE_KEYS = { "command", "cue_number", "cue_name", "fade", "delay" }
local LINE_ORDER = { "command", "cue_number", "cue_name", "fade", "delay" }
local ITEM_STATE = "P_EXT:TCM"
local KNOWN_NOTE = {
	marker = true,
	command = true,
	cue_number = true,
	cue_name = true,
	cue_command = true,
	fade = true,
	delay = true,
}
local COMMANDS = {
	go = "Go",
	["goto"] = "Goto",
	top = "Top",
	on = "On",
	off = "Off",
	kill = "Kill",
}

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
end

local function clean(value)
	return tostring(value or ""):gsub("\r", ""):gsub("\n", " ")
end

local function encode(fields, marker_id)
	local lines = {}
	if marker_id ~= nil then
		lines[#lines + 1] = "marker=" .. tostring(marker_id)
	end
	for _, key in ipairs(STORE_KEYS) do
		lines[#lines + 1] = key .. "=" .. clean(fields[key])
	end
	return table.concat(lines, "\n")
end

local function is_cue(fields)
	if not fields then
		return false
	end
	for _, key in ipairs(STORE_KEYS) do
		if fields[key] ~= nil then
			return true
		end
	end
	return false
end

local function lines_of(text)
	local lines = {}
	text = tostring(text or "")
	if text == "" then
		return lines
	end
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	if text:sub(-1) == "\n" and lines[#lines] == "" then
		lines[#lines] = nil
	end
	return lines
end

local function classify(text)
	local fields = {}
	local marker_id = nil
	local other = {}
	local cue = false
	for _, line in ipairs(lines_of(text)) do
		line = line:gsub("\r", "")
		local key, value = line:match("^([^=]+)=(.*)$")
		if key and KNOWN_NOTE[key] then
			cue = true
			if key == "marker" then
				marker_id = tonumber(value)
			else
				fields[key] = value or ""
			end
		else
			other[#other + 1] = line
		end
	end
	return fields, marker_id, table.concat(other, "\n"), cue
end

local function marker_id_of(value)
	local id = tonumber(value)
	if id == nil or id < 0 or id ~= math.floor(id) then
		return nil
	end
	return id
end

local function stored_value(fields, key)
	if fields[key] == nil then
		return ""
	end
	return fields[key]
end

local function accept(key, raw, stored)
	raw = clean(raw)
	if key == "command" then
		if raw == "" then
			return ""
		end
		return COMMANDS[raw:lower()] or stored
	end
	if key == "cue_number" or key == "fade" or key == "delay" then
		if raw == "" then
			return ""
		end
		local places = key == "cue_number" and 3 or 2
		return editor.canonical_number(raw, places) or stored
	end
	if key == "cue_name" and raw:find('["{}%[%]<>]') then
		return stored
	end
	if key == "cue_command" and (raw:find('"', 1, true) or raw:find("]", 1, true)) then
		return stored
	end
	return raw
end

local function splice(notes_text, fields)
	local wanted = {}
	for _, key in ipairs(NOTE_KEYS) do
		wanted[key] = clean(fields[key])
	end
	local seen = {}
	local out = {}
	for _, line in ipairs(lines_of(notes_text)) do
		local key = line:gsub("\r", ""):match("^([^=]+)=")
		if key and wanted[key] ~= nil and not seen[key] then
			out[#out + 1] = key .. "=" .. wanted[key]
			seen[key] = true
		elseif not (key and KNOWN_NOTE[key]) then
			out[#out + 1] = line:gsub("\r", "")
		end
	end
	for _, key in ipairs(LINE_ORDER) do
		if wanted[key] ~= nil and not seen[key] then
			out[#out + 1] = key .. "=" .. wanted[key]
		end
	end
	return table.concat(out, "\n")
end

local function values_differ(left, right)
	for _, key in ipairs(STORE_KEYS) do
		if stored_value(left, key) ~= stored_value(right, key) then
			return true
		end
	end
	return false
end

-- REAPER may restore item notes with CRLF after an undo; only the text decides a rewrite.
local function normalize_endings(text)
	return (text or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
end

local function reconcile(ext_text, notes_text)
	local ext_fields, ext_marker = classify(ext_text)
	local note_fields, note_marker = classify(notes_text)
	local has_ext = is_cue(ext_fields)
	local has_lines = is_cue(note_fields)
	if not has_ext and not has_lines then
		return nil, nil, nil
	end
	local marker_id = marker_id_of(ext_marker)
	if marker_id == nil then
		marker_id = marker_id_of(note_marker)
	end
	if marker_id == nil and not has_ext then
		return nil, nil, nil
	end
	local merged = {}
	for _, key in ipairs(STORE_KEYS) do
		merged[key] = stored_value(ext_fields, key)
	end
	if has_lines then
		for _, key in ipairs(NOTE_KEYS) do
			if note_fields[key] ~= nil then
				merged[key] = accept(key, note_fields[key], stored_value(ext_fields, key))
			end
		end
	end
	if not has_ext and note_fields.cue_command ~= nil then
		merged.cue_command = accept("cue_command", note_fields.cue_command, "")
	end
	local previous = {}
	for _, key in ipairs(STORE_KEYS) do
		previous[key] = stored_value(ext_fields, key)
	end
	local changed = has_lines and values_differ(merged, has_ext and ext_fields or {})
	local new_notes = splice(notes_text, merged)
	local new_ext = encode(merged, marker_id)
	local notes_differ = new_notes ~= normalize_endings(notes_text)
	local state_differ = new_ext ~= (ext_text or "")
	if not notes_differ and not state_differ then
		return merged, marker_id, nil
	end
	return merged, marker_id, {
		notes = notes_differ and new_notes or nil,
		state = state_differ and new_ext or nil,
		previous = previous,
		raw_notes = notes_text or "",
		changed = changed,
	}
end

local function item_string(item, key, value)
	if value == nil then
		local first, second = reaper.GetSetMediaItemInfo_String(item, key, "", false)
		return text_result(first, second)
	end
	reaper.GetSetMediaItemInfo_String(item, key, value, true)
end

local function write(item, fields, marker_id)
	local encoded = encode(fields, marker_id)
	item_string(item, ITEM_STATE, encoded)
	local notes = item_string(item, "P_NOTES")
	local spliced = splice(notes, fields)
	if spliced ~= notes then
		item_string(item, "P_NOTES", spliced)
	end
end

local function read(item)
	local ext_text = item_string(item, ITEM_STATE)
	local notes = item_string(item, "P_NOTES")
	local fields, marker_id, move = reconcile(ext_text, notes)
	if not fields then
		return nil, nil, nil
	end
	if not move then
		return fields, marker_id, nil
	end
	move.item = item
	if move.state == nil and move.notes == nil then
		return fields, marker_id, nil
	end
	return fields, marker_id, move
end

return {
	encode = encode,
	classify = classify,
	is_cue = is_cue,
	reconcile = reconcile,
	splice = splice,
	read = read,
	write = write,
	state_key = ITEM_STATE,
}
