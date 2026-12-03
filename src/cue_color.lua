-- The color a cue shows: its own color, or the executor color when it has none.

local function shown(cue_color, executor_color)
	if type(cue_color) == "number" and cue_color ~= 0 then
		return cue_color
	end
	if type(executor_color) ~= "number" then
		return 0
	end
	return executor_color
end

return {
	shown = shown,
}
