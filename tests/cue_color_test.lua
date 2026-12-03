local colors = require("cue_color")

local harness = require("harness")
local eq = harness.eq


local green, red, blue = 1, 2, 3
eq(colors.shown(0, green), green, "first cue follows the executor")
eq(colors.shown(0, green), green, "second cue follows the executor")
eq(colors.shown(red, green), red, "cue color wins")
eq(colors.shown(red, blue), red, "owned cue stays red")
eq(colors.shown(0, blue), blue, "unowned cue follows the new executor")
eq(colors.shown(0, green), green, "color 0 has no color of its own")

_G.reaper = {
	ColorFromNative = function(color)
		local value = color % 16777216
		local blue = value % 256
		local green_byte = math.floor(value / 256) % 256
		local red_byte = math.floor(value / 65536) % 256
		return red_byte, green_byte, blue
	end,
	ColorToNative = function(red_byte, green_byte, blue)
		return blue + green_byte * 256 + red_byte * 65536
	end,
}
eq(colors.edit_color(0), 0, "an empty color edits as zero")
eq(colors.edit_color(nil), 0, "a missing color edits as zero")
local picked = colors.edit_color(2 + 3 * 256 + 4 * 65536 + 16777216)
eq(picked, 4 * 65536 + 3 * 256 + 2, "edit color is red, green, blue")
local stored = colors.native_from_imgui(picked)
eq(stored, 2 + 3 * 256 + 4 * 65536 + 16777216, "the native color keeps the custom flag")
eq(colors.edit_color(stored), picked, "the picker round-trips")
eq(colors.custom_color(2), 0, "a plain native color is not a custom color")
eq(colors.custom_color(2 + 16777216), 2 + 16777216, "the custom flag keeps the color")
eq(colors.store_color(0), 0, "clearing a color stores zero")
eq(colors.store_color(2), 2 + 16777216, "storing a color sets the custom flag")
eq(colors.store_color(2 + 16777216), 2 + 16777216, "a flagged color stays flagged")

harness.ok()
