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

local theme_path = "themes/Sustain.ReaperTheme"
local file = assert(io.open(theme_path, "r"))
local text = file:read("*a")
file:close()
eq(text, palette.theme_text(), "theme file matches the palette")

local function value(key)
	return text:match("\n" .. key .. "=([^\n]+)")
end

for _, row in ipairs(palette.surface) do
	eq(tonumber(value(row[1])), palette.colorref(palette[row[2]]), row[1])
end

for _, row in ipairs(palette.meters) do
	eq(tonumber(value(row[1])), palette.colorref(row[2]), row[1])
	if row[2] == palette.accent or row[2] == palette.record then
		fail(row[1] .. " uses the site palette")
	end
end
eq(palette.meters[1][2], "#00B140", "meter low")
eq(palette.meters[2][2], "#F0C400", "meter mid")
eq(palette.meters[3][2], "#E23A2E", "meter high")
eq(palette.meters[4][2], "#E23A2E", "meter clip")

local accent = palette.colorref(palette.accent)
local distinct = {}
for index = 1, 16 do
	local color = tonumber(value("col_env" .. tostring(index)))
	if color == accent then
		fail("envelope " .. tostring(index) .. " uses the accent")
	end
	distinct[color] = true
end
local count = 0
for _ in pairs(distinct) do
	count = count + 1
end
eq(count, 16, "envelope colors differ")

local function face(key)
	local hex = value(key)
	local name = ""
	local started = false
	for index = 1, #hex, 2 do
		local byte = tonumber(hex:sub(index, index + 1), 16)
		if byte >= 32 and byte < 127 then
			name = name .. string.char(byte)
			started = true
		elseif started then
			break
		end
	end
	return name
end

for _, key in ipairs({ "mi_font", "tl_font", "trans_font", "lb_font" }) do
	eq(face(key), "DM Sans", key)
end
if text:find("Bebas", 1, true) then
	fail("theme assigns Bebas Neue")
end
eq(value("ui_img"), "Sustain", "image folder")

local listing = assert(io.popen("unzip -l themes/Sustain.ReaperThemeZip")):read("*a")
if not listing:find("Sustain.ReaperTheme", 1, true) then
	fail("zip is missing the theme file")
end
if not listing:find("DMSans-Regular.ttf", 1, true) then
	fail("zip is missing DM Sans")
end
if not listing:find("track_recarm_on.png", 1, true) then
	fail("zip is missing the record image")
end
if listing:find("Default_7", 1, true) then
	fail("zip contains Default 7.0 panels")
end
local zipped = assert(io.popen("unzip -p themes/Sustain.ReaperThemeZip Sustain.ReaperTheme")):read("*a")
eq(zipped, text, "zip theme matches the theme file")

local icon_probe = assert(io.popen([[python3 - <<'PY'
import struct, zlib, zipfile
z = zipfile.ZipFile("themes/Sustain.ReaperThemeZip")

def colors(name):
    data = z.read(name)
    pos = 8
    raw = b""
    width = height = None
    while pos < len(data):
        length = struct.unpack(">I", data[pos:pos+4])[0]
        kind = data[pos+4:pos+8]
        chunk = data[pos+8:pos+8+length]
        if kind == b"IHDR":
            width, height = struct.unpack(">II", chunk[:8])
        elif kind == b"IDAT":
            raw += chunk
        elif kind == b"IEND":
            break
        pos += 12 + length
    raw = zlib.decompress(raw)
    stride = width * 4
    index = 0
    previous = bytearray(stride)
    found = set()
    for _y in range(height):
        filt = raw[index]
        index += 1
        row = bytearray(raw[index:index+stride])
        index += stride
        if filt == 1:
            for x in range(len(row)):
                left = row[x-4] if x >= 4 else 0
                row[x] = (row[x] + left) & 255
        elif filt == 2:
            for x in range(len(row)):
                row[x] = (row[x] + previous[x]) & 255
        previous = row
        for x in range(width):
            if row[x*4+3] >= 16:
                found.add((row[x*4], row[x*4+1], row[x*4+2]))
    return found

checks = {
    "Sustain/toolbar_save.png": [(245, 245, 240), (125, 212, 155), (108, 187, 137)],
    "Sustain/toolbar_new.png": [(245, 245, 240)],
    "Sustain/toolbar_load.png": [(245, 245, 240)],
    "Sustain/toolbar_projprop.png": [(245, 245, 240)],
    "Sustain/toolbar_undo.png": [(245, 245, 240)],
    "Sustain/toolbar_redo.png": [(245, 245, 240)],
    "Sustain/toolbar_blank.png": [(10, 10, 10)],
    "Sustain/transport_play.png": [(245, 245, 240), (10, 10, 10)],
    "Sustain/transport_play_on.png": [(108, 187, 137)],
    "Sustain/transport_play_ol.png": [(125, 212, 155)],
    "Sustain/transport_stop.png": [(245, 245, 240), (10, 10, 10)],
    "Sustain/transport_pause.png": [(245, 245, 240), (10, 10, 10)],
    "Sustain/transport_pause_on.png": [(108, 187, 137)],
    "Sustain/transport_record_on.png": [(196, 69, 60), (10, 10, 10)],
    "Sustain/transport_repeat_off.png": [(245, 245, 240)],
    "Sustain/transport_repeat_on.png": [(108, 187, 137)],
    "Sustain/transport_home.png": [(245, 245, 240), (10, 10, 10)],
    "Sustain/transport_end.png": [(245, 245, 240), (10, 10, 10)],
}
bad = []
record = colors("Sustain/transport_record_on.png")
if (108, 187, 137) in record:
    bad.append("record-on uses the accent")
for name, needed in checks.items():
    have = colors(name)
    for pixel in needed:
        if pixel not in have:
            bad.append(name + " missing " + str(pixel))
print("ok" if not bad else "\n".join(bad))
PY]]))
local icon_result = icon_probe:read("*a")
icon_probe:close()
if icon_result:find("ok", 1, true) ~= 1 then
	fail("theme icons " .. icon_result:gsub("%s+$", ""))
end

if failures > 0 then
	io.stderr:write(failures .. " failed\n")
	os.exit(1)
end
print("ok")
