local buttons = require("theme_buttons")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq


local function count(text, needle)
	local found = 0
	local start = 1
	while true do
		local at = string.find(text, needle, start, true)
		if not at then
			return found
		end
		found = found + 1
		start = at + #needle
	end
end

local set_color = "set tcp.custom.tcm_color [-50 4 22 22 1 0 1 0]"
local set_mode = "set tcp.custom.tcm_mode [-26 4 22 22 1 0 1 0]"

local theme = "set tcp.mute [0 0 20 20]\nclear tcp.*\nset tcp.solo [1]\n"
local patched, reason = buttons.patch_text(theme, 11, 22)
if not patched then
	fail("a writable theme did not gain buttons")
	patched = ""
end
eq(reason, "active", "a patched theme reports active")
if not patched:find("set tcp.mute [0 0 20 20]", 1, true) or not patched:find("set tcp.solo [1]", 1, true) then
	fail("the theme's other controls did not stay")
end
if not patched:find('custom tcp.custom.tcm_color "Color" 11 ', 1, true) or not patched:find('custom tcp.custom.tcm_mode "Mode" 22 ', 1, true) then
	fail("the track panel block is missing a button")
end
if not patched:find(set_color, 1, true) or not patched:find(set_mode, 1, true) then
	fail("the buttons are not placed at the top right")
end
local clear_at = patched:find("clear tcp.*", 1, true)
local block_at = patched:find("; TCM-UI buttons", 1, true)
local solo_at = patched:find("set tcp.solo", 1, true)
if not clear_at or not block_at or not solo_at or not (clear_at < block_at and block_at < solo_at) then
	fail("the buttons were not placed after clear tcp.*")
end

local layout = "clear tcp.*\nset tcp.mute [0]\nLayout \"A\"\nclear tcp.*\nset tcp.solo [1]\nEndLayout\n"
local both = buttons.patch_text(layout, 3, 4)
eq(count(both, "; TCM-UI buttons"), 2, "each clear tcp.* gets the buttons")
if not both:find("set tcp.mute [0]", 1, true) or not both:find("set tcp.solo [1]", 1, true) then
	fail("a layout lost its own controls")
end

local mixed = "set tcp.mute [0]\nLayout ''\nset tcp.plain [1]\nLayout 'Sep' 'separator'\nclear tcp.*\nset tcp.sep [2]\nEndLayout\n"
local mixed_patched = buttons.patch_text(mixed, 7, 8)
eq(count(mixed_patched, "; TCM-UI buttons"), 3, "each section gets the buttons")
local first_layout_at = mixed_patched:find("Layout ''", 1, true)
local default_block_at = mixed_patched:find("; TCM-UI buttons", 1, true)
if not default_block_at or not first_layout_at or not (default_block_at < first_layout_at) then
	fail("the default section did not receive the buttons")
end
local empty_layout_block_at = mixed_patched:find("; TCM-UI buttons", default_block_at + 1, true)
local plain_line_at = mixed_patched:find("set tcp.plain", 1, true)
if not empty_layout_block_at or not plain_line_at or not (first_layout_at < empty_layout_block_at and empty_layout_block_at < plain_line_at) then
	fail("the empty layout did not receive the buttons")
end
eq(buttons.remove_text(mixed_patched), mixed, "removal leaves a theme with layouts")

local plain = "set tcp.mute [0]\nLayout \"A\"\nset tcp.only_a [1]\nEndLayout\n"
local added = buttons.patch_text(plain, 5, 6)
eq(count(added, "; TCM-UI buttons"), 2, "a theme without clear tcp.* gets one block per section")
local mute_at = added:find("set tcp.mute", 1, true)
local added_at = added:find("; TCM-UI buttons", 1, true)
local layout_at = added:find('Layout "A"', 1, true)
if not mute_at or not added_at or not layout_at or not (mute_at < added_at and added_at < layout_at) then
	fail("the default section did not receive the buttons")
end
local second_block_at = added:find("; TCM-UI buttons", added_at + 1, true)
local only_a_at = added:find("set tcp.only_a", 1, true)
if not second_block_at or not only_a_at or not (layout_at < second_block_at and second_block_at < only_a_at) then
	fail("the layout section did not receive its buttons")
