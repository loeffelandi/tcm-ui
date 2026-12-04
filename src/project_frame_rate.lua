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

local function warning(rate)
	if type(rate) ~= "number" or rate <= 0 or PRESET[rate] then
		return nil
	end
	local nearest = math.floor(rate + 0.5)
	return string.format("Hinweis: Projekt hat %g fps; die Timecode-Anzeige nutzt %d fps und unterstützt kein Drop-Frame.", rate, nearest)
end

return {
	plan = plan,
	display = display,
	warning = warning,
}
