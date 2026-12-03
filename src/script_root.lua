-- Repository root for scripts REAPER loads from this checkout.
-- The path may use slashes or backslashes.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
	source = source:sub(2)
end
source = source:gsub("\\", "/")
local src_dir = source:match("^(.*)/") or "."
local root = src_dir:match("^(.*)/[^/]+$")
if not root or root == "" then
	root = "."
end
local probe = io.open(root .. "/src/reaper_host.lua", "r")
if not probe then
	return nil
end
probe:close()
return root
