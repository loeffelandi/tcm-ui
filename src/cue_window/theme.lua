-- Theme colours, icons, and packed cue colours for the cue window.
-- The cache lives on ui. The module keeps no state of its own.

local function bag(ui)
	local stored = ui.theme_cache
	if not stored then
		stored = {
			roles = nil,
			styles = nil,
			probe = nil,
			read_at = 0,
			colors = {},
		}
		ui.theme_cache = stored
	end
	return stored
end

local function read_theme(ui)
	local api = ui.reaper
	local map = {}
	if not api.GetThemeColor or not api.ColorFromNative then
		return ui.chrome.colors(map)
	end
	for _, key in ipairs(ui.chrome.keys) do
		local native = api.GetThemeColor(key, 0)
		if type(native) == "number" and native ~= -1 then
			local red, green, blue = api.ColorFromNative(native)
			if red ~= nil then
				map[key] = { red, green, blue }
			end
		end
	end
	return ui.chrome.colors(map)
end

local function refresh(ui)
	local api = ui.reaper
	local stored = bag(ui)
	local now = api.time_precise and api.time_precise() or 0
	local probe = nil
	local key = ui.chrome.keys and ui.chrome.keys[1]
	if key and api.GetThemeColor then
		probe = api.GetThemeColor(key, 0)
	end
	if stored.roles and probe == stored.probe and (now - stored.read_at) < 2 then
		return
	end
	stored.probe = probe
	stored.read_at = now
	stored.roles = read_theme(ui)
	stored.styles = ui.chrome.style(stored.roles)
	stored.colors = {}
end

local function push(ui)
	refresh(ui)
	local stored = bag(ui)
	ui.roles = stored.roles
	local api = ui.reaper
	local count = 0
	for _, row in ipairs(stored.styles or {}) do
		if api[row[1]] then
			api.ImGui_PushStyleColor(ui.ctx, api[row[1]](), row[2])
			count = count + 1
		end
	end
	ui.theme_count = count
	return count
end

local function pop(ui)
	local count = ui.theme_count or 0
	if count > 0 then
		pcall(function()
			ui.reaper.ImGui_PopStyleColor(ui.ctx, count)
		end)
		ui.theme_count = 0
	end
end

local function icon_idle(ui)
	return ui.roles.text or 0xFFFFFFFF
end

local function icon_armed(ui)
	return ui.roles.selection_text or icon_idle(ui)
end

