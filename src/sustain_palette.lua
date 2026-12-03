-- Colors taken from the Sustain site, plus the record red.

local palette = {
	background = "#0A0A0A",
	raised = "#1A1A1A",
	alternate = "#2A2A2A",
	well = "#111111",
	text = "#F5F5F0",
	muted = "#888888",
	accent = "#6CBB89",
	hover = "#7DD49B",
	dim = "#4A9A6A",
	record = "#C4453C",
}

-- Ordinary meter scale. Not the site accent and not the record red.
local meters = {
	{ "col_vubot", "#00B140" },
	{ "col_vumid", "#F0C400" },
	{ "col_vutop", "#E23A2E" },
	{ "col_vuclip", "#E23A2E" },
}

local envelopes = {
	"#E8D5A3",
	"#D4A574",
	"#C47B6A",
	"#B85C7A",
	"#8E6BB8",
	"#6A7EC4",
	"#5BA3C4",
	"#4AA8A0",
	"#8FBF6A",
	"#C4C45A",
	"#D4924A",
	"#C45A4A",
	"#A0A0A8",
	"#7A8A9A",
	"#C4A0C4",
	"#6A9A8A",
}

local function colorref(hex)
	local red = tonumber(hex:sub(2, 3), 16)
	local green = tonumber(hex:sub(4, 5), 16)
	local blue = tonumber(hex:sub(6, 7), 16)
	return red + green * 256 + blue * 65536
end

local function imgui(hex)
	return tonumber(hex:sub(2), 16) * 256 + 255
end

local function with_alpha(color, alpha)
	return math.floor(color / 256) * 256 + alpha
end

local function theme_colors()
	local accent = imgui(palette.accent)
	local hover = imgui(palette.hover)
	local marked = with_alpha(accent, 0x66)
	return {
		{ "ImGui_Col_WindowBg", imgui(palette.background) },
		{ "ImGui_Col_ChildBg", imgui(palette.raised) },
		{ "ImGui_Col_Text", imgui(palette.text) },
		{ "ImGui_Col_TextDisabled", imgui(palette.muted) },
		{ "ImGui_Col_FrameBg", imgui(palette.well) },
		{ "ImGui_Col_Button", imgui(palette.raised) },
		{ "ImGui_Col_ButtonHovered", imgui(palette.alternate) },
		{ "ImGui_Col_ButtonActive", imgui(palette.dim) },
		{ "ImGui_Col_Header", marked },
		{ "ImGui_Col_HeaderHovered", with_alpha(hover, 0x99) },
		{ "ImGui_Col_TableHeaderBg", imgui(palette.raised) },
		{ "ImGui_Col_TableBorderStrong", imgui(palette.alternate) },
		{ "ImGui_Col_TableBorderLight", imgui(palette.alternate) },
		{ "ImGui_Col_Border", imgui(palette.alternate) },
		{ "ImGui_Col_PopupBg", imgui(palette.raised) },
		{ "ImGui_Col_CheckMark", accent },
		{ "ImGui_Col_FrameBgHovered", imgui(palette.alternate) },
		{ "ImGui_Col_FrameBgActive", imgui(palette.dim) },
		{ "ImGui_Col_Tab", imgui(palette.raised) },
		{ "ImGui_Col_TabHovered", imgui(palette.alternate) },
		{ "ImGui_Col_TabSelected", accent },
		{ "ImGui_Col_NavHighlight", accent },
		{ "ImGui_Col_TitleBg", imgui(palette.background) },
		{ "ImGui_Col_TitleBgActive", imgui(palette.raised) },
		{ "ImGui_Col_Separator", imgui(palette.alternate) },
		{ "ImGui_Col_ScrollbarGrab", imgui(palette.alternate) },
		{ "ImGui_Col_ScrollbarGrabHovered", hover },
		{ "ImGui_Col_ScrollbarGrabActive", imgui(palette.dim) },
	}
end

