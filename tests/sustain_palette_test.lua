package.path = "src/?.lua;" .. package.path

local palette = require("sustain_palette")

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

local source = assert(io.open("src/sustain_palette.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

eq(palette.background, "#0A0A0A", "background")
eq(palette.raised, "#1A1A1A", "raised")
eq(palette.alternate, "#2A2A2A", "alternate")
eq(palette.well, "#111111", "well")
eq(palette.text, "#F5F5F0", "text")
eq(palette.muted, "#888888", "muted")
eq(palette.accent, "#6CBB89", "accent")
eq(palette.hover, "#7DD49B", "hover")
eq(palette.dim, "#4A9A6A", "dim")
eq(palette.record, "#C4453C", "record")

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
