-- Run by REAPER. Switches 25 and 30, then restores the project rate.
-- Writes /tmp/tcm-frame-rate-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local function ini_pair()
	local file = io.open(reaper.GetResourcePath() .. "/reaper.ini", "r")
	local text = file and file:read("*a") or ""
	if file then
		file:close()
	end
	return text:match("projfrbase=(%d+)") or "", text:match("projtimemode2=(%d+)") or ""
end

local function cue_snapshot()
	local rows = host.list_cue_rows()
	local row = rows[1]
	if not row or not row.marker_id then
		return nil
	end
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == row.marker_id then
			return row.time, marker.name, marker.id
		end
	end
	return row.time, nil, row.marker_id
end

local before_rate, before_drop = reaper.TimeMap_curFrameRate(0)
local before_base, before_mode = ini_pair()
local before_theme = (io.open(reaper.GetResourcePath() .. "/reaper.ini", "r"):read("*a")):match("lastthemefn5=([^\n]+)") or ""
local time_before, name_before = cue_snapshot()

local function near(actual, expected)
	return type(actual) == "number" and math.abs(actual - expected) < 0.01
end

note(host.set_frame_rate(25) == true, "set 25")
local rate_25, drop_25 = reaper.TimeMap_curFrameRate(0)
note(near(rate_25, 25), "project reports 25")
note(drop_25 == false, "25 is not drop frame")
local time_25, name_25 = cue_snapshot()
note(time_before == nil or time_25 == time_before, "cue time stays at 25")
note(name_before == nil or name_25 == name_before, "marker name stays at 25")

note(host.set_frame_rate(30) == true, "set 30")
local rate_30, drop_30 = reaper.TimeMap_curFrameRate(0)
note(near(rate_30, 30), "project reports 30")
note(drop_30 == false, "30 is not drop frame")

if near(before_rate, 25) then
	host.set_frame_rate(25)
elseif near(before_rate, 30) then
	host.set_frame_rate(30)
else
	reaper.SNM_SetIntConfigVar("projfrbase", math.floor(before_rate + 0.5))
	reaper.SNM_SetIntConfigVar("projtimemode2", tonumber(before_mode) or 5)
	reaper.SNM_SetIntConfigVar("projfrdrop", before_drop and 1 or 0)
	if reaper.UpdateTimeline then
		reaper.UpdateTimeline()
	end
end

local restored, restored_drop = reaper.TimeMap_curFrameRate(0)
note(near(restored, before_rate), "rate restored")
note(restored_drop == before_drop, "drop restored")
local after_base, after_mode = ini_pair()
note(after_base == before_base and after_mode == before_mode, "ini frame rate matches the start")
local after_theme = (io.open(reaper.GetResourcePath() .. "/reaper.ini", "r"):read("*a")):match("lastthemefn5=([^\n]+)") or ""
note(after_theme == before_theme, "theme selection stays")

local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
end
local file = io.open("/tmp/tcm-frame-rate-smoke.txt", "w")
file:write(table.concat(lines, "\n"))
file:close()
if failed then
	error(table.concat(lines, "\n"))
end
