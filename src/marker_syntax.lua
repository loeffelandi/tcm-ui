-- Parse and write a TimecodeMAte v2.1 marker name.
-- The marker number is never read and never becomes a cue number.

local COMMANDS = {
	go = "Go",
	["goto"] = "Goto",
	top = "Top",
	on = "On",
	off = "Off",
	kill = "Kill",
}

local FIELD_KEYS = {
	"executor",
	"cue_number",
	"cue_name",
	"cue_command",
	"fade",
	"delay",
	"command",
}

local function empty_fields()
	return {
		executor = "",
		cue_number = "",
		cue_name = "",
		cue_command = "",
		fade = "",
		delay = "",
		command = "",
	}
end

local function trim(value)
	return (value:match("^%s*(.-)%s*$"))
end

local function is_number(word)
	return word:match("^%d+$") ~= nil or word:match("^%d+%.%d+$") ~= nil
end

local function as_text(value)
	if value == nil then
		return ""
	end
	if type(value) == "number" then
		if value == math.floor(value) then
			return string.format("%.0f", value)
		end
		return string.format("%.10g", value)
	end
	return tostring(value)
end

local function canonical_command(value)
	if value == nil or value == "" then
		return ""
	end
	return COMMANDS[tostring(value):lower()]
end

local function parse(name, marker_number)
	local fields = empty_fields()
	if name == nil or name == "" then
		return true, fields, marker_number
	end

	local i = 1
	local n = #name
	local name_words = {}
	local name_started = false

	local function fail()
		return false, nil, marker_number
	end

	while i <= n do
		local c = name:sub(i, i)
		if c == " " or c == "\t" then
			i = i + 1
		elseif c == "{" then
			local close = name:find("}", i + 1, true)
			if not close or fields.executor ~= "" then
				return fail()
			end
			fields.executor = trim(name:sub(i + 1, close - 1))
			i = close + 1
		elseif c == "<" then
			local close = name:find(">", i + 1, true)
			if not close or fields.command ~= "" then
				return fail()
			end
			local command = canonical_command(trim(name:sub(i + 1, close - 1)))
			if command == nil then
				return fail()
			end
			fields.command = command
			i = close + 1
		elseif c == "[" then
			local close = name:find("]", i + 1, true)
			if not close then
				return fail()
			end
			local inner = name:sub(i + 1, close - 1)
			local fade = inner:match("^[Ff][Aa][Dd][Ee]%s*=%s*(.-)%s*$")
			local delay = inner:match("^[Dd][Ee][Ll][Aa][Yy]%s*=%s*(.-)%s*$")
			if fade then
				if fields.fade ~= "" then
					return fail()
				end
				fields.fade = fade
			elseif delay then
				if fields.delay ~= "" then
					return fail()
				end
				fields.delay = delay
			else
				if fields.cue_command ~= "" or inner:find('"', 1, true) then
					return fail()
				end
				fields.cue_command = trim(inner)
			end
			i = close + 1
		elseif c == "}" or c == ">" or c == "]" then
			return fail()
		else
			local j = i
			while j <= n do
				local d = name:sub(j, j)
				if d == " " or d == "\t" or d == "{" or d == "}" or d == "<" or d == ">" or d == "[" or d == "]" then
					break
				end
				j = j + 1
			end
			local word = name:sub(i, j - 1)
			if word:find('"', 1, true) then
				return fail()
			end
			if is_number(word) and not name_started then
				if fields.cue_number ~= "" then
					return fail()
				end
				fields.cue_number = word
			else
				name_started = true
				name_words[#name_words + 1] = word
			end
			i = j
		end
	end

	fields.cue_name = table.concat(name_words, " ")
	if fields.cue_name:find('["{}%[%]<>]') then
		return fail()
	end
	return true, fields, marker_number
end

local function write(fields)
	fields = fields or empty_fields()
	local command = canonical_command(fields.command)
	if fields.command ~= nil and fields.command ~= "" and command == nil then
		return false, nil
	end

	local cue_name = as_text(fields.cue_name)
	if cue_name:find('["{}%[%]<>]') then
		return false, nil
	end

	local cue_command = as_text(fields.cue_command)
	if cue_command:find('"', 1, true) or cue_command:find("]", 1, true) then
		return false, nil
	end

	local executor = as_text(fields.executor)
	if executor:find("}", 1, true) then
		return false, nil
	end

	local parts = {}
	if executor ~= "" then
		parts[#parts + 1] = "{" .. executor .. "}"
	end
	if command ~= "" then
		parts[#parts + 1] = "<" .. command .. ">"
	end
	local cue_number = as_text(fields.cue_number)
	if cue_number ~= "" then
		parts[#parts + 1] = cue_number
	end
	if cue_name ~= "" then
		parts[#parts + 1] = cue_name
	end
	if cue_command ~= "" then
		parts[#parts + 1] = "[" .. cue_command .. "]"
	end
	local fade = as_text(fields.fade)
	if fade ~= "" then
		parts[#parts + 1] = "[fade=" .. fade .. "]"
	end
	local delay = as_text(fields.delay)
	if delay ~= "" then
		parts[#parts + 1] = "[delay=" .. delay .. "]"
	end
	return true, table.concat(parts, " ")
end

local function apply(stored_name, patch, marker_number)
	stored_name = stored_name or ""
	local ok, fields, id = parse(stored_name, marker_number)
	if not ok then
		return false, stored_name, marker_number
	end
	for _, key in ipairs(FIELD_KEYS) do
		if patch ~= nil and patch[key] ~= nil then
			fields[key] = patch[key]
		end
	end
	local wrote, new_name = write(fields)
	if not wrote then
		return false, stored_name, marker_number
	end
	return true, new_name, id
end

return {
	parse = parse,
	write = write,
	apply = apply,
}
