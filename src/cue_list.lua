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

local visible_cache

local function visible(cues, query, filter_on, executor, track_on, track, state_count)
	local limit_folder = filter_on and executor and executor ~= ""
	local limit_track = track_on and track and track ~= ""
	if tostring(query or "") == "" and not limit_folder and not limit_track then
		return cues or {}
	end
	local query_text = tostring(query or "")
	local folder_key = limit_folder and executor or ""
	local track_key = limit_track and track or ""
	if visible_cache
		and visible_cache.cues == cues
		and visible_cache.query == query_text
		and visible_cache.folder == folder_key
		and visible_cache.track == track_key
		and visible_cache.state == state_count
	then
		return visible_cache.rows
	end
	local rows = {}
	for _, cue in ipairs(cues or {}) do
		local hit = hit_for(cue, query)
		local query_ok = query_text == "" or hit ~= nil
		local folder_ok = not limit_folder or (cue.folder or "") == executor
		local track_ok = not limit_track or on_track(cue, track)
		if query_ok and folder_ok and track_ok then
			rows[#rows + 1] = copy_row(cue, hit)
		end
	end
	visible_cache = {
		cues = cues,
		query = query_text,
		folder = folder_key,
		track = track_key,
		state = state_count,
		rows = rows,
	}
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

-- One selected cue item is the cue the list follows. Any other selection counts
-- as no follow, including one cue item together with a non-cue item.
local function follow_marker(selected_count, marker_ids)
	if tonumber(selected_count) ~= 1 then
		return nil
	end
	if type(marker_ids) ~= "table" or #marker_ids ~= 1 then
		return nil
	end
	return marker_ids[1]
end

local function frame_rate(fps)
	if type(fps) ~= "number" or fps <= 0 then
		return 30
	end
	return math.floor(fps + 0.5)
end

local function nudge_delta(frames, seconds, fps)
	return (tonumber(frames) or 0) / frame_rate(fps) + (tonumber(seconds) or 0)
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

local function edit_changed(original, text)
	return tostring(original or "") ~= tostring(text or "")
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
		if body:sub(1, 1) == ":" or body:sub(-1) == ":" or body:find("::", 1, true) then
			return nil
		end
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
	if not live or type(position) ~= "number" then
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

local index_slots = {}

local function before_time(left, right)
	local left_time = left.time or 0
	local right_time = right.time or 0
	if left_time ~= right_time then
		return left_time < right_time
	end
	return (left.marker_id or 0) < (right.marker_id or 0)
end

local function already_ordered(rows)
	local previous = nil
	for _, row in ipairs(rows) do
		if previous and not before_time(previous, row) and before_time(row, previous) then
			return false
		end
		previous = row
	end
	return true
end

local function frame_index(rows, fps, state_count)
	local list = rows or {}
	local rate = frame_rate(fps)
	for _, slot in ipairs(index_slots) do
		if slot.rows == list and slot.rate == rate and slot.state == state_count then
			return slot.index
		end
	end
	local ordered = list
	if not already_ordered(ordered) then
		local copy = {}
		for index, row in ipairs(ordered) do
			copy[index] = row
		end
		table.sort(copy, before_time)
		ordered = copy
	end
	local at = {}
	local by_folder = {}
	local folders = {}
	local seen_folder = {}
	local duplicates = {}
	local colors = {}
	for index, row in ipairs(ordered) do
		local id = row.marker_id
		if id ~= nil then
			at[id] = index
		end
		local folder = row.folder or ""
		local list = by_folder[folder]
		if not list then
			list = {}
			by_folder[folder] = list
			if folder ~= "" then
				seen_folder[folder] = true
				folders[#folders + 1] = folder
			end
		end
		list[#list + 1] = row
		if folder ~= "" and colors[folder] == nil then
			colors[folder] = row.executor_color or 0
		end
		local number = row.cue_number or ""
		if number ~= "" then
			local key = folder .. "\0" .. number
			local bucket = duplicates[key]
			if not bucket then
				bucket = {}
				duplicates[key] = bucket
			end
			bucket[#bucket + 1] = { id = id, time = tonumber(row.time) or 0 }
		end
	end
	local built = {
		ordered = ordered,
		at = at,
		duplicates = duplicates,
		folders = folders,
		by_folder = by_folder,
		colors = colors,
		fps = fps,
		duplicate_cache = {},
	}
	index_slots[#index_slots + 1] = {
		rows = list,
		rate = rate,
		state = state_count,
		index = built,
	}
	if #index_slots > 4 then
		table.remove(index_slots, 1)
	end
	return built
end

local function shown_index(full, filtered, fps, state_count)
	if type(full) ~= "table" or filtered == nil or filtered == full.ordered then
		return full
	end
	return frame_index(filtered, fps, state_count)
end

local function resolve_index(value, fps)
	if type(value) == "table" and value.ordered and value.at then
		return value
	end
	return frame_index(value, fps)
end

local function row_of(index, marker_id)
	local place = index.at[marker_id]
	if not place then
		return nil
	end
	return index.ordered[place], place
end

local function neighbor(index, marker_id, mode)
	local _, place = row_of(index, marker_id)
	if not place then
		return nil
	end
	if mode == "next" then
		return index.ordered[place + 1]
	end
	if place == 1 then
		return nil
	end
	return index.ordered[place - 1]
end

local function gap_text(cues, marker_id, mode, fps)
	local index = resolve_index(cues, fps)
	local other = neighbor(index, marker_id, mode)
	if not other then
		return ""
	end
	local cue = row_of(index, marker_id)
	local time = tonumber(cue and cue.time) or 0
	if mode == "next" then
		return clock_text((other.time or 0) - time, fps, true)
	end
	return clock_text(time - (other.time or 0), fps, true)
end

local function countdown_fill(cues, marker_id, position, live)
	if not live or type(position) ~= "number" then
		return nil
	end
	local index = resolve_index(cues)
	local cue = row_of(index, marker_id)
	local time = tonumber(cue and cue.time)
	if not time or time <= position then
		return nil
	end
	local list = index.by_folder[cue.folder or ""] or {}
	local start = 0
	local lo, hi = 1, #list
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local row_time = tonumber(list[mid].time) or 0
		if row_time <= position then
			start = row_time
			lo = mid + 1
		else
			hi = mid - 1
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
	local index = resolve_index(cues, fps)
	if live and type(position) == "number" then
		local cue = row_of(index, marker_id)
		local time = tonumber(cue and cue.time)
		if time and time > position then
			return clock_text(position - time, fps, true)
		end
	end
	return gap_text(index, marker_id, mode, fps)
end

local function time_from_delta(cues, marker_id, text, mode, fps)
	local index = resolve_index(cues, fps)
	local other = neighbor(index, marker_id, mode)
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

local function track_label(folder, subtrack)
	if (subtrack or "") ~= "" then
		return subtrack
	end
	return folder or ""
end

local function share_weight(weights, name)
	local value = type(weights) == "table" and weights[name] or nil
	if type(value) ~= "number" or value <= 0 then
		return 1
	end
	return value
end

local function column_shares(names, weights, total, minimum, gap)
	if type(names) ~= "table" or #names == 0 then
		return {}
	end
	total = tonumber(total) or 0
	if total < 0 then
		total = 0
	end
	minimum = tonumber(minimum) or 0
	if minimum < 0 then
		minimum = 0
	end
	gap = tonumber(gap) or 0
	if gap < 0 then
		gap = 0
	end
	if #names == 1 then
		return { total }
	end
	local usable = total - (#names - 1) * gap
	if usable < 0 then
		usable = 0
	end
	local widths = {}
	if usable < #names * minimum then
		local share = math.floor(usable / #names)
		local used = 0
		for index = 1, #names - 1 do
			widths[index] = share
			used = used + share
		end
		widths[#names] = usable - used
		return widths
	end
	local sum = 0
	for _, name in ipairs(names) do
		sum = sum + share_weight(weights, name)
	end
	local used = 0
	for index, name in ipairs(names) do
		local width = math.floor(share_weight(weights, name) / sum * usable)
		widths[index] = width
		used = used + width
	end
	widths[#names] = widths[#names] + (usable - used)
	local guard = usable
	while guard > 0 do
		local short = nil
		local donor = nil
		for index = 1, #names do
			if widths[index] < minimum and (not short or widths[index] < widths[short]) then
				short = index
			end
			if widths[index] > minimum and (not donor or widths[index] > widths[donor]) then
				donor = index
			end
		end
		if not short or not donor then
			break
		end
		widths[short] = widths[short] + 1
		widths[donor] = widths[donor] - 1
		guard = guard - 1
	end
	return widths
end

local function drag_shares(names, weights, left, pixels, total, minimum, gap)
	local next_weights = {}
	if type(weights) == "table" then
		for key, value in pairs(weights) do
			next_weights[key] = value
		end
	end
	if type(names) ~= "table" then
		return next_weights
	end
	for _, name in ipairs(names) do
		next_weights[name] = share_weight(next_weights, name)
	end
	local index = nil
	for at, name in ipairs(names) do
		if name == left then
			index = at
		end
	end
	local right = index and names[index + 1]
	pixels = tonumber(pixels) or 0
	if not right or pixels == 0 then
		return next_weights
	end
	local widths = column_shares(names, next_weights, total, minimum, gap)
	local count = #names
	local usable = (tonumber(total) or 0) - (count - 1) * (tonumber(gap) or 0)
	if usable < count * (tonumber(minimum) or 0) then
		return next_weights
	end
	local pair = widths[index] + widths[index + 1]
	local floor_px = tonumber(minimum) or 0
	if pair < floor_px * 2 then
		return next_weights
	end
	local left_px = widths[index] + pixels
	if left_px < floor_px then
		left_px = floor_px
	end
	if left_px > pair - floor_px then
		left_px = pair - floor_px
	end
	local pair_weight = next_weights[left] + next_weights[right]
	next_weights[left] = pair_weight * left_px / pair
	next_weights[right] = pair_weight * (pair - left_px) / pair
	return next_weights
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
		if prev ~= nil then
			return prev + (time - prev) / 2
		end
		return time - 1
	end
	local nxt = rows[index + 1] and tonumber(rows[index + 1].time) or nil
	if nxt ~= nil and nxt > time then
		return time + (nxt - time) / 2
	end
	return time + 1
end

local function duplicate_times(rows, marker_id)
	local index = resolve_index(rows)
	local cache = index.duplicate_cache
	if cache and cache[marker_id] then
		return cache[marker_id]
	end
	local cue = row_of(index, marker_id)
	local times = {}
	if cue and (cue.cue_number or "") ~= "" then
		local bucket = index.duplicates[(cue.folder or "") .. "\0" .. cue.cue_number] or {}
		for _, item in ipairs(bucket) do
			if item.id ~= marker_id then
				times[#times + 1] = item.time
			end
		end
	end
	if cache then
		cache[marker_id] = times
	end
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

local function frame_number(seconds, fps)
	local rate = frame_rate(fps)
	local value = tonumber(seconds) or 0
	local total = math.floor(math.abs(value) * rate + 1e-4)
	if value < 0 then
		return -total
	end
	return total
end

local function time_clashes_build(rows, fps)
	local groups = {}
	for _, row in ipairs(rows or {}) do
		local folder = row.folder
		if folder ~= nil and folder ~= "" then
			local time = tonumber(row.time) or 0
			local key = folder .. "\0" .. frame_number(time, fps)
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

local clash_cache

local function time_clashes(rows, fps, state_count, live)
	local rate = frame_rate(fps)
	local live_flag = live and true or false
	if clash_cache
		and clash_cache.rows == rows
		and clash_cache.rate == rate
		and clash_cache.state == state_count
		and clash_cache.live == live_flag
	then
		return clash_cache.clashes
	end
	local clashes = time_clashes_build(rows, fps)
	clash_cache = {
		rows = rows,
		rate = rate,
		state = state_count,
		live = live_flag,
		clashes = clashes,
	}
	return clashes
end

local display_cache = { state = nil, rate = nil, rows = {} }
local format_count = 0

local function display_slot(marker_id, state_count, rate)
	if display_cache.state ~= state_count or display_cache.rate ~= rate then
		display_cache = { state = state_count, rate = rate, rows = {} }
	end
	local slot = display_cache.rows[marker_id]
	if not slot then
		slot = {}
		display_cache.rows[marker_id] = slot
	end
	return slot
end

local function remember(marker_id, field, state_count, rate, produce)
	local slot = display_slot(marker_id, state_count, rate)
	local stored = slot[field]
	if stored ~= nil then
		return stored
	end
	format_count = format_count + 1
	stored = produce()
	slot[field] = stored
	return stored
end

local function display_time(row, fps, state_count)
	local rate = frame_rate(fps)
	return remember(row and row.marker_id, "time", state_count, rate, function()
		return time_text(row, fps)
	end)
end

local function display_delta(rows, marker_id, position, live, mode, fps, state_count)
	local rate = frame_rate(fps)
	local field = "delta:" .. tostring(mode or "")
	if live then
		field = field .. ":" .. tostring(frame_number(position, fps))
	end
	return remember(marker_id, field, state_count, rate, function()
		return delta_text(rows, marker_id, position, live, mode, fps)
	end)
end

local function display_plain(row, field, state_count, fps)
	local rate = frame_rate(fps)
	return remember(row and row.marker_id, field, state_count, rate, function()
		return tostring(row and row[field] or "")
	end)
end

local function reset_display()
	display_cache = { state = nil, rate = nil, rows = {} }
	format_count = 0
end

local function fade_active(rows, marker_id, position)
	if marker_id == nil then
		return false
	end
	for _, row in ipairs(rows or {}) do
		if row.marker_id == marker_id then
			return fade_remaining(row, position, true) ~= nil
		end
	end
	return false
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
	frame_index = frame_index,
	shown_index = shown_index,
	last_played = last_played,
	follow_marker = follow_marker,
	nudge_delta = nudge_delta,
	time_text = time_text,
	edit_changed = edit_changed,
	parse_clock = parse_clock,
	fade_remaining = fade_remaining,
	select_all = select_all,
	first_shown = first_shown,
	folders = folders,
	for_folder = for_folder,
	folder_of = folder_of,
	executor_label = executor_label,
	track_label = track_label,
	column_shares = column_shares,
	drag_shares = drag_shares,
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
	display_time = display_time,
	display_delta = display_delta,
	display_plain = display_plain,
	reset_display = reset_display,
	format_count = function()
		return format_count
	end,
	fade_active = fade_active,
	color_menu = color_menu,
	gap_text = gap_text,
	delta_text = delta_text,
	countdown_fill = countdown_fill,
	time_from_delta = time_from_delta,
}
