-- REAPER action. Creates one cue item on the selected track at the edit cursor.
-- Bind the key in the action list. This script does not open a window.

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

local host = require("reaper_host").new()
local undo = require("undo")
if host.track_context() then
	local ok, created = undo.run(reaper, "TCM New cue", function()
		return host.create_cue_at_cursor()
	end)
	if not ok then
		error(created, 0)
	elseif created == false and reaper.MB then
		reaper.MB("The marker write failed.", "TCM-UI", 0)
	end
end
