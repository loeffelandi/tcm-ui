-- REAPER action. Creates one cue item on the selected track at the edit cursor.
-- Bind the key in the action list. This script does not open a window.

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

local host = require("reaper_host").new()
reaper.Undo_BeginBlock()
host.create_cue_at_cursor()
reaper.Undo_EndBlock("TCM Event anlegen", -1)
