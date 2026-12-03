-- Decides which cues the list shows, which one playback has reached, and the countdown.

local function match_at(text, query)
	local source = tostring(text or "")
	local needle = tostring(query or "")
	if needle == "" then
		return nil
	end
	local start = source:lower():find(needle:lower(), 1, true)
	if not start then
		return nil
	end
	return { start = start, length = #needle }
end

local function hit_for(cue, query)
	if tostring(query or "") == "" then
		return nil
	end
	for _, field in ipairs({ "folder", "cue_number", "cue_name", "command" }) do
		local found = match_at(cue[field], query)
		if found then
			found.field = field
			return found
		end
	end
	return nil
end

local function copy_row(cue, hit)
	local row = {}
	for key, value in pairs(cue) do
		row[key] = value
	end
	row.hit = hit
	return row
end

local function on_track(cue, track)
	if (cue.subtrack or "") ~= "" then
		return cue.subtrack == track
	end
	return (cue.folder or "") == track
end

local function visible(cues, query, filter_on, executor, track_on, track)
	local rows = {}
	local limit_folder = filter_on and executor and executor ~= ""
	local limit_track = track_on and track and track ~= ""
	for _, cue in ipairs(cues or {}) do
		local hit = hit_for(cue, query)
		local query_ok = tostring(query or "") == "" or hit ~= nil
		local folder_ok = not limit_folder or (cue.folder or "") == executor
		local track_ok = not limit_track or on_track(cue, track)
		if query_ok and folder_ok and track_ok then
			rows[#rows + 1] = copy_row(cue, hit)
		end
	end
	return rows
end

local function last_played(cues, position)
	local marked = nil
	local best = nil
	for _, cue in ipairs(cues or {}) do
		local time = tonumber(cue.time)
		if time and time <= position and (best == nil or time >= best) then
			best = time
			marked = cue.marker_id
		end
	end
	return marked
end

local function time_text(cue, position, live, marked_id)
	local time = tonumber(cue.time) or 0
	return string.format("%.3f", time)
end

local function fade_remaining(cue, position, live)
	if not live then
		return nil
	end
	local time = tonumber(cue and cue.time)
	local fade = tonumber(cue and cue.fade)
	if not time or not fade or fade <= 0 then
		return nil
	end
	if position < time or position >= time + fade then
		return nil
	end
	return (position - time) / fade
end

local function select_all(rows)
	local chosen = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= nil then
			chosen[row.marker_id] = true
		end
	end
	return chosen
end

local function deselect_all()
	return {}
end

local function header_state(rows, selected)
	local any = false
	local all = true
	local count = 0
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= nil then
			count = count + 1
			if selected and selected[row.marker_id] then
				any = true
			else
				all = false
			end
		end
	end
	if count == 0 or not any then
		return "none"
	end
	if all then
		return "all"
	end
	return "mixed"
end

local function header_toggle(rows, selected)
	local next_selected = {}
	for id, on in pairs(selected or {}) do
		if on then
			next_selected[id] = true
		end
	end
	if header_state(rows, selected) == "all" then
		for _, row in ipairs(rows or {}) do
			if row.marker_id ~= nil then
				next_selected[row.marker_id] = nil
			end
		end
		return next_selected
	end
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= nil then
			next_selected[row.marker_id] = true
		end
	end
	return next_selected
end

local function folders(rows)
	local seen = {}
	local names = {}
	for _, row in ipairs(rows or {}) do
		local name = row.folder or ""
		if name ~= "" and not seen[name] then
			seen[name] = true
			names[#names + 1] = name
		end
	end
	return names
end

local function for_folder(rows, folder)
	local chosen = {}
	for _, row in ipairs(rows or {}) do
		if (row.folder or "") == folder then
			chosen[#chosen + 1] = row
		end
	end
	return chosen
end

local function by_time(cues)
	local rows = {}
	for _, cue in ipairs(cues or {}) do
		rows[#rows + 1] = cue
	end
	table.sort(rows, function(left, right)
		local left_time = left.time or 0
		local right_time = right.time or 0
		if left_time ~= right_time then
			return left_time < right_time
		end
		return (left.marker_id or 0) < (right.marker_id or 0)
	end)
	return rows
end

local function neighbor(cues, marker_id, mode)
	local rows = by_time(cues)
	for index, cue in ipairs(rows) do
		if cue.marker_id == marker_id then
			if mode == "next" then
				return rows[index + 1]
			end
			if index == 1 then
				return nil
			end
			return rows[index - 1]
		end
	end
	return nil
end

local function cue_time(cues, marker_id)
	for _, cue in ipairs(by_time(cues)) do
		if cue.marker_id == marker_id then
			return cue.time or 0
		end
	end
	return 0
end

local function gap_text(cues, marker_id, mode)
	local other = neighbor(cues, marker_id, mode)
	if not other then
		return ""
	end
	local time = cue_time(cues, marker_id)
	if mode == "next" then
		return string.format("%.3f", (other.time or 0) - time)
	end
	return string.format("%.3f", time - (other.time or 0))
end

local function delta_text(cues, marker_id, position, live, mode)
	if live then
		for _, cue in ipairs(cues or {}) do
			if cue.marker_id == marker_id then
				local time = tonumber(cue.time)
				if time and time > position then
					return string.format("-%.1fs", time - position)
				end
				break
			end
		end
	end
	return gap_text(cues, marker_id, mode)
end

local function time_from_delta(cues, marker_id, text, mode)
	local other = neighbor(cues, marker_id, mode)
	if not other then
		return nil
	end
	local delta = tonumber(text)
	if delta == nil then
		return nil
	end
	if mode == "next" then
		return (other.time or 0) - delta
	end
	return (other.time or 0) + delta
end

local function folder_of(rows, marker_id)
	for _, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			return row.folder or ""
		end
	end
	return ""
end

return {
	visible = visible,
	last_played = last_played,
	time_text = time_text,
	fade_remaining = fade_remaining,
	select_all = select_all,
	deselect_all = deselect_all,
	header_state = header_state,
	header_toggle = header_toggle,
	folders = folders,
	for_folder = for_folder,
	folder_of = folder_of,
	gap_text = gap_text,
	delta_text = delta_text,
	time_from_delta = time_from_delta,
}
