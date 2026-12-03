package.path = "src/?.lua;" .. package.path

local chrome = require("theme_chrome")

local failures = 0

local function fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
end

local function eq(actual, expected, message)
	if actual ~= expected then
		fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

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

local sustain = {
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

local roles = chrome.colors(sustain)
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

local red, green, blue = channels(roles.button)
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
for key, value in pairs(sustain) do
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

for _, path in ipairs({ "scripts/tcm-cues.lua", "scripts/tcm-ui.lua" }) do
	local script = assert(io.open(path, "r"))
	local script_body = script:read("*a")
	script:close()
	if script_body:find("sustain_palette", 1, true) then
		fail(path .. " still reads the Sustain palette")
	end
	if script_body:find("DMSans", 1, true) then
		fail(path .. " still loads DM Sans")
	end
	if not script_body:find("sans-serif", 1, true) then
		fail(path .. " does not use the system UI font")
	end
	if not script_body:find("GetThemeColor", 1, true) then
		fail(path .. " does not read the loaded theme")
	end
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
