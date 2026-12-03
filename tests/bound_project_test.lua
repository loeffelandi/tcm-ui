local harness = require("harness")
local eq = harness.eq
local fake = require("fake_reaper")
local hostmod = require("reaper_host")

local reaper = fake.new()
_G.reaper = reaper
local active = "bound"
function reaper.EnumProjects(index)
	if index == -1 then
		return active
	end
	if index == 0 then
		return "bound", "/shows/Mr24.RPP"
	end
	return nil
end

local host = hostmod.new()
host.bind_project("bound", "Mr24.RPP")
eq(host.bound_label(), "Mr24.RPP", "the window names its project")
eq(host.allows_write(), true, "the bound project accepts writes")
eq(host.add_marker(1, "{Main} 1", 0) ~= nil, true, "a write lands on the bound project")

active = "other"
eq(host.project_matches(), false, "another tab is not the bound project")
eq(host.allows_write(), false, "another tab refuses writes")
local before = #host.list_markers()
eq(host.add_marker(2, "{Main} 2", 0), nil, "a refused write adds no marker")
eq(#host.list_markers(), before, "the bound project stays unchanged")

host.permit_flush(true)
eq(host.allows_write(), true, "a pending edit can still reach the bound project")
host.permit_flush(false)
eq(host.allows_write(), false, "the lock returns after the flush")

active = "bound"
eq(host.allows_write(), true, "editing returns with the bound project")

harness.ok()
