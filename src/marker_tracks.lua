-- Track list and which marker sits on which track.
-- A track name is not an executor. An unassigned marker stays unassigned.

local function new()
	return {
		tracks = {},
		order = {},
		membership = {},
		marker_color = {},
	}
end

local function esc(value)
	return (tostring(value):gsub("\\", "\\\\"):gsub("\t", "\\t"):gsub("\n", "\\n"))
end

local function unesc(value)
	local out = {}
	local i = 1
	while i <= #value do
		if value:sub(i, i) == "\\" then
			local nxt = value:sub(i + 1, i + 1)
			if nxt == "n" then
				out[#out + 1] = "\n"
			elseif nxt == "t" then
				out[#out + 1] = "\t"
			else
				out[#out + 1] = nxt
			end
			i = i + 2
		else
			out[#out + 1] = value:sub(i, i)
			i = i + 1
		end
	end
	return table.concat(out)
end

local function add_track(model, name, color, executor)
	if name == nil or name == "" or model.tracks[name] or color == nil then
		return false
	end
	model.tracks[name] = {
		name = name,
		color = color,
		executor = executor or "",
	}
	model.order[#model.order + 1] = name
	return true
end

local function track(model, name)
	return model.tracks[name]
end

local function ordered(model)
	local list = {}
	for _, name in ipairs(model.order) do
		list[#list + 1] = model.tracks[name]
	end
	return list
end

local function set_executor(model, name, executor)
	local row = model.tracks[name]
	if not row then
		return false
	end
	row.executor = executor or ""
	return true
end

local function add_marker(model, id, color)
	if not model.membership[id] then
		model.marker_color[id] = color or 0
	end
	return true
end

local function track_of(model, id)
	return model.membership[id]
end

local function marker_color(model, id)
	return model.marker_color[id]
end

local function assign(model, id, track_name)
	local row = model.tracks[track_name]
	if not row then
		return false
	end
	model.membership[id] = track_name
	model.marker_color[id] = row.color
	return true
end

local function markers_on(model, track_name)
	local ids = {}
	for id, name in pairs(model.membership) do
		if name == track_name then
			ids[#ids + 1] = id
		end
	end
	table.sort(ids)
	return ids
end

local function set_track_color(model, name, color)
	local row = model.tracks[name]
	if not row or color == nil then
		return false
	end
	row.color = color
	for id, track_name in pairs(model.membership) do
		if track_name == name then
			model.marker_color[id] = color
		end
	end
	return true
end

local function delete_track(model, name)
	if not model.tracks[name] then
		return false
	end
	for _, track_name in pairs(model.membership) do
		if track_name == name then
			return false
		end
	end
	model.tracks[name] = nil
	for i, track_name in ipairs(model.order) do
		if track_name == name then
			table.remove(model.order, i)
			break
		end
	end
	return true
end

local function export_tracks(model)
	local lines = {}
	for _, name in ipairs(model.order) do
		local row = model.tracks[name]
		lines[#lines + 1] = esc(name) .. "\t" .. tostring(row.color) .. "\t" .. esc(row.executor)
	end
	return table.concat(lines, "\n")
end

local function export_membership(model)
	local ids = {}
	for id in pairs(model.membership) do
		ids[#ids + 1] = id
	end
	table.sort(ids)
	local lines = {}
	for _, id in ipairs(ids) do
		lines[#lines + 1] = tostring(id) .. "\t" .. esc(model.membership[id])
	end
	return table.concat(lines, "\n")
end

local function forget_missing(model, present)
	local drop = {}
	for id in pairs(model.membership) do
		if not present[id] then
			drop[#drop + 1] = id
		end
	end
	for _, id in ipairs(drop) do
		model.membership[id] = nil
		model.marker_color[id] = nil
	end
end

local function import(track_text, member_text)
	local model = new()
	if track_text and track_text ~= "" then
		for line in track_text:gmatch("[^\n]+") do
			local name, color, executor = line:match("^([^\t]*)\t([^\t]*)\t(.*)$")
			if name then
				add_track(model, unesc(name), tonumber(color), unesc(executor or ""))
			end
		end
	end
	if member_text and member_text ~= "" then
		for line in member_text:gmatch("[^\n]+") do
			local id, name = line:match("^(%d+)\t(.*)$")
			if id then
				model.membership[tonumber(id)] = unesc(name)
			end
		end
	end
	return model
end

return {
	new = new,
	add_track = add_track,
	track = track,
	ordered = ordered,
	set_executor = set_executor,
	add_marker = add_marker,
	track_of = track_of,
	marker_color = marker_color,
	assign = assign,
	markers_on = markers_on,
	set_track_color = set_track_color,
	delete_track = delete_track,
	export_tracks = export_tracks,
	export_membership = export_membership,
	import = import,
	forget_missing = forget_missing,
}
