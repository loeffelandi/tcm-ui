-- Pins ADR 0013: the TCP theme patch stays retired and TCM never writes a theme file.

local harness = require("harness")
local fail = harness.fail

local function exists(path)
	local file = io.open(path, "r")
	if file then
		file:close()
		return true
	end
	return false
end

for _, path in ipairs({ "src/theme_buttons.lua", "tests/theme_buttons_test.lua" }) do
	if exists(path) then
		fail(path .. " is back (ADR 0013)")
	end
end

local pipe = assert(io.popen(
	"grep -rnF" ..
		" -e theme_buttons" ..
		" -e theme_button_state" ..
		" -e apply_theme_buttons" ..
		" -e follow_theme_buttons" ..
		" -e remove_theme_buttons" ..
		" -e tcm_probe" ..
		" -e rtconfig" ..
		" -e ReaperThemeZip" ..
		" -e tcm_color" ..
		" -e tcm_mode" ..
		" -e tcm-bak" ..
		" -e GetLastColorThemeFile" ..
		" -- src scripts"
))
local hits = pipe:read("*a")
pipe:close()
if hits ~= "" then
	fail("theme patch code is back (ADR 0013):\n" .. hits)
end

harness.ok()
