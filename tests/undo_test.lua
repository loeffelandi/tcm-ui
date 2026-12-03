local harness = require("harness")
local eq = harness.eq
local undo = require("undo")

local function api()
	local calls = {}
	return {
		calls = calls,
		Undo_BeginBlock = function()
			calls[#calls + 1] = "begin"
		end,
		Undo_EndBlock = function(label, flags)
			calls[#calls + 1] = "end:" .. tostring(label) .. ":" .. tostring(flags)
		end,
	}, calls
end

local reaper, calls = api()
local ok, result = undo.run(reaper, "TCM Cue", function()
	return "wrote"
end)
eq(ok, true, "a finished change reports ok")
eq(result, "wrote", "the result is returned")
eq(calls[1], "begin", "the block begins")
eq(calls[2], "end:TCM Cue:-1", "the label is forwarded and the block ends")
eq(#calls, 2, "begin and end pair up")

reaper, calls = api()
ok, result = undo.run(reaper, "TCM Cue", function()
	error("boom")
end)
eq(ok, false, "a failing change reports the error")
eq(tostring(result):find("boom", 1, true) ~= nil, true, "the error is returned")
eq(calls[1], "begin", "a failing change still begins")
eq(calls[2], "end:TCM Cue:-1", "a failing change still ends the block")

harness.ok()