local function paint_icon(ui, kind, x, y, color)
	local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
	local function line(x1, y1, x2, y2)
		ui.reaper.ImGui_DrawList_AddLine(draw, x1, y1, x2, y2, color, 1.4)
	end
	if kind == "search" then
		ui.reaper.ImGui_DrawList_AddCircle(draw, x + 5, y + 5, 3, color, 12, 1.4)
		line(x + 7.2, y + 7.2, x + 11, y + 11)
	elseif kind == "filter" then
		line(x + 1, y + 2, x + 11, y + 2)
		line(x + 2, y + 2, x + 6, y + 7)
		line(x + 10, y + 2, x + 6, y + 7)
		line(x + 6, y + 7, x + 6, y + 11)
	elseif kind == "list" then
		line(x + 1, y + 2, x + 11, y + 2)
		line(x + 1, y + 6, x + 11, y + 6)
		line(x + 1, y + 10, x + 11, y + 10)
	elseif kind == "columns" then
		ui.reaper.ImGui_DrawList_AddRect(draw, x + 1, y + 1, x + 5, y + 11, color, 0, 0, 1.4)
		ui.reaper.ImGui_DrawList_AddRect(draw, x + 7, y + 1, x + 11, y + 11, color, 0, 0, 1.4)
	elseif kind == "tabs" then
		ui.reaper.ImGui_DrawList_AddRect(draw, x + 1, y + 4, x + 11, y + 11, color, 0, 0, 1.4)
		line(x + 1, y + 4, x + 5, y + 1)
		line(x + 5, y + 1, x + 8, y + 4)
	elseif kind == "jump" then
		if ui.reaper.ImGui_DrawList_AddTriangleFilled then
			ui.reaper.ImGui_DrawList_AddTriangleFilled(draw, x + 1, y + 1, x + 1, y + 11, x + 8, y + 6, color)
		else
			line(x + 1, y + 1, x + 8, y + 6)
			line(x + 8, y + 6, x + 1, y + 11)
			line(x + 1, y + 11, x + 1, y + 1)
		end
		if ui.reaper.ImGui_DrawList_AddRectFilled then
			ui.reaper.ImGui_DrawList_AddRectFilled(draw, x + 9, y + 1, x + 11, y + 11, color)
		end
	elseif kind == "live" then
		ui.reaper.ImGui_DrawList_AddCircle(draw, x + 6, y + 6, 3.5, color, 12, 1.4)
	elseif kind == "chase" then
		line(x + 1, y + 3, x + 5, y + 6)
		line(x + 5, y + 6, x + 1, y + 9)
		line(x + 6, y + 3, x + 10, y + 6)
		line(x + 10, y + 6, x + 6, y + 9)
	elseif kind == "select" then
		line(x + 2, y + 6, x + 5, y + 10)
		line(x + 5, y + 10, x + 11, y + 2)
	elseif kind == "clear" then
		line(x + 2, y + 2, x + 10, y + 10)
		line(x + 10, y + 2, x + 2, y + 10)
	elseif kind == "rename" then
		line(x + 2, y + 10, x + 9, y + 3)
		line(x + 8, y + 2, x + 11, y + 5)
		line(x + 2, y + 10, x + 4, y + 10)
	elseif kind == "warn" then
		line(x + 6, y + 1, x + 1, y + 11)
		line(x + 6, y + 1, x + 11, y + 11)
		line(x + 1, y + 11, x + 11, y + 11)
		line(x + 6, y + 4, x + 6, y + 7)
		line(x + 6, y + 9, x + 6, y + 10)
	elseif kind == "export" then
		line(x + 1, y + 7, x + 1, y + 11)
		line(x + 1, y + 11, x + 11, y + 11)
		line(x + 11, y + 11, x + 11, y + 7)
		line(x + 6, y + 1, x + 6, y + 8)
		line(x + 3, y + 4, x + 6, y + 1)
		line(x + 9, y + 4, x + 6, y + 1)
	elseif kind == "gear" then
		ui.reaper.ImGui_DrawList_AddCircle(draw, x + 6, y + 6, 2.4, color, 12, 1.4)
		line(x + 6, y + 1, x + 6, y + 3)
		line(x + 6, y + 9, x + 6, y + 11)
		line(x + 1, y + 6, x + 3, y + 6)
		line(x + 9, y + 6, x + 11, y + 6)
		line(x + 2.4, y + 2.4, x + 3.8, y + 3.8)
		line(x + 8.2, y + 8.2, x + 9.6, y + 9.6)
		line(x + 9.6, y + 2.4, x + 8.2, y + 3.8)
		line(x + 3.8, y + 8.2, x + 2.4, y + 9.6)
	end
end

local function icon_beside(ui, kind, hover)
	local x, y = ui.reaper.ImGui_GetCursorScreenPos(ui.ctx)
	ui.reaper.ImGui_Dummy(ui.ctx, 14, 14)
	paint_icon(ui, kind, x + 1, y + 1, icon_idle(ui))
	if hover then
		ui.reaper.ImGui_SetItemTooltip(ui.ctx, hover)
	end
	ui.reaper.ImGui_SameLine(ui.ctx)
end

