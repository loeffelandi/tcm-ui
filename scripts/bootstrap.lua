-- Finds the repository root from this file and puts src/ on package.path.
-- Entry scripts load it with dofile, using a path next to themselves.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
	source = source:sub(2)
end
source = source:gsub("\\", "/")
local dir = source:match("^(.*)/") or "."
for _ = 1, 8 do
	local probe = io.open(dir .. "/src/reaper_host.lua", "r")
	if probe then
		probe:close()
		package.path = dir .. "/src/?.lua;" .. package.path
		return dir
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
return nil
