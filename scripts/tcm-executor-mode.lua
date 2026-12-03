-- REAPER action. Toggles the selected executor between status and bump.
-- A child track toggles its folder. The folder name stays.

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
reaper.Undo_BeginBlock()
host.toggle_executor_mode()
reaper.Undo_EndBlock("TCM Modus", -1)
