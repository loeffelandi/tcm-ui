-- Hours:minutes:seconds:frames for the workspace readout.
-- An unset or non-positive frame rate uses 30.

local function fps_or_default(fps)
	if type(fps) ~= "number" or fps <= 0 then
		return 30
	end
	return fps
end

local function format(seconds, fps)
	local rate = math.floor(fps_or_default(fps) + 0.5)
	if type(seconds) ~= "number" or seconds < 0 then
		seconds = 0
	end
	local total = math.floor(seconds * rate + 1e-4)
	local frames = total % rate
	local whole = math.floor(total / rate)
	local secs = whole % 60
	local mins = math.floor(whole / 60) % 60
	local hours = math.floor(whole / 3600)
	return string.format("%02d:%02d:%02d:%02d", hours, mins, secs, frames)
end

local function fit(start_at, length, position)
	if position < start_at then
		return position, length
	end
	if position > start_at + length then
		return position - length, length
	end
	return start_at, length
end

return {
	format = format,
	fit = fit,
	fps_or_default = fps_or_default,
}
