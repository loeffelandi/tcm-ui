-- Run by REAPER: checks marker ids, extstate, and that ReaImGui is present.
-- Writes /tmp/tcm-ui-smoke.txt and does not open the workspace.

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

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local root = root_dir()
if not root then
	note(false, "root")
else
	package.path = root .. "/src/?.lua;" .. package.path
	local session_mod = require("session")
	local tracks = require("marker_tracks")
	local host_mod = require("reaper_host")
	local host = host_mod.new()
	local app = session_mod.new(host)
	app:load()
	local color = reaper.ColorToNative(40, 90, 200) | 0x1000000
	note(app:add_track("Blinders", color, "blinders"), "add track")
	reaper.SetEditCurPos(1.5, false, false)
	local id = app:add_on_track("Blinders")
	note(id ~= nil and id >= 0, "marker id " .. tostring(id))
	note(app:edit(id, { command = "Go", cue_number = "1" }), "edit")
	local again = session_mod.new(host)
	again:load()
	note(tracks.track(again.model, "Blinders") ~= nil, "track reloaded")
	note(tracks.track_of(again.model, id) == "Blinders", "membership reloaded")
	local seen = false
	local index = 0
	while true do
		local retval, isrgn, _, _, name, marker_id = reaper.EnumProjectMarkers3(0, index)
		if retval == 0 then
			break
		end
		if not isrgn and marker_id == id then
			seen = name == "{blinders} <Go> 1"
			note(marker_id == id, "id unchanged")
			note(seen, "name " .. tostring(name))
		end
		index = index + 1
	end
	note(seen, "marker listed")
	note(reaper.ImGui_CreateContext ~= nil, "imgui create")
	note(reaper.ImGui_Begin ~= nil, "imgui begin")
	note(reaper.ImGui_SmallButton ~= nil, "imgui small button")
	note(reaper.ImGui_BeginTable ~= nil, "imgui table")
	note(reaper.ImGui_DrawList_AddRectFilled ~= nil, "imgui draw")
end

local out = assert(io.open("/tmp/tcm-ui-smoke.txt", "w"))
out:write(table.concat(lines, "\n"))
out:write("\n")
out:close()
