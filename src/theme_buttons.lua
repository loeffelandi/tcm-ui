-- Plans the color and mode buttons in the loaded theme's track layout.
-- The theme file is patched only when it sits outside the application bundle.

local START = "; TCM-UI buttons"
local STOP = "; TCM-UI end"

local function command_id(value)
	local number = tonumber(value)
	if not number or number ~= math.floor(number) or number <= 0 then
		return nil
	end
	return tostring(math.floor(number))
end

local function button_lines(color_id, mode_id)
	return {
		START,
		'custom tcp.custom.tcm_color "Color" ' .. color_id .. ' "TCM color" "tcm_color"',
		'custom tcp.custom.tcm_mode "Mode" ' .. mode_id .. ' "TCM mode" "tcm_mode"',
		'custom tcp.custom.tcm_probe "Play" 40044 "TCM probe" "tcm_color"',
		"set tcp.custom.tcm_color [-50 4 22 22 1 0 1 0]",
		"set tcp.custom.tcm_mode [-26 4 22 22 1 0 1 0]",
		"set tcp.custom.tcm_probe [-74 4 22 22 1 0 1 0]",
		STOP,
	}
end

local function split_lines(text)
	text = tostring(text or "")
	if text == "" then
		return {}, false
	end
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	local ended = text:sub(-1) == "\n"
	if ended and lines[#lines] == "" then
		lines[#lines] = nil
	end
	return lines, ended
end

local function join_lines(lines, ended)
	local text = table.concat(lines, "\n")
	if text == "" then
		return ""
	end
	if ended or text:sub(-1) ~= "\n" then
		if ended then
			text = text .. "\n"
		end
	end
	return text
end

local function is_clear_tcp(line)
	return line:match("^%s*clear%s+tcp%.%*%s*$") ~= nil or line:match("^%s*clear%s+tcp%.%*%s*;") ~= nil
end

local function is_layout(line)
	return line:match("^%s*Layout%s") ~= nil or line:match("^%s*Layout$") ~= nil
end

local function strip_block(lines)
	local kept = {}
	local skipping = false
	for _, line in ipairs(lines) do
		if line == START then
			skipping = true
		elseif skipping then
			if line == STOP then
				skipping = false
			end
		else
			kept[#kept + 1] = line
		end
	end
	return kept
end

local function insert_block(lines, block)
	local sections = {}
	local current = {}
	for _, line in ipairs(lines) do
		if is_layout(line) then
			sections[#sections + 1] = current
			current = { line }
		else
			current[#current + 1] = line
		end
	end
	sections[#sections + 1] = current

	local placed = {}
	for _, section in ipairs(sections) do
		local clear_index = nil
		for index, line in ipairs(section) do
			if is_clear_tcp(line) then
				clear_index = index
				break
			end
		end
		local insert_at
		if clear_index then
			insert_at = clear_index + 1
		elseif is_layout(section[1]) then
			insert_at = 2
		else
			insert_at = #section + 1
		end
		if insert_at then
			for index, line in ipairs(section) do
				if index == insert_at then
					for _, block_line in ipairs(block) do
						placed[#placed + 1] = block_line
					end
				end
				placed[#placed + 1] = line
			end
			if insert_at > #section then
				for _, block_line in ipairs(block) do
					placed[#placed + 1] = block_line
				end
			end
		else
			for _, line in ipairs(section) do
				placed[#placed + 1] = line
			end
		end
	end
	return placed
end

local function patch_text(text, color_id, mode_id)
	local lines, ended = split_lines(text)
	lines = strip_block(lines)
	local color = command_id(color_id)
	local mode = command_id(mode_id)
	if not color or not mode then
		return nil, "no-command-id"
	end
	lines = insert_block(lines, button_lines(color, mode))
	if not ended and tostring(text or "") == "" then
		ended = true
	end
	return join_lines(lines, ended), "active"
end

local function remove_text(text)
	local lines, ended = split_lines(text)
	return join_lines(strip_block(lines), ended)
end

local function bundle_theme(path)
	local text = tostring(path or ""):gsub("\\", "/"):lower()
	return text:find("/reaper.app/", 1, true) ~= nil
end

local function sh_quote(text)
	return "'" .. tostring(text):gsub("'", "'\\''") .. "'"
end

local function command_ok(status)
	return status == true or status == 0
end

local function writable(path)
	local file = io.open(path, "r+")
	if not file then
		return false
	end
	file:close()
	return true
end

local function read_file(path)
	local file = io.open(path, "r")
	if not file then
		return nil
	end
	local text = file:read("*a")
	file:close()
	return text
end

local function write_file(path, text, binary)
	local file = io.open(path, binary and "wb" or "w")
	if not file then
		return false
	end
	file:write(text)
	file:close()
	return true
end

local function copy_file(from, to)
	local file = io.open(from, "rb")
	if not file then
		return false
	end
	local text = file:read("*a")
	file:close()
	return write_file(to, text, true)
end

local function backup_once(theme_path, original)
	local dest = theme_path .. ".rtconfig.tcm-bak"
	local existing = io.open(dest, "r")
	if existing then
		existing:close()
		return
	end
	write_file(dest, original or "")
end

local function directory_rtconfig(theme_path)
	local dir = theme_path:match("^(.*)/[^/]+$") or "."
	local base = theme_path:match("([^/]+)%.ReaperTheme$")
	local candidates = {}
	if base then
		candidates[#candidates + 1] = dir .. "/" .. base .. "/rtconfig.txt"
		candidates[#candidates + 1] = dir .. "/" .. base .. "_unpacked/rtconfig.txt"
	end
	candidates[#candidates + 1] = dir .. "/rtconfig.txt"
	if theme_path:sub(-1) == "/" then
		candidates[#candidates + 1] = theme_path .. "rtconfig.txt"
	else
		candidates[#candidates + 1] = theme_path .. "/rtconfig.txt"
	end
	for _, candidate in ipairs(candidates) do
		local file = io.open(candidate, "r")
		if file then
			file:close()
			return candidate
		end
	end
	return nil
end

local function parent_dir(path)
	return path:match("^(.*)/[^/]+$") or "."
end

local function apply_directory(rtconfig, theme_path, color_id, mode_id, color_image, mode_image)
	if not writable(rtconfig) then
		return "readonly"
	end
	local original = read_file(rtconfig)
	if original == nil then
		return "readonly"
	end
	local patched, reason = patch_text(original, color_id, mode_id)
	if not patched then
		return reason
	end
	backup_once(theme_path, original)
	if patched ~= original and not write_file(rtconfig, patched) then
		return "readonly"
	end
	local folder = parent_dir(rtconfig)
	if color_image then
		copy_file(color_image, folder .. "/tcm_color.png")
	end
	if mode_image then
		copy_file(mode_image, folder .. "/tcm_mode.png")
	end
	return "active"
end

local function remove_directory(rtconfig, theme_path)
	if not writable(rtconfig) then
		return false
	end
	local original = read_file(rtconfig)
	if original == nil then
		return false
	end
	local stripped = remove_text(original)
	if stripped ~= original and not write_file(rtconfig, stripped) then
		return false
	end
	local folder = parent_dir(rtconfig)
	os.remove(folder .. "/tcm_color.png")
	os.remove(folder .. "/tcm_mode.png")
	return true
end

local function zip_rtconfig_name(zip_path)
	local handle = io.popen("unzip -Z1 " .. sh_quote(zip_path) .. " 2>/dev/null", "r")
	if not handle then
		return nil
	end
	local chosen = nil
	for line in handle:lines() do
		if line:match("rtconfig%.txt$") and (chosen == nil or #line < #chosen) then
			chosen = line
		end
	end
	handle:close()
	return chosen
end

local function read_zip_text(zip_path, name)
	local handle = io.popen("unzip -p " .. sh_quote(zip_path) .. " " .. sh_quote(name) .. " 2>/dev/null", "r")
	if not handle then
		return nil
	end
	local text = handle:read("*a")
	local closed = handle:close()
	if not command_ok(closed) and (text == nil or text == "") then
		return nil
	end
	return text
end

local function update_zip(zip_path, name, text)
	local root = os.tmpname()
	os.remove(root)
	if not command_ok(os.execute("mkdir -p " .. sh_quote(root))) then
		return false
	end
	local relative_dir = name:match("^(.*)/[^/]+$")
	local dest_dir = root
	if relative_dir and relative_dir ~= "" then
		dest_dir = root .. "/" .. relative_dir
		os.execute("mkdir -p " .. sh_quote(dest_dir))
	end
	local dest = root .. "/" .. name
	local wrote = write_file(dest, text, true)
	local updated = wrote and command_ok(os.execute("cd " .. sh_quote(root) .. " && zip -q " .. sh_quote(zip_path) .. " " .. sh_quote(name)))
	os.execute("rm -rf " .. sh_quote(root))
	return updated == true
end

local function add_zip_image(zip_path, rtconfig_name, image_path, image_name)
	if not image_path then
		return true
	end
	local folder = rtconfig_name:match("^(.*)/[^/]+$") or ""
	local stored = image_name
	if folder ~= "" then
		stored = folder .. "/" .. image_name
	end
	local text = read_file(image_path)
	if text == nil then
		return false
	end
	return update_zip(zip_path, stored, text)
end

local function apply_zip(zip_path, color_id, mode_id, color_image, mode_image)
	if not writable(zip_path) then
		return "readonly"
	end
	local name = zip_rtconfig_name(zip_path)
	if not name then
		return "no-tool"
	end
	local original = read_zip_text(zip_path, name)
	if original == nil then
		return "no-tool"
	end
	local patched, reason = patch_text(original, color_id, mode_id)
	if not patched then
		return reason
	end
	backup_once(zip_path, original)
	if patched ~= original and not update_zip(zip_path, name, patched) then
		return "no-tool"
	end
	add_zip_image(zip_path, name, color_image, "tcm_color.png")
	add_zip_image(zip_path, name, mode_image, "tcm_mode.png")
	return "active"
end

local function remove_zip(zip_path)
	if not writable(zip_path) then
		return false
	end
	local name = zip_rtconfig_name(zip_path)
	if not name then
		return false
	end
	local original = read_zip_text(zip_path, name)
	if original == nil then
		return false
	end
	local stripped = remove_text(original)
	if stripped ~= original and not update_zip(zip_path, name, stripped) then
		return false
	end
	local folder = name:match("^(.*)/[^/]+$") or ""
	for _, image_name in ipairs({ "tcm_color.png", "tcm_mode.png" }) do
		local stored = image_name
		if folder ~= "" then
			stored = folder .. "/" .. image_name
		end
		os.execute("zip -q -d " .. sh_quote(zip_path) .. " " .. sh_quote(stored) .. " >/dev/null 2>&1")
	end
	return true
end

local function apply_theme(theme_path, color_id, mode_id, color_image, mode_image)
	if bundle_theme(theme_path) then
		return "bundle"
	end
	if tostring(theme_path):match("%.ReaperThemeZip$") then
		return apply_zip(theme_path, color_id, mode_id, color_image, mode_image)
	end
	local rtconfig = directory_rtconfig(theme_path)
	if not rtconfig or bundle_theme(rtconfig) then
		return "readonly"
	end
	return apply_directory(rtconfig, theme_path, color_id, mode_id, color_image, mode_image)
end

local function remove_theme(theme_path)
	if bundle_theme(theme_path) then
		return false
	end
	if tostring(theme_path):match("%.ReaperThemeZip$") then
		return remove_zip(theme_path)
	end
	local rtconfig = directory_rtconfig(theme_path)
	if not rtconfig or bundle_theme(rtconfig) then
		return false
	end
	return remove_directory(rtconfig, theme_path)
end

local STATE_TEXT = {
	active = "active",
	readonly = "read-only theme",
	bundle = "theme inside the REAPER app",
	["no-tool"] = "archive tool missing",
	["no-command-id"] = "cue actions not registered, run the installer",
}

local function state_text(state)
	if state == nil then
		return "unknown"
	end
	return STATE_TEXT[state] or tostring(state)
end

return {
	patch_text = patch_text,
	remove_text = remove_text,
	state_text = state_text,
	bundle_theme = bundle_theme,
	apply_theme = apply_theme,
	remove_theme = remove_theme,
}