local surface = {
	{ "col_arrangebg", "background" },
	{ "col_tr1_bg", "background" },
	{ "col_tr2_bg", "raised" },
	{ "selcol_tr1_bg", "accent" },
	{ "selcol_tr2_bg", "accent" },
	{ "col_seltrack", "accent" },
	{ "col_seltrack2", "accent" },
	{ "col_tr1_divline", "alternate" },
	{ "col_tr2_divline", "alternate" },
	{ "col_envlane1_divline", "alternate" },
	{ "col_envlane2_divline", "alternate" },
	{ "col_gridlines", "alternate" },
	{ "col_gridlines2", "alternate" },
	{ "col_gridlines3", "alternate" },
	{ "arrange_vgrid", "alternate" },
	{ "col_tracklistbg", "background" },
	{ "col_mixerbg", "background" },
	{ "col_trans_bg", "background" },
	{ "col_trans_fg", "text" },
	{ "col_toolbar_text", "text" },
	{ "col_toolbar_text_on", "background" },
	{ "col_toolbar_frame", "alternate" },
	{ "toolbararmed_color", "accent" },
	{ "col_tl_bg", "background" },
	{ "col_tl_fg", "text" },
	{ "col_tl_fg2", "muted" },
	{ "col_tl_bgsel", "accent" },
	{ "col_tl_bgsel2", "dim" },
	{ "marker_lane_bg", "background" },
	{ "marker_lane_text", "text" },
	{ "marker", "text" },
	{ "region_lane_bg", "background" },
	{ "region_lane_text", "text" },
	{ "region", "muted" },
	{ "col_mi_bg", "raised" },
	{ "col_mi_bg2", "raised" },
	{ "col_mi_label", "text" },
	{ "col_mi_label_float", "text" },
	{ "col_mi_label_sel", "background" },
	{ "col_mi_label_float_sel", "background" },
	{ "col_tr1_itembgsel", "accent" },
	{ "col_tr2_itembgsel", "accent" },
	{ "col_tr1_peaks", "text" },
	{ "col_tr2_peaks", "text" },
	{ "col_tr1_ps2", "text" },
	{ "col_tr2_ps2", "text" },
	{ "col_peaksedge", "alternate" },
	{ "col_peaksedge2", "alternate" },
	{ "col_peaksedgesel", "accent" },
	{ "col_peaksedgesel2", "accent" },
	{ "midi_rulerbg", "background" },
	{ "midi_rulerfg", "text" },
	{ "midi_trackbg1", "background" },
	{ "midi_trackbg2", "raised" },
	{ "midi_grid1", "alternate" },
	{ "midi_grid2", "alternate" },
	{ "midi_grid3", "alternate" },
	{ "midi_selbg", "accent" },
	{ "midi_editcurs", "text" },
	{ "midieditorlist_bg", "background" },
	{ "midieditorlist_fg", "text" },
	{ "midieditorlist_selbg", "accent" },
	{ "midieditorlist_selfg", "background" },
	{ "wiring_tbg", "background" },
	{ "wiring_grid", "alternate" },
	{ "wiring_grid2", "well" },
	{ "wiring_border", "alternate" },
	{ "wiring_sendwire", "accent" },
	{ "wiring_pin_normal", "muted" },
	{ "wiring_pin_connected", "accent" },
	{ "docker_bg", "background" },
	{ "docker_selface", "accent" },
	{ "docker_unselface", "raised" },
	{ "docker_text", "text" },
	{ "docker_text_sel", "background" },
	{ "windowtab_bg", "raised" },
	{ "genlist_bg", "background" },
	{ "genlist_fg", "text" },
	{ "genlist_grid", "alternate" },
	{ "genlist_selbg", "accent" },
	{ "genlist_selfg", "background" },
	{ "col_main_bg", "background" },
	{ "col_main_bg2", "background" },
	{ "col_main_text", "text" },
	{ "col_main_text2", "text" },
	{ "col_main_editbk", "well" },
	{ "col_tcp_text", "text" },
	{ "col_tcp_textsel", "background" },
	{ "col_cursor", "text" },
	{ "col_cursor2", "text" },
	{ "playcursor_color", "accent" },
	{ "tcp_list_scrollbar_mouseover", "hover" },
	{ "mcp_list_scrollbar_mouseover", "hover" },
	{ "mcp_fx_normal", "text" },
	{ "mcp_sends_normal", "text" },
	{ "io_text", "muted" },
}

local FONT_TEMPLATE = "F7FFFFFF000000000000000000000000F401000000000003020102496E746572204D656469756D007320536572696600000000000000000000000000"

local function font_blob()
	local raw = {}
	for index = 1, #FONT_TEMPLATE, 2 do
		raw[#raw + 1] = tonumber(FONT_TEMPLATE:sub(index, index + 1), 16)
	end
	local needle = { 0x49, 0x6E, 0x74, 0x65, 0x72 }
	local start
	for index = 1, #raw - #needle do
		local found = true
		for offset = 1, #needle do
			if raw[index + offset - 1] ~= needle[offset] then
				found = false
				break
			end
		end
		if found then
			start = index
			break
		end
	end
	for index = start, #raw - 1 do
		raw[index] = 0
	end
	local face = "DM Sans"
	for index = 1, #face do
		raw[start + index - 1] = face:byte(index)
	end
	local hex = {}
	for _, byte in ipairs(raw) do
		hex[#hex + 1] = string.format("%02X", byte)
	end
	return table.concat(hex)
end

local font_keys = {
	"lb_font",
	"lb_font2",
	"tl_font",
	"trans_font",
	"mi_font",
}

local function theme_text()
	local lines = { "[color theme]" }
	for _, row in ipairs(surface) do
		lines[#lines + 1] = row[1] .. "=" .. tostring(colorref(palette[row[2]]))
	end
	for _, row in ipairs(meters) do
		lines[#lines + 1] = row[1] .. "=" .. tostring(colorref(row[2]))
	end
	for index, hex in ipairs(envelopes) do
		lines[#lines + 1] = "col_env" .. tostring(index) .. "=" .. tostring(colorref(hex))
	end
	lines[#lines + 1] = "col_nodarkmodemiscwnd=1"
	lines[#lines + 1] = "[REA" .. "PER]"
	local blob = font_blob()
	for _, key in ipairs(font_keys) do
		lines[#lines + 1] = key .. "=" .. blob
	end
	for index = 0, 15 do
		lines[#lines + 1] = "user_font" .. tostring(index) .. "=" .. blob
	end
	lines[#lines + 1] = "ui_img=Sustain"
	lines[#lines + 1] = ""
	return table.concat(lines, "\n")
end

return {
	background = palette.background,
	raised = palette.raised,
	alternate = palette.alternate,
	well = palette.well,
	text = palette.text,
	muted = palette.muted,
	accent = palette.accent,
	hover = palette.hover,
	dim = palette.dim,
	record = palette.record,
	envelopes = envelopes,
	meters = meters,
	surface = surface,
	colorref = colorref,
	imgui = imgui,
	with_alpha = with_alpha,
	theme_colors = theme_colors,
	theme_text = theme_text,
}
