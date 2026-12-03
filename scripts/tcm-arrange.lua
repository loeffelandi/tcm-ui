-- Headless arrange helper. Lands existing markers once, hides the ruler marker lane,
-- offsets overlapping items, and follows item positions, cue lengths, fade-in handles,
-- and the cue hover.
-- No ImGui window.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
	source = source:sub(2)
end
source = source:gsub("\\", "/")
local root = dofile((source:match("^(.*)/") or ".") .. "/bootstrap.lua")
if not root then
	reaper.MB("TCM-UI module folder was not found.", "TCM-UI", 0)
	return
end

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

local function offset_overlapping_items()
	local command = command_named("Options: Offset overlapping media items vertically")
	if command and reaper.GetToggleCommandState(command) == 0 then
		reaper.Main_OnCommand(command, 0)
	end
end

local undo = require("undo")
if #host.list_markers() > 0 then
	local ok, err = undo.run(reaper, "TCM Show markers", function()
		return host.land_markers()
	end)
	if not ok then
		error(err, 0)
	end
end
hide_marker_lane()
offset_overlapping_items()

local function frame()
	host.follow_theme_buttons()
	host.follow_marker_positions()
	host.follow_cue_items()
	host.show_cue_hover()
	reaper.defer(frame)
end

reaper.defer(frame)
