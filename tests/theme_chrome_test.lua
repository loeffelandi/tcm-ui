local chrome = require("theme_chrome")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local function hex(color)
	return string.format("#%06X", math.floor(color / 256))
end

local function channels(color)
	return math.floor(color / 16777216) % 256, math.floor(color / 65536) % 256, math.floor(color / 256) % 256
end

local source = assert(io.open("src/theme_chrome.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local sample = {
	genlist_bg = { 0x0A, 0x0A, 0x0A },
	genlist_fg = { 0xF5, 0xF5, 0xF0 },
	col_tl_fg2 = { 0x88, 0x88, 0x88 },
	col_main_editbk = { 0x11, 0x11, 0x11 },
	docker_unselface = { 0x1A, 0x1A, 0x1A },
	genlist_grid = { 0x2A, 0x2A, 0x2A },
	genlist_selbg = { 0x6C, 0xBB, 0x89 },
	genlist_selfg = { 0x0A, 0x0A, 0x0A },
	playcursor_color = { 0x6C, 0xBB, 0x89 },
}

local roles = chrome.colors(sample)
eq(hex(roles.background), "#0A0A0A", "list background")
eq(hex(roles.text), "#F5F5F0", "text")
eq(hex(roles.muted), "#888888", "muted")
eq(hex(roles.well), "#111111", "well")
eq(hex(roles.button), "#1A1A1A", "button")
eq(hex(roles.border), "#2A2A2A", "border")
eq(hex(roles.selection), "#6CBB89", "selection")
eq(hex(roles.selection_text), "#0A0A0A", "selection text")
eq(hex(roles.play), "#6CBB89", "play cursor")
eq(roles.marked % 256, 0x66, "marked row alpha")
eq(math.floor(roles.marked / 256), math.floor(roles.selection / 256), "marked row is the selection")
if math.floor(roles.playhead / 256) == math.floor(roles.selection / 256) then
	fail("the current cue matches the selection")
end

local red, green, blue = channels(roles.button)
local track_color = assert(io.open("scripts/tcm-track-color.lua", "r"))
local track_body = track_color:read("*a")
track_color:close()
for _, needle in ipairs({ "theme.push(ui)", "ImGui_CreateFont", "Undo_BeginBlock", "reaper.atexit(end_color)", "local current = host.selected_track_color()" }) do
	if not track_body:find(needle, 1, true) then
		fail("the track color window is missing " .. needle)
	end
end
local hover_red, hover_green, hover_blue = channels(roles.button_hovered)
local active_red, active_green, active_blue = channels(roles.button_active)
if hover_red <= red or hover_green <= green or hover_blue <= blue then
	fail("button hover does not lighten the button")
end
if active_red >= red or active_green >= green or active_blue >= blue then
	fail("button press does not darken the button")
end

local other = chrome.colors({ genlist_bg = { 0x3C, 0x3C, 0x3C } })
eq(hex(other.background), "#3C3C3C", "another list background")
if hex(other.background) == "#0A0A0A" then
	fail("another list background was forced to black")
end

local fallback = chrome.colors({ col_main_bg = { 0x22, 0x22, 0x22 } })
eq(hex(fallback.background), "#222222", "main background fills in a missing list background")

local without_selection = {}
for key, value in pairs(sample) do
	if key ~= "genlist_selbg" then
		without_selection[key] = value
	end
end
local omitted = chrome.colors(without_selection)
eq(omitted.selection, nil, "missing selection")
eq(omitted.marked, nil, "missing marked row")
for _, row in ipairs(chrome.style(omitted)) do
	if row[1] == "ImGui_Col_TabSelected" or row[1] == "ImGui_Col_Header" then
		fail("style keeps a slot whose color is missing")
	end
end

local cues = assert(io.open("scripts/tcm-cues.lua", "r"))
local cues_body = cues:read("*a")
cues:close()
local theme_file = assert(io.open("src/cue_window/theme.lua", "r"))
local theme_body = theme_file:read("*a")
theme_file:close()
for _, script_body in ipairs({ cues_body, theme_body }) do
	if script_body:find("sustain_palette", 1, true) then
		fail("the cue window still reads the Sustain palette")
	end
	if script_body:find("DMSans", 1, true) then
		fail("the cue window still loads DM Sans")
	end
end
if not cues_body:find("sans-serif", 1, true) then
	fail("the entry does not use the system UI font")
end
if not theme_body:find("GetThemeColor", 1, true) then
	fail("the theme module does not read the loaded theme")
end
if not cues_body:find("theme.push(ui)", 1, true) or not cues_body:find("theme.pop(ui)", 1, true) then
	fail("the entry does not push and pop the theme")
end
if cues_body:find("window_open = visible", 1, true) or not cues_body:find("window_open = true", 1, true) then
	fail("a collapsed window skips End")
end

harness.ok()
