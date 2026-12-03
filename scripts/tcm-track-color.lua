-- REAPER action. Sets the color of the selected track.
-- The folder track sets the executor color. A child sets that child's color.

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

if not reaper.ImGui_CreateContext then
	reaper.MB("ReaImGui is not installed.", "TCM-UI", 0)
	return
end

local host = require("reaper_host").new()
local undo = require("undo")
local colors = require("cue_color")
local edit_color = colors.edit_color
local native_from_imgui = colors.native_from_imgui
local ctx = reaper.ImGui_CreateContext("TCM-Track-Color")
local current = host.selected_track_color()

local function loop()
	local visible, open = reaper.ImGui_Begin(ctx, "TCM Track color", true)
	if visible then
		local flags = 0
		for _, name in ipairs({ "NoInputs", "NoSidePreview", "NoLabel", "NoOptions" }) do
			local flag = reaper["ImGui_ColorEditFlags_" .. name]
			if flag then
				flags = flags | flag()
			end
		end
		local changed, picked = reaper.ImGui_ColorPicker3(ctx, "##track", edit_color(current), flags)
		if changed and host.track_context() then
			local ok, err = undo.run(reaper, "TCM Color", function()
				return host.set_selected_track_color(native_from_imgui(picked))
			end)
			if not ok then
				error(err, 0)
			end
			current = host.selected_track_color()
		end
	end
	reaper.ImGui_End(ctx)
	if open then
		reaper.defer(loop)
	end
end

reaper.defer(loop)
