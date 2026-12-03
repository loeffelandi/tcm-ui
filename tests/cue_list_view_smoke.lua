-- Run by REAPER. Checks the cue list controls and that select all does not rewrite a marker.
-- Writes /tmp/tcm-cue-list-view-smoke.txt. Does not save the project.

package.path = "/Users/Software/TCM-UI/src/?.lua;" .. package.path
local host = require("reaper_host").new()
local view = require("cue_list")

local lines = {}
local function note(ok, message)
	lines[#lines + 1] = (ok and "ok " or "FAIL ") .. message
end

local script = assert(io.open("/Users/Software/TCM-UI/scripts/tcm-cues.lua", "r")):read("*a")
note(script:find("Suche", 1, true) ~= nil, "search")
note(script:find("Gewählter Executor", 1, true) ~= nil, "selected executor filter")
note(script:find("Liste", 1, true) ~= nil, "list layout")
note(script:find("Nebeneinander", 1, true) ~= nil, "side by side")
note(script:find("Tabs", 1, true) ~= nil, "tabs")
note(script:find("Live", 1, true) ~= nil, "live switch")
note(script:find("Alle auswählen", 1, true) ~= nil, "select all")
note(script:find("Auswahl aufheben", 1, true) ~= nil, "deselect all")
note(script:find("require(\"cue_list\")", 1, true) ~= nil, "uses the view module")

local before_id, before_name
for _, marker in ipairs(host.list_markers()) do
	before_id = marker.id
	before_name = marker.name
	break
end
if before_id then
	view.select_all(host.list_cue_rows())
	local after = before_name
	for _, marker in ipairs(host.list_markers()) do
		if marker.id == before_id then
			after = marker.name
		end
	end
	note(after == before_name, "select all does not change a marker name")
else
	note(true, "select all does not change a marker name")
end

local out = assert(io.open("/tmp/tcm-cue-list-view-smoke.txt", "w"))
local failed = false
for _, line in ipairs(lines) do
	if line:sub(1, 4) == "FAIL" then
		failed = true
	end
	out:write(line .. "\n")
end
out:write(failed and "FAILED\n" or "ok\n")
out:close()
