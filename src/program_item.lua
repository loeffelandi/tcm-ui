-- Chooses the show waveform from plain item records.
-- A timecode item is transport and is never the program.

local function is_timecode_track(name)
	if type(name) ~= "string" then
		return false
	end
	if name:sub(1, 2) == "TC" then
		return true
	end
	return name:find("%f[%w]LTC%f[%W]") ~= nil
end

local function find_id(items, id)
	for _, item in ipairs(items) do
		if item.id == id then
			return item
		end
	end
	return nil
end

local function automatic(items)
	for _, item in ipairs(items) do
		if item.video and not is_timecode_track(item.track) then
			return item
		end
	end
	return nil
end

local function resolve(items, manual_id)
	if manual_id ~= nil then
		local chosen = find_id(items, manual_id)
		if chosen and not is_timecode_track(chosen.track) then
			return chosen
		end
	end
	return automatic(items)
end

-- Returns the manual id to keep, and whether the request was accepted.
local function accept(items, manual_id, requested_id)
	local requested = find_id(items, requested_id)
	if not requested or is_timecode_track(requested.track) then
		return manual_id, false
	end
	return requested_id, true
end

return {
	is_timecode_track = is_timecode_track,
	resolve = resolve,
	accept = accept,
}
