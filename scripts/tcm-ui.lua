-- TCM-UI workspace. Run this from REAPER.
-- The defer loop matches Ultraschall's window loop: draw, then schedule the next frame.

local function root_dir()
	local source = debug.getinfo(1, "S").source
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	local dir = source:match("^(.*)/") or "."
	for _ = 1, 8 do
		local probe = io.open(dir .. "/src/session.lua", "r")
		if probe then
			probe:close()
			return dir
		end
		local parent = dir:match("^(.*)/[^/]+$")
		if not parent then
			break
		end
		dir = parent
	end
	return nil
end

local root = root_dir()
if not root then
	reaper.MB("TCM-UI module folder was not found.", "TCM-UI", 0)
	return
end
package.path = root .. "/src/?.lua;" .. package.path

local session_mod = require("session")
local reaper_host = require("reaper_host")
local palette = require("sustain_palette")
local color_well = palette.imgui(palette.well)
local color_text = palette.imgui(palette.text)
local color_muted = palette.imgui(palette.muted)
local color_accent = palette.imgui(palette.accent)
local color_line = palette.imgui(palette.alternate)

if not reaper.ImGui_CreateContext then
	reaper.MB("ReaImGui is not installed.", "TCM-UI", 0)
	return
end

local PALETTE = {
	{ 220, 72, 72 },
	{ 72, 132, 220 },
	{ 72, 180, 110 },
	{ 230, 170, 60 },
	{ 170, 90, 210 },
	{ 80, 190, 190 },
}

local function native_color(rgb)
	return reaper.ColorToNative(rgb[1], rgb[2], rgb[3]) | 0x1000000
end

local function rgba(color)
	if not color or color == 0 then
		return color_muted
	end
	if color > 255 and reaper.ColorFromNative then
		local r, g, b = reaper.ColorFromNative(color & 0xFFFFFF)
		if r then
			return ((r * 256 + g) * 256 + b) * 256 + 255
		end
	end
	local plain = {
		[1] = 0x3DDC97FF,
		[2] = 0x4C8DFFFF,
		[3] = 0xE05A5AFF,
		[8] = 0xE0B050FF,
	}
	return plain[color] or 0xE05A5AFF
end

local host = reaper_host.new()
local app = session_mod.new(host)
app:load()

local ctx = reaper.ImGui_CreateContext("TCM-UI")
local readout_font = reaper.ImGui_CreateFont(root .. "/themes/Sustain/DMSans-Regular.ttf")
reaper.ImGui_Attach(ctx, readout_font)

local theme_colors = {
	{ "ImGui_Col_WindowBg", palette.imgui(palette.background) },
	{ "ImGui_Col_ChildBg", palette.imgui(palette.raised) },
	{ "ImGui_Col_Text", color_text },
	{ "ImGui_Col_TextDisabled", color_muted },
	{ "ImGui_Col_FrameBg", color_well },
	{ "ImGui_Col_Button", palette.imgui(palette.raised) },
	{ "ImGui_Col_ButtonHovered", palette.imgui(palette.alternate) },
	{ "ImGui_Col_ButtonActive", palette.imgui(palette.dim) },
	{ "ImGui_Col_Header", (color_accent & ~0xFF) | 0x66 },
	{ "ImGui_Col_HeaderHovered", (palette.imgui(palette.hover) & ~0xFF) | 0x99 },
	{ "ImGui_Col_Border", color_line },
	{ "ImGui_Col_CheckMark", color_accent },
	{ "ImGui_Col_FrameBgHovered", palette.imgui(palette.alternate) },
	{ "ImGui_Col_FrameBgActive", palette.imgui(palette.dim) },
	{ "ImGui_Col_Tab", palette.imgui(palette.raised) },
	{ "ImGui_Col_TabHovered", palette.imgui(palette.alternate) },
	{ "ImGui_Col_TabSelected", color_accent },
	{ "ImGui_Col_NavHighlight", color_accent },
	{ "ImGui_Col_TitleBg", palette.imgui(palette.background) },
	{ "ImGui_Col_TitleBgActive", palette.imgui(palette.raised) },
	{ "ImGui_Col_Separator", color_line },
	{ "ImGui_Col_ScrollbarGrab", palette.imgui(palette.alternate) },
	{ "ImGui_Col_ScrollbarGrabHovered", palette.imgui(palette.hover) },
	{ "ImGui_Col_ScrollbarGrabActive", palette.imgui(palette.dim) },
}