local function icon_button(ui, label, kind, armed, inline, icon_only, token, tint)
	local armed_colors = 0
	if armed and ui.roles.selection and ui.reaper.ImGui_Col_Button then
		ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_Button(), ui.roles.selection)
		armed_colors = armed_colors + 1
	end
	if armed and ui.roles.selection_text and ui.reaper.ImGui_Col_Text then
		ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper.ImGui_Col_Text(), ui.roles.selection_text)
		armed_colors = armed_colors + 1
	end
	local pressed
	local text_w, text_h = 0, 0
	local icon_w, gap, pad = 12, 6, 8
	local button_id = "##" .. label .. (token or "")
	if icon_only then
		pressed = ui.reaper.ImGui_Button(ui.ctx, button_id, 22, 22)
	else
		text_w, text_h = ui.reaper.ImGui_CalcTextSize(ui.ctx, label)
		local height = ui.reaper.ImGui_GetFrameHeight(ui.ctx)
		pressed = ui.reaper.ImGui_Button(ui.ctx, button_id, pad + icon_w + gap + text_w + pad, height)
	end
	local min_x, min_y = ui.reaper.ImGui_GetItemRectMin(ui.ctx)
	local max_x, max_y = ui.reaper.ImGui_GetItemRectMax(ui.ctx)
	local color = tint or (armed and icon_armed(ui) or icon_idle(ui))
	local icon_y = min_y + (max_y - min_y - 12) / 2
	if kind == "help" and ui.reaper.ImGui_CalcTextSize then
		local mark_w, mark_h = ui.reaper.ImGui_CalcTextSize(ui.ctx, "?")
		local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
		ui.reaper.ImGui_DrawList_AddText(draw, min_x + (max_x - min_x - mark_w) / 2, min_y + (max_y - min_y - mark_h) / 2, color, "?")
		ui.reaper.ImGui_SetItemTooltip(ui.ctx, label)
	elseif icon_only then
		paint_icon(ui, kind, min_x + (max_x - min_x - icon_w) / 2, icon_y, color)
		ui.reaper.ImGui_SetItemTooltip(ui.ctx, label)
	else
		paint_icon(ui, kind, min_x + pad, icon_y, color)
		local draw = ui.reaper.ImGui_GetWindowDrawList(ui.ctx)
		ui.reaper.ImGui_DrawList_AddText(draw, min_x + pad + icon_w + gap, min_y + (max_y - min_y - text_h) / 2, color, label)
	end
	if armed_colors > 0 then
		ui.reaper.ImGui_PopStyleColor(ui.ctx, armed_colors)
	end
	if inline ~= false then
		ui.reaper.ImGui_SameLine(ui.ctx)
	end
	return pressed
end


local function color(ui, native)
	if not native or native == 0 then
		return ui.roles.well or 0x000000FF
	end
	local cached = bag(ui).colors[native]
	if cached then
		return cached
	end
	local value = native
	if value < 0 then
		value = value + 4294967296
	end
	local red, green, blue = ui.reaper.ColorFromNative(value)
	local packed = ((red * 256 + green) * 256 + blue) * 256 + 255
	bag(ui).colors[native] = packed
	return packed
end

local function picker_flags(ui, extra)
	local flags = 0
	local names = { "NoInputs", "NoSidePreview", "NoOptions" }
	for _, name in ipairs(extra or {}) do
		names[#names + 1] = name
	end
	for _, name in ipairs(names) do
		local flag = ui.reaper["ImGui_ColorEditFlags_" .. name]
		if flag then
			flags = flags | flag()
		end
	end
	return flags
end

local function ink(ui, native)
	local value = native or 0
	if value < 0 then
		value = value + 4294967296
	end
	local red, green, blue = ui.reaper.ColorFromNative(value)
	local luma = 0.2126 * red + 0.7152 * green + 0.0722 * blue
	if luma > 150 then
		return 0x111111FF
	end
	return 0xFFFFFFFF
end

local TAB_COLORS = {
	"ImGui_Col_Tab",
	"ImGui_Col_TabHovered",
	"ImGui_Col_TabSelected",
	"ImGui_Col_TabDimmed",
	"ImGui_Col_TabDimmedSelected",
	"ImGui_Col_TabActive",
	"ImGui_Col_TabUnfocused",
	"ImGui_Col_TabUnfocusedActive",
}

local function tab(ui, native)
	if not native or native == 0 then
		return 0
	end
	local packed = color(ui, native)
	local count = 0
	for _, name in ipairs(TAB_COLORS) do
		if ui.reaper[name] then
			ui.reaper.ImGui_PushStyleColor(ui.ctx, ui.reaper[name](), packed)
			count = count + 1
		end
	end
	return count
end


return {
	push = push,
	pop = pop,
	icon_button = icon_button,
	icon_beside = icon_beside,
	paint_icon = paint_icon,
	icon_idle = icon_idle,
	color = color,
	ink = ink,
	tab = tab,
	picker_flags = picker_flags,
}
