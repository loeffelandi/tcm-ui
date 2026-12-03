-- Project session: tracks, marker names, and the workspace view.
-- The host argument supplies storage and transport. This module does not call it by name.

local tracks = require("marker_tracks")
local syntax = require("marker_syntax")
local timecode = require("timecode")
local program = require("program_item")

local Session = {}
Session.__index = Session

local REGIONS = { "tracks", "timeline", "table", "readout" }

local function new(host)
	local self = setmetatable({
		host = host,
		model = tracks.new(),
		markers = {},
		hidden = {},
		selected = nil,
		program_id = nil,
		peak_item = nil,
		peak_columns = nil,
		view_start = 0,
		view_len = nil,
	}, Session)
	return self
end

function Session:save()
	self.host.set_ext("tracks", tracks.export_tracks(self.model))
	self.host.set_ext("membership", tracks.export_membership(self.model))
end

function Session:load()
	self.model = tracks.import(self.host.get_ext("tracks"), self.host.get_ext("membership"))
	self.markers = {}
	for _, item in ipairs(self.host.list_markers()) do
		local ok, fields = syntax.parse(item.name, item.id)
		if not ok then
			fields = {
				executor = "",
				cue_number = "",
				cue_name = item.name,
				cue_command = "",
				fade = "",
				delay = "",
				command = "",
			}
		end
		self.markers[item.id] = {
			pos = item.pos,
			stored_name = item.name,
			fields = fields,
		}
		tracks.add_marker(self.model, item.id, item.color or 0)
		local track_name = tracks.track_of(self.model, item.id)
		if track_name then
			tracks.assign(self.model, item.id, track_name)
		end
	end
	local present = {}
	for id in pairs(self.markers) do
		present[id] = true
	end
	tracks.forget_missing(self.model, present)
end

function Session:add_track(name, color, executor)
	local ok = tracks.add_track(self.model, name, color, executor)
	if ok then
		self:save()
	end
	return ok
end

function Session:set_executor(name, executor)
	if not tracks.set_executor(self.model, name, executor) then
		return false
	end
	for _, id in ipairs(tracks.markers_on(self.model, name)) do
		self:rewrite(id)
	end
	self:save()
	return true
end

function Session:recolor(name, color)
	if not tracks.set_track_color(self.model, name, color) then
		return false
	end
	for _, id in ipairs(tracks.markers_on(self.model, name)) do
		local marker = self.markers[id]
		if marker then
			self.host.set_marker(id, marker.pos, marker.stored_name, color)
		end
	end
	self:save()
	return true
end

function Session:delete_track(name)
	local ok = tracks.delete_track(self.model, name)
	if ok then
		self.hidden[name] = nil
		self:save()
	end
	return ok
end

function Session:hide(name, hidden)
	if not tracks.track(self.model, name) then
		return false
	end
	self.hidden[name] = hidden and true or false
	return true
end

local function position_of(host)
	if host.is_playing() then
		return host.play_position()
	end
	return host.edit_position()
end

function Session:rewrite(id)
	local marker = self.markers[id]
	if not marker then
		return false
	end
	local patch = {}
	local track_name = tracks.track_of(self.model, id)
	if track_name then
		patch.executor = tracks.track(self.model, track_name).executor
	end
	local ok, new_name = syntax.apply(marker.stored_name, patch, id)
	if not ok then
		return false
	end
	marker.stored_name = new_name
	local parsed, fields = syntax.parse(new_name, id)
	if parsed then
		marker.fields = fields
	end
	self.host.set_marker(id, marker.pos, new_name, tracks.marker_color(self.model, id) or 0)
	return true
end

function Session:edit(id, patch)
	local marker = self.markers[id]
	if not marker then
		return false
	end
	local applied = {}
	for key, value in pairs(patch) do
		applied[key] = value
	end
	local track_name = tracks.track_of(self.model, id)
	if track_name and applied.executor == nil then
		applied.executor = tracks.track(self.model, track_name).executor
	end
	local before = marker.stored_name
	local ok, new_name = syntax.apply(before, applied, id)
	if not ok then
		return false
	end
	marker.stored_name = new_name
	local parsed, fields = syntax.parse(new_name, id)
	if parsed then
		marker.fields = fields
	end
	self.host.set_marker(id, marker.pos, new_name, tracks.marker_color(self.model, id) or 0)
	return true
end

function Session:move(id, track_name)
	if not self.markers[id] or not tracks.assign(self.model, id, track_name) then
		return false
	end
	self:rewrite(id)
	self:save()
	return true
end

function Session:add_on_track(track_name)
	local row = tracks.track(self.model, track_name)
	if not row then
		return nil
	end
	local pos = position_of(self.host)
	local id = self.host.add_marker(pos, "", row.color)
	self.markers[id] = {
		pos = pos,
		stored_name = "",
		fields = {
			executor = "",
			cue_number = "",
			cue_name = "",
			cue_command = "",
			fade = "",
			delay = "",
			command = "",
		},
	}
	tracks.add_marker(self.model, id, row.color)
	tracks.assign(self.model, id, track_name)
	self:rewrite(id)
	self:save()
	return id
