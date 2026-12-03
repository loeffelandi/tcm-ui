-- REAPER action. Sets the executor color of the selected track.
-- A track inside a folder sets that folder. The folder track sets itself.

local function root_dir()
	local source = debug.getinfo(1, "S").source
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	source = source:gsub("\\", "/")
	local dir = source:match("^(.*)/") or "."
	for _ = 1, 8 do
		local candidate = dir .. "/src/script_root.lua"
		local probe = io.open(candidate, "r")
		if probe then
			probe:close()
			return dofile(candidate)
		end
		local parent = dir:match("^(.*)/[^/]+$")
		if not parent or parent == "" then
			if dir == "." then
				break
			end
			dir = "."
		else
			dir = parent
		end
	end
	return nil
end

local root = root_dir()
if not root then
	reaper.MB("TCM-UI module folder was not found.", "TCM-UI", 0)
	return
end
package.path = root .. "/src/?.lua;" .. package.path

if not reaper.ImGui_CreateContext then
	reaper.MB("ReaImGui is not installed.", "TCM-UI", 0)
	return
end

local host = require("reaper_host").new()
local ctx = reaper.ImGui_CreateContext("TCM-Track-Color")
local current = host.selected_track_color()

-- ColorEdit3 is 0xXXRRGGBB.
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

local function loop()
	local visible, open = reaper.ImGui_Begin(ctx, "TCM Track color", true)
	if visible then
		local changed, picked = reaper.ImGui_ColorEdit3(ctx, "Track", edit_color(current))
		if changed then
			reaper.Undo_BeginBlock()
			host.set_selected_track_color(native_from_imgui(picked))
			reaper.Undo_EndBlock("TCM Color", -1)
			current = host.selected_track_color()
		end
	end
	reaper.ImGui_End(ctx)
	if open then
		reaper.defer(loop)
	end
end

reaper.defer(loop)
