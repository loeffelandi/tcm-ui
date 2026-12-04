-- Plans a cue move onto an executor track or a new child track.
-- This module does not call the host. The host applies the plan.

local editor = require("cue_editor")

local MISSING_MARKER = "The marker is missing."
local CUE_GONE = "The cue is gone."
local SHARED_MARKER = "Another cue still uses this marker."
local EXECUTOR_GONE = "The executor is gone."
local TRACK_GONE = "The track is gone."
local NAME_EMPTY = "The track needs a name."
local NAME_TAKEN = "A track with that name already exists."
local MARKER_FAILED = "The marker write failed."

local function trim(value)
	return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

local function depth_of(row)
	return tonumber(row and row.depth) or 0
end

local function collect(tracks, cues)
	local has_cue = {}
	for _, cue in ipairs(cues or {}) do
		local folder = cue.folder or ""
		if folder ~= "" then
			has_cue[folder] = true
		end
	end
	local executors = {}
	local depth = 0
	local current = nil
	for _, row in ipairs(tracks or {}) do
		local delta = depth_of(row)
		if depth <= 0 and delta > 0 then
			current = { name = row.name or "", children = {} }
			executors[#executors + 1] = current
		elseif depth > 0 and current then
			current.children[#current.children + 1] = row.name or ""
		elseif depth <= 0 and has_cue[row.name or ""] then
			executors[#executors + 1] = { name = row.name or "", children = {} }
		end
		depth = depth + delta
		if depth <= 0 then
			current = nil
			if depth < 0 then
				depth = 0
			end
		end
	end
	return executors
end

local function find_executor(tracks, cues, name)
	if name == nil or name == "" then
		return nil
	end
	for _, entry in ipairs(collect(tracks, cues)) do
		if entry.name == name then
			return entry
		end
	end
	return nil
end

local function clean_name(executor, children, raw)
	local name = trim(raw)
	if name == "" then
		return nil, NAME_EMPTY
	end
	if name == executor then
		return nil, NAME_TAKEN
	end
	for _, child in ipairs(children or {}) do
		if child == name then
			return nil, NAME_TAKEN
		end
	end
	return name
end

local function place_child(tracks, executor)
	local start_index = nil
	local depth = 0
	for index, row in ipairs(tracks or {}) do
		local delta = depth_of(row)
		if depth <= 0 and (row.name or "") == executor then
			start_index = index
			break
		end
		depth = depth + delta
		if depth < 0 then
			depth = 0
		end
	end
	if not start_index then
		return nil
	end
	local delta = depth_of(tracks[start_index])
	local insert_after = start_index
	local edits = {}
	if delta <= 0 then
		edits[#edits + 1] = { index = start_index - 1, depth = 1 }
	else
		local running = delta
		local closer = nil
		for index = start_index + 1, #tracks do
			running = running + depth_of(tracks[index])
			if running <= 0 then
				closer = index
				break
			end
		end
		if closer then
			insert_after = closer
			edits[#edits + 1] = { index = closer - 1, depth = depth_of(tracks[closer]) + 1 }
		else
			insert_after = #tracks
		end
	end
	return {
		insert_at = insert_after,
		depth = -1,
		edits = edits,
	}
end

local function track_index(tracks, executor, child)
	child = child or ""
	local depth = 0
	local inside = false
	for index, row in ipairs(tracks or {}) do
		local delta = depth_of(row)
		local name = row.name or ""
		if not inside and depth <= 0 and name == executor and (child == "" or delta <= 0) and child == "" then
			return index - 1
		end
		if not inside and depth <= 0 and delta > 0 and name == executor then
			if child == "" then
				return index - 1
			end
			inside = true
		elseif inside and name == child then
			return index - 1
		end
		depth = depth + delta
		if depth <= 0 then
			inside = false
			if depth < 0 then
				depth = 0
			end
		end
	end
	return nil
end

local function refuse(message)
	return { accepted = false, message = message }
end

local function same_track(cue, executor, child)
	return (cue.folder or "") == executor and (cue.subtrack or "") == child
end

local function plan(request)
	request = request or {}
	local cues = request.cues or {}
	local tracks = request.tracks or {}
	local shared = request.shared or {}
	local targets = request.targets or {}
	local executor = request.executor or ""
	local entry = find_executor(tracks, cues, executor)
	if not entry then
		return refuse(EXECUTOR_GONE)
	end
	local child = request.track or ""
	local created = nil
	local depth_edits = nil
	if request.create then
		local name, message = clean_name(executor, entry.children, request.create.name)
		if not name then
			return refuse(message)
		end
		local placement = place_child(tracks, executor)
		if not placement then
			return refuse(EXECUTOR_GONE)
		end
		created = {
			name = name,
			color = request.create.color or 0,
			insert_at = placement.insert_at,
			depth = placement.depth,
		}
		depth_edits = placement.edits
		child = name
	elseif child == "" or child == executor then
		child = ""
	else
		local found = false
		for _, name in ipairs(entry.children) do
			if name == child then
				found = true
			end
		end
		if not found then
			return refuse(TRACK_GONE)
		end
	end
	local by_id = {}
	for _, cue in ipairs(cues) do
		if cue.marker_id ~= nil then
			local list = by_id[cue.marker_id]
			if not list then
				list = {}
				by_id[cue.marker_id] = list
			end
			list[#list + 1] = cue
		end
	end
	local seen = {}
	local moves = {}
	for index = 1, #targets do
		local id = targets[index]
		if id == nil or type(id) ~= "number" or id < 0 then
			return refuse(MISSING_MARKER)
		end
		if not seen[id] then
			seen[id] = true
			local rows = by_id[id]
			local cue = rows and rows[1]
			if not cue then
				return refuse(CUE_GONE)
			end
			if cue.link == "missing" then
				return refuse(MISSING_MARKER)
			end
			if cue.item == nil then
				return refuse(CUE_GONE)
			end
			if shared[id] or #rows > 1 then
				return refuse(SHARED_MARKER)
			end
			if not same_track(cue, executor, child) then
				local name = nil
				if (cue.folder or "") ~= executor then
					local edited = editor.edit_fields(cue, { executor = executor }, id, cue.marker_name or "", request.dialect)
					if not edited.accepted then
						return refuse(MARKER_FAILED)
					end
					name = edited.name
				end
			moves[#moves + 1] = {
				marker_id = id,
				item = cue.item,
				time = cue.time,
				name = name,
			}
			end
		end
	end
	if #moves == 0 and not created then
		return { accepted = true, noop = true, moves = {} }
	end
	return {
		accepted = true,
		noop = false,
		executor = executor,
		track = child,
		moves = moves,
		create = created,
		depth_edits = depth_edits,
	}
end

return {
	collect = collect,
	clean_name = clean_name,
	place_child = place_child,
	track_index = track_index,
	plan = plan,
	missing_marker = MISSING_MARKER,
	cue_gone = CUE_GONE,
	shared_marker = SHARED_MARKER,
	executor_gone = EXECUTOR_GONE,
	track_gone = TRACK_GONE,
	name_empty = NAME_EMPTY,
	name_taken = NAME_TAKEN,
	marker_failed = MARKER_FAILED,
}
