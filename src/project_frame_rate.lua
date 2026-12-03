-- Maps a project frame rate of 25 or 30 onto the two values the host writes.

local PRESET = {
	[25] = 2,
	[30] = 5,
}

local function plan(rate)
	local preset = PRESET[rate]
	if not preset then
		return nil
	end
	return { base = rate, preset = preset, drop = 0 }
end

local function display(rate)
	if type(rate) ~= "number" or rate <= 0 then
		return 30
	end
	return rate
end

return {
	plan = plan,
	display = display,
}
