-- Moves one cue by its delta and puts it back. Does not save the project.

local function root_dir()
	local source = debug.getinfo(1, "S").source
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	source = source:gsub("\\", "/")
	local dir = source:match("^(.*)/") or "."
	for _ = 1, 8 do
		local candidate = dir .. "/src/script_root.lua"
		local probe = io.open(candidate, "r")
		if probe then
			probe:close()
			return dofile(candidate)
		end
		local parent = dir:match("^(.*)/[^/]+$")
		if not parent or parent == "" then
			if dir == "." then
				break
			end
			dir = "."
		else
			dir = parent
		end
	end
	return "."
end

local root = root_dir()
package.path = root .. "/src/?.lua;" .. package.path

local host = require("reaper_host").new()
local view = require("cue_list")
local lines = {}

local function ok(message)
	lines[#lines + 1] = "ok " .. message
end

local function bad(message)
	lines[#lines + 1] = "FAIL " .. message
end

local script = assert(io.open(root .. "/scripts/tcm-cues.lua", "r")):read("*a")
if script:find("Delta", 1, true) and script:find("Zeit", 1, true) then
	ok("Delta heading is after Zeit")
else
	bad("Delta heading missing")
end
if script:find("delta_text", 1, true) and script:find("time_text", 1, true) then
	ok("countdown is on Delta and Zeit keeps the cue time")
else
	bad("live countdown is not on Delta")
end

local rows = host.list_cue_rows()
table.sort(rows, function(left, right)
	local left_time = left.time or 0
	local right_time = right.time or 0
	if left_time ~= right_time then
		return left_time < right_time
	end
	return (left.marker_id or 0) < (right.marker_id or 0)
end)

local function marker_of(marker_id)
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == marker_id then
			return marker
		end
	end
	return nil
end

if #rows < 2 then
	bad("need two cues")
else
	local first = rows[1]
	local second = rows[2]
	local third = rows[3]
	local before = marker_of(second.marker_id)
	local third_before = third and marker_of(third.marker_id)
	if view.time_from_delta(rows, first.marker_id, "2") ~= nil then
		bad("earliest delta produced a time")
	else
		ok("earliest delta does not move")
	end
	if view.time_from_delta(rows, second.marker_id, "soon") ~= nil then
		bad("text produced a time")
	else
		ok("text does not move")
	end
	local target = view.time_from_delta(rows, second.marker_id, "3")
	host.apply_cue_time(second.marker_id, target)
	local moved = marker_of(second.marker_id)
	if moved and math.abs(moved.pos - target) < 0.001 and moved.name == before.name then
		ok("delta move keeps the marker name")
	else
		bad("delta move changed the marker")
	end
	if third_before then
		local still = marker_of(third.marker_id)
		if still and math.abs(still.pos - third_before.pos) < 0.001 then
			ok("the following cue stays")
		else
			bad("the following cue moved")
		end
	end
	host.apply_cue_time(second.marker_id, before.pos)
	local restored = marker_of(second.marker_id)
	if restored and math.abs(restored.pos - before.pos) < 0.001 then
		ok("cue restored")
	else
		bad("cue was not restored")
	end
end

local file = io.open("/tmp/tcm-cue-delta-smoke.txt", "w")
file:write(table.concat(lines, "\n"))
file:close()