end

function Session:activate(id)
	local marker = self.markers[id]
	if not marker then
		return false
	end
	self.selected = id
	self.host.set_edit_cursor(marker.pos)
	return true
end

function Session:set_guide()
	local items = self.host.list_items and self.host.list_items() or {}
	local selected = self.host.selected_item and self.host.selected_item() or nil
	if not selected then
		return false
	end
	local next_id, ok = program.accept(items, self.program_id, selected.id)
	if not ok then
		return false
	end
	self.program_id = next_id
	self.peak_item = nil
	return true
end

function Session:clear_guide()
	self.program_id = nil
	self.peak_item = nil
	return true
end

local function frame_rate(host)
	return timecode.fps_or_default(host.frame_rate())
end

function Session:view()
	local max_time = 10
	for _, marker in pairs(self.markers) do
		if marker.pos > max_time then
			max_time = marker.pos
		end
	end
	local pos = position_of(self.host)
	local start_time, length
	if self.host.arrange_span then
		start_time, length = self.host.arrange_span()
	end
	if not length or length <= 0 then
		if not self.view_len then
			self.view_start = 0
			self.view_len = max_time * 1.05
		end
		start_time, length = self.view_start, self.view_len
	end
	self.view_start, self.view_len = timecode.fit(start_time, length, pos)
	local fps = frame_rate(self.host)

	local rows = {}
	local chips = {}
	for _, row in ipairs(tracks.ordered(self.model)) do
		local shown = {
			name = row.name,
			color = row.color,
			executor = row.executor,
			title = row.name,
			secondary = row.executor,
			hidden = self.hidden[row.name] == true,
		}
		rows[#rows + 1] = shown
		chips[#chips + 1] = shown
	end

	local flags = {}
	local table_rows = {}
	for id, marker in pairs(self.markers) do
		local track_name = tracks.track_of(self.model, id)
		local hidden = track_name and self.hidden[track_name]
		if not hidden then
			local fraction = (marker.pos - self.view_start) / self.view_len
			flags[#flags + 1] = {
				id = id,
				time = marker.pos,
				fraction = fraction,
				color = tracks.marker_color(self.model, id) or 0,
				neutral = track_name == nil,
				track = track_name or "",
				label = marker.fields.cue_name,
				fade = marker.fields.fade,
				selected = self.selected == id,
			}
			table_rows[#table_rows + 1] = {
				id = id,
				time = timecode.format(marker.pos, fps),
				track = track_name or "",
				label = marker.fields.cue_name,
				fade = marker.fields.fade,
				selected = self.selected == id,
			}
		end
	end
	table.sort(flags, function(a, b) return a.time < b.time end)
	table.sort(table_rows, function(a, b) return a.time < b.time end)

	local items = self.host.list_items and self.host.list_items() or {}
	local chosen = program.resolve(items, self.program_id)
	local peaks = nil
	local program_span = nil
	if chosen then
		local key = string.format("%s:%.2f:%.2f", tostring(chosen.id), self.view_start, self.view_len)
		if self.peak_key ~= key then
			self.peak_key = key
			local columns, peak_start, peak_len = self.host.peaks_for(chosen, self.view_start, self.view_len)
			self.peak_columns = columns or {}
			self.peak_span = {
				position = peak_start or chosen.position or 0,
				length = peak_len or chosen.length or 0,
			}
		end
		peaks = self.peak_columns
		program_span = self.peak_span
	end

	local lanes = {}
	local lane_of = {}
	for _, row in ipairs(rows) do
		if not row.hidden then
			local lane = {
				name = row.name,
				color = row.color,
				neutral = false,
				peaks = peaks,
				flags = {},
			}
			lanes[#lanes + 1] = lane
			lane_of[row.name] = lane
		end
	end
	local neutral = nil
	for _, flag in ipairs(flags) do
		local lane = lane_of[flag.track]
		if flag.track ~= "" and lane then
			lane.flags[#lane.flags + 1] = flag
		else
			if not neutral then
				neutral = {
					name = "",
					color = 0,
					neutral = true,
					peaks = peaks,
					flags = {},
				}
				lanes[#lanes + 1] = neutral
			end
			neutral.flags[#neutral.flags + 1] = flag
		end
	end

	local play_fraction = (pos - self.view_start) / self.view_len
	return {
		regions = REGIONS,
		readout = timecode.format(pos, fps),
		playhead = pos,
		play_fraction = play_fraction,
		view_start = self.view_start,
		view_len = self.view_len,
		tracks = rows,
		chips = chips,
		flags = flags,
		rows = table_rows,
		lanes = lanes,
		peaks = peaks,
		program = program_span,
		waveform_lanes = #lanes,
		selected = self.selected,
	}
end

return {
	new = new,
}