end
if not added:find("set tcp.only_a [1]", 1, true) then
	fail("the layout's own control was replaced")
end

local other = "set tcp.only_b [9]\n"
local other_patched = buttons.patch_text(other, 5, 6)
if other_patched:find("set tcp.only_a", 1, true) or not other_patched:find("set tcp.only_b [9]", 1, true) then
	fail("a second theme did not keep its own controls")
end

local replaced = buttons.patch_text(patched, 30, 40)
eq(count(replaced, "; TCM-UI buttons"), 1, "a second run keeps one block")
if not replaced:find('custom tcp.custom.tcm_color "Color" 30 ', 1, true) or replaced:find('custom tcp.custom.tcm_color "Color" 11 ', 1, true) then
	fail("a second run did not replace the button commands")
end

eq(buttons.remove_text(patched), theme, "removal leaves the theme")
eq(buttons.remove_text(both), layout, "removal leaves both layouts")
local missing_id, missing_reason = buttons.patch_text(theme, nil, 22)
eq(missing_id, nil, "a missing action writes nothing")
eq(missing_reason, "no-command-id", "the reason names the missing action")

eq(buttons.state_text("active"), "active", "the active state has a label")
eq(buttons.state_text("readonly"), "read-only theme", "the read-only state has a label")
eq(buttons.state_text("no-command-id"), "cue actions not registered, run the installer", "the action state has a label")
eq(buttons.state_text(nil), "unknown", "an unknown state has a label")

eq(buttons.bundle_theme("/Applications/REAPER.app/Contents/InstallFiles/ColorThemes/Default_7.0.ReaperThemeZip"), true, "the factory theme is inside the bundle")
eq(buttons.bundle_theme("/Users/me/Library/Application Support/REAPER/ColorThemes/Mine.ReaperTheme"), false, "a user theme is writable")

local function quote(text)
	return "'" .. tostring(text):gsub("'", "'\\''") .. "'"
end

local root = os.tmpname()
os.remove(root)
if not os.execute("mkdir -p " .. quote(root .. "/REAPER.app/Contents/ColorThemes/Factory")) then
	fail("temp theme folder")
