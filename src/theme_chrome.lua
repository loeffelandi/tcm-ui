-- Window colors from the loaded theme's color keys.
-- A missing key is omitted. Hover and pressed states shift the role they come from.

local KEYS = {
	"genlist_bg",
	"col_main_bg",
	"genlist_fg",
	"col_main_text",
	"col_tl_fg2",
	"col_main_editbk",
	"docker_unselface",
	"genlist_grid",
	"genlist_selbg",
	"genlist_selfg",
	"playcursor_color",
}

local SHIFT = 24

local function channel(value)
	if value < 0 then
		return 0
	end
	if value > 255 then
		return 255
	end
	return value
end

local function rgb_of(value)
	if type(value) ~= "table" then
		return nil
	end
	local red, green, blue = value[1], value[2], value[3]
	if type(red) ~= "number" or type(green) ~= "number" or type(blue) ~= "number" then
		return nil
	end
	return { channel(red), channel(green), channel(blue) }
end

local function first(map, names)
	for _, name in ipairs(names) do
		local rgb = rgb_of(map[name])
		if rgb then
			return rgb
		end
	end
end

local function shift(rgb, delta)
	if not rgb then
		return nil
	end
	return {
		channel(rgb[1] + delta),
		channel(rgb[2] + delta),
		channel(rgb[3] + delta),
	}
end

local function pack(rgb, alpha)
	if not rgb then
		return nil
	end
	return ((rgb[1] * 256 + rgb[2]) * 256 + rgb[3]) * 256 + (alpha or 255)
end

local function luma(rgb)
	return 0.2126 * rgb[1] + 0.7152 * rgb[2] + 0.0722 * rgb[3]
end

local function playhead_color(play, selection)
	local function same(left, right)
		return left and right and left[1] == right[1] and left[2] == right[2] and left[3] == right[3]
	end
	if play and not same(play, selection) then
		return play
	end
	if play then
		return shift(play, 72)
	end
	if selection then
		return shift(selection, 72)
	end
end

local function contrast(fill, candidates)
	if not fill then
		return nil
	end
	local best, best_gap
	for _, rgb in ipairs(candidates) do
		if rgb then
			local gap = math.abs(luma(fill) - luma(rgb))
			if not best or gap > best_gap then
				best = rgb
				best_gap = gap
			end
		end
	end
	return best
end

local SLOTS = {
	{ "ImGui_Col_WindowBg", "background" },
	{ "ImGui_Col_ChildBg", "background" },
	{ "ImGui_Col_Text", "text" },
	{ "ImGui_Col_TextDisabled", "muted" },
	{ "ImGui_Col_FrameBg", "well" },
	{ "ImGui_Col_Button", "button" },
	{ "ImGui_Col_ButtonHovered", "button_hovered" },
	{ "ImGui_Col_ButtonActive", "button_active" },
	{ "ImGui_Col_Header", "marked" },
	{ "ImGui_Col_HeaderHovered", "marked_hovered" },
	{ "ImGui_Col_TableHeaderBg", "button" },
	{ "ImGui_Col_TableBorderStrong", "border" },
	{ "ImGui_Col_TableBorderLight", "border" },
	{ "ImGui_Col_Border", "border" },
	{ "ImGui_Col_PopupBg", "background" },
	{ "ImGui_Col_CheckMark", "selection" },
	{ "ImGui_Col_FrameBgHovered", "well_hovered" },
	{ "ImGui_Col_FrameBgActive", "well_active" },
	{ "ImGui_Col_Tab", "button" },
	{ "ImGui_Col_TabHovered", "button_hovered" },
	{ "ImGui_Col_TabSelected", "selection" },
	{ "ImGui_Col_NavHighlight", "selection" },
	{ "ImGui_Col_TitleBg", "background" },
	{ "ImGui_Col_TitleBgActive", "button" },
	{ "ImGui_Col_Separator", "border" },
	{ "ImGui_Col_ScrollbarGrab", "border" },
	{ "ImGui_Col_ScrollbarGrabHovered", "border_hovered" },
	{ "ImGui_Col_ScrollbarGrabActive", "border_active" },
}

local function colors(map)
	map = map or {}
	local list_bg = first(map, { "genlist_bg", "col_main_bg" })
	local text = first(map, { "genlist_fg", "col_main_text" })
	local muted = rgb_of(map.col_tl_fg2)
	local well = rgb_of(map.col_main_editbk)
	local button = rgb_of(map.docker_unselface)
	local border = rgb_of(map.genlist_grid)
	local selection = rgb_of(map.genlist_selbg)
	local selection_text = rgb_of(map.genlist_selfg)
	local play = rgb_of(map.playcursor_color)
	return {
		background = pack(list_bg),
		text = pack(text),
		muted = pack(muted),
		well = pack(well),
		button = pack(button),
		button_hovered = pack(shift(button, SHIFT)),
		button_active = pack(shift(button, -SHIFT)),
		border = pack(border),
		border_hovered = pack(shift(border, SHIFT)),
		border_active = pack(shift(border, -SHIFT)),
		selection = pack(selection),
		selection_text = pack(selection_text),
		marked = pack(selection, 0x66),
		marked_hovered = pack(selection, 0x99),
		playhead = pack(playhead_color(play, selection), 0xE6),
		play = pack(play),
		on_play = pack(contrast(play, { text, selection_text })),
		well_hovered = pack(shift(well, SHIFT)),
		well_active = pack(shift(well, -SHIFT)),
	}
end

local function style(roles)
	local rows = {}
	for _, slot in ipairs(SLOTS) do
		local color = roles[slot[2]]
		if color then
			rows[#rows + 1] = { slot[1], color }
		end
	end
	return rows
end

return {
	keys = KEYS,
	colors = colors,
	style = style,
}
