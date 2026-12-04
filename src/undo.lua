-- One undo block around a change. The block closes on every path.

local function run(api, label, fn)
	api.Undo_BeginBlock()
	local ok, result = pcall(fn)
	api.Undo_EndBlock(label, -1)
	return ok, result
end

return {
	run = run,
}