local function push_theme()
	local count = 0
	for _, row in ipairs(theme_colors) do
		if reaper[row[1]] then
			reaper.ImGui_PushStyleColor(ctx, reaper[row[1]](), row[2])
			count = count + 1
		end
	end
	return count
end
local track_name = ""
local track_executor = ""
local armed_track = nil
local palette_at = 1
local cue_number, cue_name, cue_fade, cue_delay, cue_command = "", "", "", "", ""
local shown_id = nil
local notice = ""

local function sync_fields(marker_id)
	if marker_id == shown_id then
		return
	end
	shown_id = marker_id
	local marker = marker_id and app.markers[marker_id]
	if not marker then
		cue_number, cue_name, cue_fade, cue_delay, cue_command = "", "", "", "", ""
		return
	end
	local fields = marker.fields
	cue_number = fields.cue_number
	cue_name = fields.cue_name
	cue_fade = fields.fade
	cue_delay = fields.delay
	cue_command = fields.command
end

local function draw_lane_peaks(draw_list, view, lane, x1, top, bottom, span)
	local peaks = lane.peaks
	local program = view.program
	if not peaks or not program or program.length <= 0 or #peaks == 0 then
		return
	end
	local mid = (top + bottom) / 2
	local room = (bottom - top) * 0.46
	for i, peak in ipairs(peaks) do
		local time = program.position + ((i - 0.5) / #peaks) * program.length
		local fraction = (time - view.view_start) / view.view_len
		if fraction >= 0 and fraction <= 1 then
			local height = math.max(1, math.min(1, peak) * room)
			local x = x1 + fraction * span
			reaper.ImGui_DrawList_AddLine(draw_list, x, mid - height, x, mid + height, color_text)
		end
	end
end

local function draw_timeline(view)
	local lanes = view.lanes or {}
	local bands = math.max(#lanes, 1)
	local _, avail_h = reaper.ImGui_GetContentRegionAvail(ctx)
	local editor_h = view.selected and 148 or 0
	local view_h = math.max(180, (avail_h or 400) - editor_h)
	local lane_h = math.max(96, view_h / bands)
	local content_h = lane_h * bands
	if not reaper.ImGui_BeginChild(ctx, "timeline", 0, view_h) then
		return
	end
	local width = reaper.ImGui_GetContentRegionAvail(ctx)
	reaper.ImGui_InvisibleButton(ctx, "timeline-hit", width, content_h)
	local x1, y1 = reaper.ImGui_GetItemRectMin(ctx)
	local x2, y2 = reaper.ImGui_GetItemRectMax(ctx)
	local draw_list = reaper.ImGui_GetWindowDrawList(ctx)
	reaper.ImGui_DrawList_AddRectFilled(draw_list, x1, y1, x2, y2, color_well)
	local gutter = 88
	local wave_x = x1 + gutter
	local span = math.max(x2 - wave_x, 1)
	local band = lane_h
	for index, lane in ipairs(lanes) do
		local top = y1 + (index - 1) * band
		local bottom = top + band
		reaper.ImGui_DrawList_AddLine(draw_list, x1, bottom, x2, bottom, color_line)
		reaper.ImGui_DrawList_AddLine(draw_list, wave_x, top, wave_x, bottom, color_line)
		draw_lane_peaks(draw_list, view, lane, wave_x, top, bottom, span)
		local label = lane.neutral and "Ohne Spur" or lane.name
		local label_color = lane.neutral and color_muted or rgba(lane.color)
		reaper.ImGui_DrawList_AddText(draw_list, x1 + 8, top + 8, label_color, label)
		local last_label = wave_x
		for _, flag in ipairs(lane.flags) do
			local x = wave_x + flag.fraction * span
			local color = flag.neutral and color_muted or rgba(flag.color)
			reaper.ImGui_DrawList_AddTriangleFilled(draw_list, x - 6, top + 6, x + 6, top + 6, x, top + 18, color)
			reaper.ImGui_DrawList_AddLine(draw_list, x, top, x, bottom, color, flag.selected and 2 or 1)
			local name = flag.label or ""
			if name ~= "" and x + 10 >= last_label then
				reaper.ImGui_DrawList_AddText(draw_list, x + 8, top + 4, color, name)
				last_label = x + 8 + (#name * 7)
			end
		end
	end
	local play_x = wave_x + math.max(0, math.min(1, view.play_fraction)) * span
	reaper.ImGui_DrawList_AddLine(draw_list, play_x, y1, play_x, y2, color_accent, 2)
	if reaper.ImGui_IsItemClicked(ctx) then
		local mouse_x, mouse_y = reaper.ImGui_GetMousePos(ctx)
		local fraction = (mouse_x - wave_x) / span
		local lane_index = math.floor((mouse_y - y1) / band) + 1
		local lane = lanes[lane_index]
		local pool = lane and lane.flags or view.flags
		local best, best_distance
		for _, flag in ipairs(pool) do
			local distance = math.abs(flag.fraction - fraction)
			if not best or distance < best_distance then
				best = flag
				best_distance = distance
			end
		end
		if best and best_distance < 0.03 then
			app:activate(best.id)
		end
	end
	reaper.ImGui_EndChild(ctx)
end

local guarded

local function loop()
	local theme_count = push_theme()
	reaper.ImGui_SetNextWindowSize(ctx, 1180, 720, reaper.ImGui_Cond_FirstUseEver())
	reaper.ImGui_SetNextWindowSizeConstraints(ctx, 960, 560, 4000, 4000)
	local visible, open = reaper.ImGui_Begin(ctx, "TCM-UI", true)
	if visible then
		reaper.ImGui_PushFont(ctx, readout_font, 16)
		local view = app:view()
		sync_fields(view.selected)
		reaper.ImGui_PushFont(ctx, readout_font, 29)
		reaper.ImGui_Text(ctx, view.readout)
		reaper.ImGui_PopFont(ctx)
		reaper.ImGui_TextDisabled(ctx, "grandMA2: use_marker_color_as_track_id auf No lassen.")
		if notice ~= "" then
			reaper.ImGui_Text(ctx, notice)
		end

		if reaper.ImGui_BeginChild(ctx, "tracks", 240, 0) then
		reaper.ImGui_Text(ctx, "Spuren")
		_, track_name = reaper.ImGui_InputText(ctx, "Name", track_name)
		_, track_executor = reaper.ImGui_InputText(ctx, "Executor", track_executor)
		if reaper.ImGui_Button(ctx, "Spur anlegen") then
			local color = native_color(PALETTE[palette_at])
			if app:add_track(track_name, color, track_executor) then
				palette_at = palette_at % #PALETTE + 1
				track_name = ""
				track_executor = ""
				notice = ""
			else
				notice = "Spurname fehlt oder ist schon vergeben."
			end
		end
		reaper.ImGui_Separator(ctx)
		for _, row in ipairs(view.tracks) do
			local swatch = row.hidden and color_muted or rgba(row.color)
			local draw_list = reaper.ImGui_GetWindowDrawList(ctx)
			local x, y = reaper.ImGui_GetCursorScreenPos(ctx)
			reaper.ImGui_DrawList_AddRectFilled(draw_list, x, y + 4, x + 12, y + 16, swatch)
			reaper.ImGui_Dummy(ctx, 16, 1)
			reaper.ImGui_SameLine(ctx)
			local label = row.hidden and (row.title .. "  (versteckt)") or row.title
			if reaper.ImGui_Selectable(ctx, label, armed_track == row.name) then
				armed_track = row.name
			end
			reaper.ImGui_SameLine(ctx)
			if reaper.ImGui_SmallButton(ctx, "aus##" .. row.name) then
				app:hide(row.name, not row.hidden)
			end
			if row.secondary ~= "" then
				reaper.ImGui_TextDisabled(ctx, row.secondary)
			end
		end
		reaper.ImGui_EndChild(ctx)
		end

		reaper.ImGui_SameLine(ctx)
		if reaper.ImGui_BeginChild(ctx, "center", 0, 0) then
		for _, chip in ipairs(view.chips) do
			if reaper.ImGui_Button(ctx, chip.name) then
				app:hide(chip.name, not chip.hidden)
			end
			reaper.ImGui_SameLine(ctx)
		end
		if #view.chips > 0 then
			reaper.ImGui_NewLine(ctx)
		end
		if reaper.ImGui_Button(ctx, "Marker setzen") and view.tracks[1] then
			local target = armed_track
			if not target then
				for _, row in ipairs(view.tracks) do
					if not row.hidden then
						target = row.name
						break
					end
				end
			end
			if target then
				app:add_on_track(target)
			end
		end
		reaper.ImGui_SameLine(ctx)
		if reaper.ImGui_Button(ctx, "Guide setzen") then
			if not app:set_guide() then
				notice = "Kein Audio-Item ausgewählt."
			end
		end
		reaper.ImGui_SameLine(ctx)
		if reaper.ImGui_Button(ctx, "Guide löschen") then
			app:clear_guide()
		end
		reaper.ImGui_SameLine(ctx)
		if reaper.ImGui_Button(ctx, "Executor anlegen") then
			local name = track_name
			if name == "" then
				name = "Main"
			end
			local exists = false
			for index = 0, reaper.CountTracks(0) - 1 do
				local row = host.track_row(index)
				if row and row.depth == 1 and row.name == name then
					exists = true
				end
			end
			if exists then
				notice = "Den Executor gibt es schon."
			else
				reaper.Undo_BeginBlock()
				host.add_executor_folder(name, { "Drums", "Other" })
				reaper.Undo_EndBlock("TCM Executor anlegen", -1)
				notice = name .. " mit Drums und Other angelegt."
			end
		end
		reaper.ImGui_SameLine(ctx)
		if reaper.ImGui_Button(ctx, "Marker schreiben") then
			reaper.Undo_BeginBlock()
			host.sync_executors()
			reaper.Undo_EndBlock("TCM Marker schreiben", -1)
			notice = "Marker aus den Executor-Spuren geschrieben."
		end
		draw_timeline(view)
		if view.selected then
			reaper.ImGui_Separator(ctx)
			reaper.ImGui_SetNextItemWidth(ctx, 160)
			_, cue_number = reaper.ImGui_InputText(ctx, "Cue-Nummer", cue_number)
			reaper.ImGui_SetNextItemWidth(ctx, 160)
			_, cue_name = reaper.ImGui_InputText(ctx, "Cue-Name", cue_name)
			reaper.ImGui_SetNextItemWidth(ctx, 160)
			_, cue_fade = reaper.ImGui_InputText(ctx, "Fade", cue_fade)
			reaper.ImGui_SetNextItemWidth(ctx, 160)
			_, cue_delay = reaper.ImGui_InputText(ctx, "Delay", cue_delay)
			reaper.ImGui_SetNextItemWidth(ctx, 160)
			_, cue_command = reaper.ImGui_InputText(ctx, "Befehl", cue_command)
			if reaper.ImGui_Button(ctx, "Übernehmen") then
				local ok = app:edit(view.selected, {
					cue_number = cue_number,
					cue_name = cue_name,
					fade = cue_fade,
					delay = cue_delay,
					command = cue_command,
				})
				if ok then
					notice = ""
					shown_id = nil
				else
					notice = "Der Marker bleibt unverändert."
				end
			end
		end
		reaper.ImGui_EndChild(ctx)
		end
		reaper.ImGui_PopFont(ctx)
		reaper.ImGui_End(ctx)
	end
	reaper.ImGui_PopStyleColor(ctx, theme_count)
	if open then
		reaper.defer(guarded)
	else
		if reaper.ImGui_DestroyContext then
			reaper.ImGui_DestroyContext(ctx)
		end
	end
end

function guarded()
	local ok, err = xpcall(loop, debug.traceback)
	if not ok then
		local file = io.open("/tmp/tcm-ui-err.txt", "w")
		if file then
			file:write(tostring(err))
			file:close()
		end
	end
end

reaper.defer(guarded)
