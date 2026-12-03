-- Run by REAPER. Writes a cue color, checks the marker, then restores it.
-- Writes /tmp/tcm-cue-color-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()
local colors = require("cue_color")

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local function option_text()
	local path = reaper.GetResourcePath() .. "/reaper.ini"
	local file = io.open(path, "r")
	local text = file and file:read("*a") or ""
	if file then
		file:close()
	end
	local _, ext = reaper.GetProjExtState(0, "TCM-UI", "use_marker_color_as_track_id")
	return text .. "\n" .. tostring(ext)
end

local before_option = option_text()
local rows = host.list_cue_rows()
local row = rows[1]
if not row or not row.marker_id then
	note(false, "a cue exists")
else
	local before_name, before_color, before_time
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == row.marker_id then
			before_name = marker.name
			before_color = marker.color
			before_time = marker.pos
		end
	end
	local red = 255 + 16777216
	local wrote = host.set_cue_color(row.marker_id, red)
	note(wrote == true, "cue color is written")
	local after_name, after_color, after_time
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == row.marker_id then
			after_name = marker.name
			after_color = marker.color
			after_time = marker.pos
		end
	end
	local shown = colors.shown(red, row.executor_color)
	note(after_color == shown or (after_color % 16777216) == (shown % 16777216), "marker shows the cue color")
	note(after_name == before_name, "marker name stays")
	note(after_time == before_time, "cue time stays")
	host.set_cue_color(row.marker_id, row.cue_color or 0)
	host.set_marker(row.marker_id, before_time, before_name, before_color or 0)
	local final_name
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == row.marker_id then
			final_name = marker.name
		end
	end
	note(final_name == before_name, "restore keeps the marker name")
end
note(option_text() == before_option, "use_marker_color_as_track_id stays No")

local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
end
local file = io.open("/tmp/tcm-cue-color-smoke.txt", "w")
file:write(table.concat(lines, "\n"))
file:close()
if failed then
	error(table.concat(lines, "\n"))
end
