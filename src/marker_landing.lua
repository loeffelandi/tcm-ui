-- Plans items for existing project markers and time-only marker updates.
-- The marker name stays as stored. Items land on the executor folder track.

local syntax = require("marker_syntax")

local function linked(ids, marker_id)
	for _, id in ipairs(ids or {}) do
		if id == marker_id then
			return true
		end
	end
	return false
end

local function marker_id(id)
	return type(id) == "number" and id > 0
end

local function plan(folders, markers, linked_ids)
	local names = {}
	local known = {}
	for _, folder in ipairs(folders or {}) do
		local name = folder.name or ""
		if name ~= "" and not known[name] then
			known[name] = true
			names[#names + 1] = name
		end
	end
	local pending = {}
	for _, marker in ipairs(markers or {}) do
		if marker_id(marker.id) and not linked(linked_ids, marker.id) then
			pending[#pending + 1] = marker
		end
	end
	local create_main = #names == 0 and #pending > 0
	if create_main then
		names[1] = "Main"
		known.Main = true
	end
	local tracks = {}
	for index, name in ipairs(names) do
		tracks[#tracks + 1] = {
			name = name,
			create = create_main and index == 1,
		}
	end
	local items = {}
	for _, marker in ipairs(pending) do
		local ok, fields = syntax.parse(marker.name or "", marker.id)
		fields = ok and fields or {}
		local executor = fields.executor or ""
		local folder = known[executor] and executor or names[1]
		local cue_name = fields.cue_name or ""
		items[#items + 1] = {
			folder = folder,
			track = folder,
			time = marker.pos,
			marker_id = marker.id,
			name = marker.name or "",
			command = fields.command or "",
			cue_number = fields.cue_number or "",
			cue_name = cue_name,
			cue_command = fields.cue_command or "",
			fade = fields.fade or "",
			delay = fields.delay or "",
		}
	end
	return {
		tracks = tracks,
		items = items,
	}
end

local function follow(items, markers)
	local by_id = {}
	for _, marker in ipairs(markers or {}) do
		by_id[marker.id] = marker
	end
	local updates = {}
	for _, item in ipairs(items or {}) do
		local marker = by_id[item.marker_id]
		local position = tonumber(item.position)
		local marker_pos = marker and tonumber(marker.pos)
		if marker and position and marker_pos and math.abs(position - marker_pos) > 0.0001 then
			updates[#updates + 1] = {
				marker_id = item.marker_id,
				time = position,
				name = marker.name or "",
			}
		end
	end
	return updates
end

local function open_once(done, active)
	if done or not active then
		return done, false
	end
	return true, true
end

return {
	plan = plan,
	follow = follow,
	open_once = open_once,
}
