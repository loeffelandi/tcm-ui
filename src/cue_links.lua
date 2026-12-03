-- Classifies cue items against project markers.
-- The first item in track order owns a marker id. A later item with that id is a duplicate.

local function classify(items, markers)
	local present = {}
	for _, marker in ipairs(markers or {}) do
		if marker.id ~= nil then
			present[marker.id] = true
		end
	end
	local claimed = {}
	local linked = {}
	local missing = {}
	local without_id = {}
	local shared = {}
	local duplicates = 0
	for _, item in ipairs(items or {}) do
		local id = item.marker_id
		if id == nil then
			without_id[#without_id + 1] = item
		elseif claimed[id] then
			duplicates = duplicates + 1
			shared[id] = true
		elseif present[id] then
			claimed[id] = true
			item.link = "ok"
			linked[#linked + 1] = item
		else
			claimed[id] = true
			item.link = "missing"
			missing[#missing + 1] = item
		end
	end
	return {
		linked = linked,
		missing = missing,
		duplicates = duplicates,
		without_id = without_id,
		shared = shared,
	}
end

return {
	classify = classify,
}
