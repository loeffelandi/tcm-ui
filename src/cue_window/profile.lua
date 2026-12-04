-- Ring buffer of frame segments. One layout keeps 300 samples.

local CAPACITY = 300
local SEGMENTS = { "index", "clashes", "draw", "tail", "total" }
local LAYOUTS = { "liste", "neben", "tabs" }

local function new()
	return { layouts = {} }
end

local function bucket(store, layout)
	local found = store.layouts[layout]
	if not found then
		found = { count = 0, next_slot = 1, samples = {} }
		store.layouts[layout] = found
	end
	return found
end

local function push(store, layout, segments)
	local found = bucket(store, layout)
	found.samples[found.next_slot] = segments
	found.next_slot = found.next_slot + 1
	if found.next_slot > CAPACITY then
		found.next_slot = 1
	end
	if found.count < CAPACITY then
		found.count = found.count + 1
	end
end

local function percentile(values, portion)
	if #values < 1 then
		return nil
	end
	table.sort(values)
	local rank = math.ceil(portion * #values)
	if rank < 1 then
		rank = 1
	end
	if rank > #values then
		rank = #values
	end
	return values[rank]
end

local function summary(store, layout)
	local found = store.layouts[layout]
	if not found or found.count < 1 then
		return nil
	end
	local result = {}
	for _, name in ipairs(SEGMENTS) do
		local values = {}
		for index = 1, found.count do
			values[index] = found.samples[index][name]
		end
		result[name] = {
			p50 = percentile(values, 0.50),
			p95 = percentile(values, 0.95),
		}
	end
	return result
end

local function report(store)
	local lines = { "cue window frame" }
	for _, layout in ipairs(LAYOUTS) do
		local stats = summary(store, layout)
		if stats then
			for _, name in ipairs(SEGMENTS) do
				local row = stats[name]
				lines[#lines + 1] = string.format(
					"%s %s p50 %.3f ms p95 %.3f ms",
					layout,
					name,
					(row.p50 or 0) * 1000,
					(row.p95 or 0) * 1000
				)
			end
		end
	end
	return table.concat(lines, "\n")
end

return {
	new = new,
	push = push,
	summary = summary,
	report = report,
	capacity = CAPACITY,
}
