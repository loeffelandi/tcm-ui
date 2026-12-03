-- Cue fields stored on an item: the extended state is the record, notes keep everything else.

local NOTE_KEYS = { "command", "cue_number", "cue_name", "cue_command", "fade", "delay" }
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

local function text_result(first, second)
	if type(second) == "string" and second ~= "" then
		return second
	end
	if type(first) == "string" then
		return first
	end
	return ""
end

local function encode(fields, marker_id)
	local lines = {}
	if marker_id ~= nil then
		lines[#lines + 1] = "marker=" .. tostring(marker_id)
	end
	for _, key in ipairs(NOTE_KEYS) do
		local value = tostring(fields[key] or ""):gsub("\r", ""):gsub("\n", " ")
		lines[#lines + 1] = key .. "=" .. value
	end
	return table.concat(lines, "\n")
end

local function is_cue(fields)
	return fields.cue_name ~= nil or fields.command ~= nil or fields.cue_number ~= nil
end

local function classify(text)
	local fields = {}
	local marker_id = nil
	local other = {}
	local cue = false
	text = tostring(text or "")
	if text == "" then
		return fields, marker_id, "", false
	end
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	if text:sub(-1) == "\n" and lines[#lines] == "" then
		lines[#lines] = nil
	end
	for _, line in ipairs(lines) do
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

local function migrate(ext_text, notes_text)
	local ext_fields, ext_marker, _, ext_cue = classify(ext_text)
	if ext_cue and is_cue(ext_fields) then
		local note_fields, _, other, note_cue = classify(notes_text)
		local notes = notes_text or ""
		if note_cue and is_cue(note_fields) then
			notes = other
		end
		return ext_fields, ext_marker, ext_text or "", notes, notes ~= (notes_text or "")
	end
	local fields, marker_id, other, cue = classify(notes_text)
	if cue and is_cue(fields) then
		return fields, marker_id, encode(fields, marker_id), other, true
	end
	return nil, nil, ext_text or "", notes_text or "", false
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
	local _, _, _, _, notes_changed = migrate(encoded, notes)
	if notes_changed then
		local _, _, _, kept = migrate(encoded, notes)
		item_string(item, "P_NOTES", kept)
	end
end

local function read(item)
	local ext_text = item_string(item, ITEM_STATE)
	local notes = item_string(item, "P_NOTES")
	local fields, marker_id, new_ext, new_notes, changed = migrate(ext_text, notes)
	if not fields then
		return nil, nil, nil
	end
	if not changed then
		return fields, marker_id, nil
	end
	local move = { item = item }
	if new_ext ~= ext_text then
		move.state = new_ext
	end
	if new_notes ~= notes then
		move.notes = new_notes
	end
	if move.state == nil and move.notes == nil then
		return fields, marker_id, nil
	end
	return fields, marker_id, move
end

return {
	encode = encode,
	classify = classify,
	is_cue = is_cue,
	migrate = migrate,
	read = read,
	write = write,
	state_key = ITEM_STATE,
}
