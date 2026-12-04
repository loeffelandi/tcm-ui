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
local colors = require("cue_color")
local chrome = require("theme_chrome")
local theme = require("cue_window.theme")
local edit_color = colors.edit_color
local native_from_imgui = colors.native_from_imgui
local ctx = reaper.ImGui_CreateContext("TCM-Track-Color")
local ui = { reaper = reaper, ctx = ctx, chrome = chrome }
local font = reaper.ImGui_CreateFont("sans-serif")
if font then
	reaper.ImGui_Attach(ctx, font)
end
local color_open = false

local function end_color()
	if color_open then
		color_open = false
		reaper.Undo_EndBlock("TCM Color", -1)
	end
end

local function loop()
	local current = host.selected_track_color()
	local changed = false
	local visible, open = reaper.ImGui_Begin(ctx, "TCM Track color", true)
	if visible then
		theme.push(ui)
		if font then
			reaper.ImGui_PushFont(ctx, font, 16)
		end
		local flags = 0
		for _, name in ipairs({ "NoInputs", "NoSidePreview", "NoLabel", "NoOptions" }) do
			local flag = reaper["ImGui_ColorEditFlags_" .. name]
			if flag then
				flags = flags | flag()
			end
		end
		local changed, picked = reaper.ImGui_ColorPicker3(ctx, "##track", edit_color(current), flags)
		if changed and host.track_context() then
			if not color_open then
				reaper.Undo_BeginBlock()
				color_open = true
			end
			host.set_selected_track_color(native_from_imgui(picked))
		end
		if font then
			reaper.ImGui_PopFont(ctx)
		end
		theme.pop(ui)
	end
	reaper.ImGui_End(ctx)
	if color_open and not changed then
		end_color()
	end
	if not open then
		end_color()
	end
	if open then
		reaper.defer(loop)
	end
end

reaper.atexit(end_color)
reaper.defer(loop)
