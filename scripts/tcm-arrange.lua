-- Headless arrange helper. Lands existing markers once, hides the ruler marker lane, and follows item positions.
-- No ImGui window.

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

local reaper_host = require("reaper_host")
local host = reaper_host.new()

local function command_named(wanted)
	if not reaper.CF_EnumerateActions then
		return nil
	end
	local index = 0
	while index < 20000 do
		local command, name = reaper.CF_EnumerateActions(0, index, "")
		if not command or command <= 0 then
			return nil
		end
		if name == wanted then
			return command
		end
		index = index + 1
	end
	return nil
end

local function hide_marker_lane()
	local command = command_named("Ruler: Show/hide all project markers")
	if command and reaper.GetToggleCommandState(command) == 1 then
		reaper.Main_OnCommand(command, 0)
	end
end

reaper.Undo_BeginBlock()
host.land_markers()
reaper.Undo_EndBlock("TCM Marker zeigen", -1)
hide_marker_lane()

local function frame()
	host.follow_marker_positions()
	reaper.defer(frame)
end

reaper.defer(frame)
