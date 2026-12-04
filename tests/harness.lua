-- Shared assertions for tests discovered by scripts/check.sh.

local harness = {}
local failures = 0

function harness.fail(message)
	failures = failures + 1
	io.stderr:write(message .. "\n")
end

function harness.eq(actual, expected, message)
	if actual ~= expected then
		harness.fail(message .. ": expected " .. string.format("%q", tostring(expected)) .. ", got " .. string.format("%q", tostring(actual)))
	end
end

function harness.ok()
	if failures > 0 then
		io.stderr:write(failures .. " failed\n")
		os.exit(1)
	end
	local info = debug.getinfo(2, "S")
	local source = info and info.source or "test"
	if source:sub(1, 1) == "@" then
		source = source:sub(2)
	end
	source = source:gsub("\\", "/")
	local name = source:match("([^/]+)$") or source
	print("ok " .. name)
end

return harness
