-- UI state for the cue window, plus the selection helpers.
-- The entry script creates one state table. This module keeps no cache.

local MISSING_MARKER = "The marker is missing."

local function new()
	return {
		notice = nil,
		edits_allowed = true,
		selected = {},
		anchor = nil,
		search_text = "",
		filter_executor = false,
		filter_track = false,
		layout = "liste",
		delta_mode = "prev",
		live = false,
		chase_tabs = true,
		jump = false,
		tab_name = nil,
		scrolled_mark = nil,
		followed_marker = nil,
		yielded_mark = nil,
		rate_ready = false,
		cell_menu = nil,
		command_open = nil,
		menu_id = nil,
		menu_rows = nil,
		menu_pending = nil,
		menu_pending_rows = nil,
		active_rows = nil,
		column_weights = {},
	}
end

local function forced_tab(tabs, live, chase, holding, marked_folder, follow_folder)
	if not tabs then
		return nil
	end
	if type(follow_folder) == "string" and follow_folder ~= "" then
		return follow_folder
	end
	if live and chase and not holding and type(marked_folder) == "string" and marked_folder ~= "" then
		return marked_folder
	end
	return nil
end

local function selection_count(state)
	local count = 0
	for _, on in pairs(state.selected) do
		if on then
			count = count + 1
		end
	end
	return count
end

local function clear(state)
	state.selected = {}
	state.anchor = nil
end

local DOCKERS = 16

local function bottom_dock_id(dock_position)
	if type(dock_position) ~= "function" then
		return -1
	end
	for index = 0, DOCKERS - 1 do
		if dock_position(index) == 0 then
			return ~index
		end
	end
	return -1
end

local function frame_targets(state, rows)
	if selection_count(state) < 2 then
		return nil
	end
	local list = rows
	if type(rows) == "table" and rows.ordered and rows.at then
		list = rows.ordered
	end
	local ids = {}
	for _, row in ipairs(list or {}) do
		if row.marker_id and state.selected[row.marker_id] then
			ids[#ids + 1] = row.marker_id
		end
	end
	if #ids < 2 then
		return nil
	end
	return ids
end

local function ids_for(state, cached, marker_id)
	if cached and state.selected[marker_id] then
		return cached
	end
	return { marker_id }
end

local function target_ids(state, rows, edited_id)
	local list = rows
	if type(rows) == "table" and rows.ordered and rows.at then
		list = rows.ordered
	end
	if selection_count(state) > 1 and state.selected[edited_id] then
		local ids = {}
		for _, row in ipairs(list) do
			if row.marker_id and state.selected[row.marker_id] then
				ids[#ids + 1] = row.marker_id
			end
		end
		return ids
	end
	return { edited_id }
end

local function note_unlinked(state, edited)
	if type(edited) == "table" and edited.reason == "unlinked" then
		state.notice = edited.message or MISSING_MARKER
		return true
	end
	return false
end

local function apply_patch(state, rows, edited_id, patch, commit, host)
	local accepted = true
	commit("TCM Cue", function()
		for _, marker_id in ipairs(target_ids(state, rows, edited_id)) do
			local edited = host.apply_cue_fields(marker_id, patch)
			if note_unlinked(state, edited) or (edited and not edited.accepted) then
				accepted = false
				return
			end
		end
	end)
	return accepted
end

return {
	new = new,
	forced_tab = forced_tab,
	selection_count = selection_count,
	clear = clear,
	bottom_dock_id = bottom_dock_id,
	target_ids = target_ids,
	frame_targets = frame_targets,
	ids_for = ids_for,
	apply_patch = apply_patch,
	note_unlinked = note_unlinked,
}
