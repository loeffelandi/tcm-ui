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

local function frame_rate(fps)
	if type(fps) ~= "number" or fps <= 0 then
		return 30
	end
	return math.floor(fps + 0.5)
end

local function clock_text(seconds, fps, trim)
	local rate = frame_rate(fps)
	local value = tonumber(seconds) or 0
	local negative = value < 0
	local total = math.floor(math.abs(value) * rate + 1e-4)
	local frames = total % rate
	local whole = math.floor(total / rate)
	local secs = whole % 60
	local mins = math.floor(whole / 60) % 60
	local hours = math.floor(whole / 3600)
	local fields = {
		string.format("%02d", hours),
		string.format("%02d", mins),
		string.format("%02d", secs),
		string.format("%02d", frames),
	}
	local start = 1
	if trim then
		while start < 3 and fields[start] == "00" do
			start = start + 1
		end
	end
	local text = table.concat(fields, ":", start)
	if negative then
		return "-" .. text
	end
	return text
end

local function parse_clock(text, fps)
	local number = tonumber(text)
	if number then
		return number
	end
	if type(text) ~= "string" then
		return nil
	end
	local sign, body = text:match("^%s*([+-]?)%s*(.-)%s*$")
	if not body or body == "" then
		return nil
	end
	local hours, mins, secs, frames = 0, 0, 0, 0
	if body:find(":", 1, true) then
		local fields = {}
		for part in body:gmatch("[^:]+") do
			if not part:match("^%d+$") then
				return nil
			end
			fields[#fields + 1] = tonumber(part)
		end
		if #fields == 4 then
			hours, mins, secs, frames = fields[1], fields[2], fields[3], fields[4]
		elseif #fields == 3 then
			mins, secs, frames = fields[1], fields[2], fields[3]
		elseif #fields == 2 then
			secs, frames = fields[1], fields[2]
		else
			return nil
		end
	else
		local found = false
		local rank = { h = 1, m = 2, s = 3, f = 4 }
		local last = 0
		for value, unit in body:gmatch("(%d+)([hmsf])") do
			local place = rank[unit]
			if not place or place <= last then
				return nil
			end
			last = place
			found = true
			local amount = tonumber(value)
			if unit == "h" then
				hours = amount
			elseif unit == "m" then
				mins = amount
			elseif unit == "s" then
				secs = amount
			else
				frames = amount
			end
		end
		if not found or body:gsub("%d+[hmsf]", ""):gsub("%s", "") ~= "" then
			return nil
		end
	end
	local seconds = hours * 3600 + mins * 60 + secs + frames / frame_rate(fps)
	if sign == "-" then
		return -seconds
	end
	return seconds
end

local function time_text(cue, fps)
	return clock_text(tonumber(cue and cue.time) or 0, fps)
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

local function first_shown(rows)
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= nil then
			return row.marker_id
		end
	end
	return nil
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

local function gap_text(cues, marker_id, mode, fps)
	local other = neighbor(cues, marker_id, mode)
	if not other then
		return ""
	end
	local time = cue_time(cues, marker_id)
	if mode == "next" then
		return clock_text((other.time or 0) - time, fps, true)
	end
	return clock_text(time - (other.time or 0), fps, true)
end

local function countdown_fill(cues, marker_id, position, live)
	if not live then
		return nil
	end
	local rows = by_time(cues)
	local cue
	for _, row in ipairs(rows) do
		if row.marker_id == marker_id then
			cue = row
			break
		end
	end
	local time = tonumber(cue and cue.time)
	if not time or time <= position then
		return nil
	end
	local folder = cue.folder or ""
	local start = 0
	for _, row in ipairs(rows) do
		local row_time = tonumber(row.time) or 0
		if (row.folder or "") == folder and row_time <= position and row_time > start then
			start = row_time
		end
	end
	local span = time - start
	if span <= 0 then
		return 1
	end
	local filled = (position - start) / span
	if filled < 0 then
		return 0
	end
	if filled > 1 then
		return 1
	end
	return filled
end

local function delta_text(cues, marker_id, position, live, mode, fps)
	if live then
		for _, cue in ipairs(cues or {}) do
			if cue.marker_id == marker_id then
				local time = tonumber(cue.time)
				if time and time > position then
					return clock_text(position - time, fps, true)
				end
				break
			end
		end
	end
	return gap_text(cues, marker_id, mode, fps)
end

local function time_from_delta(cues, marker_id, text, mode, fps)
	local other = neighbor(cues, marker_id, mode)
	if not other then
		return nil
	end
	local delta = parse_clock(text, fps)
	if delta == nil then
		return nil
	end
	if mode == "next" then
		return (other.time or 0) - delta
	end
	return (other.time or 0) + delta
end

local function executor_label(folder, subtrack)
	local name = folder or ""
	if (subtrack or "") ~= "" then
		return name .. "/" .. subtrack
	end
	return name
end

local function color_menu(folder, subtrack)
	local name = folder or ""
	if name == "" then
		return {}
	end
	local names = { name }
	if (subtrack or "") ~= "" then
		names[#names + 1] = subtrack
	end
	return names
end

local function color_set(color)
	return type(color) == "number" and color ~= 0
end

local function gradient_band(width)
	local span = tonumber(width) or 0
	local band = span / 4
	local left = (span - band) / 2
	return left, left + band
end

local function executor_fill(executor_color, track_color, subtrack)
	local executor_set = color_set(executor_color)
	local track_set = color_set(track_color)
	if (subtrack or "") == "" then
		if executor_set then
			return "executor"
		end
		if track_set then
			return "track"
		end
		return "none"
	end
	if executor_set and track_set then
		return "split"
	end
	if executor_set then
		return "executor"
	end
	if track_set then
		return "track"
	end
	return "none"
end

local function apply_click(rows, selected, anchor, marker_id, gesture)
	if gesture == "command" then
		local copy = {}
		for id, on in pairs(selected or {}) do
			if on then
				copy[id] = true
			end
		end
		if copy[marker_id] then
			copy[marker_id] = nil
		else
			copy[marker_id] = true
		end
		return copy, anchor
	end
	if gesture == "shift" and anchor ~= nil then
		local first, last
		for index, row in ipairs(rows or {}) do
			if row.marker_id == anchor then
				first = index
			end
			if row.marker_id == marker_id then
				last = index
			end
		end
		if first and last then
			if first > last then
				first, last = last, first
			end
			local copy = {}
			for index = first, last do
				local id = rows[index].marker_id
				if id then
					copy[id] = true
				end
			end
			return copy, anchor
		end
	end
	return { [marker_id] = true }, marker_id
end

local function menu_targets(rows, selected, marker_id)
	if not (selected and selected[marker_id]) then
		return { marker_id }
	end
	local ids = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id and selected[row.marker_id] then
			ids[#ids + 1] = row.marker_id
		end
	end
	if #ids < 2 then
		return { marker_id }
	end
	return ids
end

local function row_tint(column, cue_color)
	if column == "Executor" or column == "Time" or column == "Delta" then
		return false
	end
	return type(cue_color) == "number" and cue_color ~= 0
end

local function insert_time(rows, marker_id, place)
	local index, time
	for at, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			index = at
			time = tonumber(row.time) or 0
			break
		end
	end
	if not index then
		return nil
	end
	if place == "above" then
		local prev = index > 1 and tonumber(rows[index - 1].time) or nil
		if prev ~= nil and prev < time then
			return prev + (time - prev) / 2
		end
		return math.max(0, time - 1)
	end
	local nxt = rows[index + 1] and tonumber(rows[index + 1].time) or nil
	if nxt ~= nil and nxt > time then
		return time + (nxt - time) / 2
	end
	return time + 1
end

local function duplicate_times(rows, marker_id)
	local cue
	for _, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			cue = row
		end
	end
	if not cue or (cue.cue_number or "") == "" then
		return {}
	end
	local times = {}
	for _, row in ipairs(rows or {}) do
		if row.marker_id ~= marker_id and (row.folder or "") == (cue.folder or "") and (row.cue_number or "") == cue.cue_number then
			times[#times + 1] = tonumber(row.time) or 0
		end
	end
	table.sort(times)
	return times
end

local function missing_number(cue)
	if not cue or (cue.cue_number or "") ~= "" then
		return false
	end
	local command = cue.command or ""
	return command ~= "Off" and command ~= "Kill"
end

local function missing_tip()
	return "Cue number is missing"
end

local function duplicate_tip(number, times, fps)
	local parts = {}
	for _, time in ipairs(times or {}) do
		parts[#parts + 1] = clock_text(time, fps)
	end
	local listed = parts[1] or ""
	if #parts == 2 then
		listed = parts[1] .. " and " .. parts[2]
	elseif #parts > 2 then
		local last = parts[#parts]
		parts[#parts] = nil
		listed = table.concat(parts, ", ") .. ", and " .. last
	end
	return "Cue number " .. tostring(number or "") .. " also appears on this executor at " .. listed
end

local function frame_index(seconds, fps)
	local rate = frame_rate(fps)
	local value = tonumber(seconds) or 0
	local total = math.floor(math.abs(value) * rate + 1e-4)
	if value < 0 then
		return -total
	end
	return total
end

local function time_clashes(rows, fps)
	local groups = {}
	for _, row in ipairs(rows or {}) do
		local folder = row.folder
		if folder ~= nil and folder ~= "" then
			local time = tonumber(row.time) or 0
			local key = folder .. "\0" .. frame_index(time, fps)
			local group = groups[key]
			if not group then
				groups[key] = {
					executor = folder,
					time = time,
					clock = clock_text(time, fps),
					count = 1,
				}
			else
				group.count = group.count + 1
				if time < group.time then
					group.time = time
				end
			end
		end
	end
	local clashes = {}
	for _, group in pairs(groups) do
		if group.count >= 2 then
			clashes[#clashes + 1] = {
				executor = group.executor,
				time = group.time,
				clock = group.clock,
			}
		end
	end
	table.sort(clashes, function(left, right)
		if left.time == right.time then
			return left.executor < right.executor
		end
		return left.time < right.time
	end)
	return clashes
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
	parse_clock = parse_clock,
	fade_remaining = fade_remaining,
	select_all = select_all,
	first_shown = first_shown,
	folders = folders,
	for_folder = for_folder,
	folder_of = folder_of,
	executor_label = executor_label,
	executor_fill = executor_fill,
	gradient_band = gradient_band,
	apply_click = apply_click,
	menu_targets = menu_targets,
	row_tint = row_tint,
	insert_time = insert_time,
	duplicate_times = duplicate_times,
	duplicate_tip = duplicate_tip,
	missing_number = missing_number,
	missing_tip = missing_tip,
	time_clashes = time_clashes,
	color_menu = color_menu,
	gap_text = gap_text,
	delta_text = delta_text,
	countdown_fill = countdown_fill,
	time_from_delta = time_from_delta,
}