else
	local factory_rt = root .. "/REAPER.app/Contents/ColorThemes/Factory/rtconfig.txt"
	local factory_theme = root .. "/REAPER.app/Contents/ColorThemes/Factory.ReaperTheme"
	local factory = io.open(factory_rt, "w")
	factory:write("set tcp.mute [1]\n")
	factory:close()
	local marker = io.open(factory_theme, "w")
	marker:write("theme\n")
	marker:close()
	eq(buttons.apply_theme(factory_theme, 1, 2, nil, nil), "bundle", "a bundle theme is refused")
	local kept = io.open(factory_rt, "r"):read("*a")
	eq(kept, "set tcp.mute [1]\n", "the factory file is unchanged")

	os.execute("mkdir -p " .. quote(root .. "/Mine/Mine"))
	local mine_rt = root .. "/Mine/Mine/rtconfig.txt"
	local mine = io.open(mine_rt, "w")
	mine:write(theme)
	mine:close()
	local other_image = io.open(root .. "/Mine/Mine/other.png", "w")
	other_image:write("keep\n")
	other_image:close()
	local color_image = root .. "/color.png"
	local mode_image = root .. "/mode.png"
	local color = io.open(color_image, "wb")
	color:write("color-bytes")
	color:close()
	local mode = io.open(mode_image, "wb")
	mode:write("mode-bytes")
	mode:close()
	local mine_theme = root .. "/Mine/Mine.ReaperTheme"
	local mine_marker = io.open(mine_theme, "w")
	mine_marker:write("theme\n")
	mine_marker:close()
	eq(buttons.apply_theme(mine_theme, 11, 22, color_image, mode_image), "active", "a writable theme is patched")
	local written = io.open(mine_rt, "r"):read("*a")
	if not written:find('custom tcp.custom.tcm_color "Color" 11 ', 1, true) or not written:find("set tcp.mute [0 0 20 20]", 1, true) then
		fail("the written theme lost a control or a button")
	end
	local copied = io.open(root .. "/Mine/Mine/tcm_color.png", "rb")
	if not copied or copied:read("*a") ~= "color-bytes" then
		fail("the color image was not copied")
	end
	if copied then
		copied:close()
	end
	eq(buttons.apply_theme(mine_theme, 30, 40, color_image, mode_image), "active", "a second patch runs")
	local again = io.open(mine_rt, "r"):read("*a")
	eq(count(again, "; TCM-UI buttons"), 1, "the file keeps one block")
	eq(buttons.remove_theme(mine_theme), true, "the buttons can be removed")
	eq(io.open(mine_rt, "r"):read("*a"), theme, "removal leaves the written theme")
	local leftover = io.open(root .. "/Mine/Mine/other.png", "r")
	if not leftover or leftover:read("*a") ~= "keep\n" then
		fail("removal deleted a theme image")
	end
	if leftover then
		leftover:close()
	end
	if io.open(root .. "/Mine/Mine/tcm_color.png", "r") or io.open(root .. "/Mine/Mine/tcm_mode.png", "r") then
		fail("removal left a TCM image")
	end

	os.execute("mkdir -p " .. quote(root .. "/Packed/Packed"))
	local packed_rt = root .. "/Packed/Packed/rtconfig.txt"
	local packed = io.open(packed_rt, "w")
	packed:write(theme)
	packed:close()
	local packed_other = io.open(root .. "/Packed/Packed/other.png", "w")
	packed_other:write("keep")
	packed_other:close()
	local packed_zip = root .. "/Packed.ReaperThemeZip"
	if not os.execute("cd " .. quote(root .. "/Packed") .. " && zip -q -r " .. quote(packed_zip) .. " Packed") then
		fail("zip is required to patch a theme archive")
	else
		eq(buttons.apply_theme(packed_zip, 11, 22, color_image, mode_image), "active", "a writable theme archive is patched")
		local listing = io.popen("unzip -Z1 " .. quote(packed_zip))
		local names = listing:read("*a")
		listing:close()
		local packed_text = io.popen("unzip -p " .. quote(packed_zip) .. " Packed/rtconfig.txt")
		local packed_body = packed_text:read("*a")
		packed_text:close()
		if not packed_body:find('custom tcp.custom.tcm_color "Color" 11 ', 1, true) or not packed_body:find("set tcp.mute [0 0 20 20]", 1, true) then
			fail("the theme archive lost a control or a button")
		end
		if not names:find("Packed/tcm_color.png", 1, true) or not names:find("Packed/tcm_mode.png", 1, true) or not names:find("Packed/other.png", 1, true) then
			fail("the theme archive did not keep its images")
		end
		eq(buttons.remove_theme(packed_zip), true, "the archive buttons can be removed")
		local restored = io.popen("unzip -p " .. quote(packed_zip) .. " Packed/rtconfig.txt")
		eq(restored:read("*a"), theme, "removal leaves the archived theme")
		restored:close()
		local after = io.popen("unzip -Z1 " .. quote(packed_zip))
		local after_names = after:read("*a")
		after:close()
		if after_names:find("tcm_color.png", 1, true) or after_names:find("tcm_mode.png", 1, true) or not after_names:find("Packed/other.png", 1, true) then
			fail("removal changed an image that TCM did not add")
		end
	end
end
os.execute("rm -rf " .. quote(root))

local install = assert(io.open("scripts/install.sh", "r")):read("*a")
if install:find("follow_theme_buttons", 1, true) or install:find("GetLastColorThemeFile", 1, true) or install:find("rtconfig", 1, true) then
	fail("install patches the theme")
end
local host = assert(io.open("src/reaper_host.lua", "r")):read("*a")
local apply_at = host:find("function host.apply_theme_buttons", 1, true)
local host_end = apply_at and host:find("\n\treturn host", apply_at, true)
local apply_body = apply_at and host_end and host:sub(apply_at, host_end) or ""
if not apply_body:find("ThemeLayout_RefreshAll", 1, true) or apply_body:find("OpenColorThemeFile", 1, true) then
	fail("the patch selects a theme")
end
if not host:find("function host.remove_theme_buttons", 1, true) then
	fail("there is no way to remove the buttons")
end

harness.ok()
