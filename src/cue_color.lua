-- The color a cue shows: its own color, or the executor color when it has none.
-- Host values are REAPER native colors. A stored custom color sets the flag bit.

local function native_color(value)
	local color = math.floor(tonumber(value) or 0)
	if color < 0 then
		color = color + 4294967296
	end
	return color
end

local function custom_color(value)
	local color = native_color(value)
	if color < 16777216 then
		return 0
	end
	return color
end

local function store_color(color)
	color = native_color(color)
	if color == 0 then
		return 0
	end
	local rgb = color % 16777216
	if rgb == 0 then
		return 16777216
	end
	if color < 16777216 then
		return color + 16777216
	end
	return color
end

local function shown(cue_color, executor_color)
	if type(cue_color) == "number" and cue_color ~= 0 then
		return cue_color
	end
	if type(executor_color) ~= "number" then
		return 0
	end
	return executor_color
end

-- The picker value is 0xRRGGBB. REAPER stores the native color with the custom-color flag.
local function edit_color(native)
	if not native or native == 0 then
		return 0
	end
	local color = native
	if color < 0 then
		color = color + 4294967296
	end
	local red, green, blue = reaper.ColorFromNative(color)
	return (red * 256 + green) * 256 + blue
end

local function native_from_imgui(color)
	local red = math.floor(color / 65536) % 256
	local green = math.floor(color / 256) % 256
	local blue = math.floor(color) % 256
	local native = math.floor(reaper.ColorToNative(red, green, blue))
	if native < 0 then
		native = native + 4294967296
	end
	if native < 16777216 then
		native = native + 16777216
	end
	return native
end

return {
	shown = shown,
	edit_color = edit_color,
	native_from_imgui = native_from_imgui,
	native_color = native_color,
	custom_color = custom_color,
	store_color = store_color,
}
