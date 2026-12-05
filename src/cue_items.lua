-- Cue items in the arrange view: create, land, follow, and delete.
-- The host owns the snapshot. This module writes items and asks the host to invalidate.

local timeline = require("executor_timeline")
local landing = require("marker_landing")
local arrange = require("arrange_follow")
local cue_fields = require("cue_fields")
local project_scan = require("project_scan")
local tracks = require("executor_tracks")
local undo = require("undo")

local LANE_ACTION = "Ruler: Show/hide all project markers"
local OFFSET_ACTION = "Options: Offset overlapping media items vertically"

local function command_named(api, wanted)
	if not api.CF_EnumerateActions then
		return nil
	end
	local index = 0
	while index < 20000 do
		local command, name = api.CF_EnumerateActions(0, index, "")
		if not command or command <= 0 then
			return nil
		end
		if name == wanted then
			return command
		end
		index = index + 1
	end
	return nil
end

local function hide_marker_lane(api)
	local command = command_named(api, LANE_ACTION)
	if command and api.GetToggleCommandState(command) == 1 then
		api.Main_OnCommand(command, 0)
	end
end

local fade_number = arrange.fade_number

local function program_end_from(item)
	if not item then
		return nil
	end
	local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION") or 0
	local length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0
	return position + length
end

local lengths_for = arrange.lengths_for

local function set_item_length(item, length)
	local current = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0
	if math.abs(current - length) > 0.0005 then
		reaper.SetMediaItemInfo_Value(item, "D_LENGTH", length)
	end
end

local function set_item_fadein(item, fadein)
	local current = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN") or 0
	if math.abs(current - fadein) > 0.0005 then
		reaper.SetMediaItemInfo_Value(item, "D_FADEINLEN", fadein)
	end
	local auto = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN_AUTO")
	if auto ~= -1 then
		reaper.SetMediaItemInfo_Value(item, "D_FADEINLEN_AUTO", -1)
	end
end


local function attach(host, box)
	local capture = box.capture
	local invalidate = box.invalidate
	local refuse_write = box.refuse_write
	local now_seconds = box.now_seconds
	local project_state = box.project_state

	local function live_item(item)
		if not item then
			return false
		end
		if reaper.ValidatePtr2 then
			return reaper.ValidatePtr2(0, item, "MediaItem*")
		end
		return true
	end

	local function apply_planned_lengths(snap, planned)
		for _, cue in ipairs(snap.cues) do
			local cue_item = snap.items_by_key[cue.key]
			local length = planned[cue.key]
			if live_item(cue_item) and length then
				local current = reaper.GetMediaItemInfo_Value(cue_item, "D_LENGTH") or 0
				local fadein = fade_number(cue.fade)
				if fadein > length then
					fadein = length
				end
				if math.abs(current - length) > 0.0005 then
					set_item_length(cue_item, length)
				end
				set_item_fadein(cue_item, fadein)
				box.display_written[cue.key] = { length = length, fadein = fadein }
			end
		end
	end

	local function drop_cue_from_snapshot(marker_id)
		if not box.snapshot or marker_id == nil then
			return
		end
		local next_cues = {}
		for _, cue in ipairs(box.snapshot.cues) do
			if cue.marker_id == marker_id then
				box.snapshot.items_by_key[cue.key] = nil
				box.display_written[cue.key] = nil
			else
				next_cues[#next_cues + 1] = cue
			end
		end
		box.snapshot.cues = next_cues
		local next_markers = {}
		for _, marker in ipairs(box.snapshot.markers) do
			if marker.id ~= marker_id then
				next_markers[#next_markers + 1] = marker
			end
		end
		box.snapshot.markers = next_markers
	end

	local function create_cue_item(track_index, position, fields, project)
		local track = reaper.GetTrack(project or 0, track_index)
		if not track then
			return nil
		end
		local item = reaper.AddMediaItemToTrack(track)
		reaper.SetMediaItemInfo_Value(item, "D_POSITION", position)
		local take = reaper.AddTakeToMediaItem(item)
		if take then
			reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", timeline.item_line(fields), true)
		end
		cue_fields.write(item, fields, fields.marker_id)
		return item
	end

	local function plan_lengths(snap)
		return lengths_for(snap.cues, snap.modes, program_end_from(snap.program_item))
	end

	function host.sync_display_lengths()
		invalidate()
		local snap = capture()
		apply_planned_lengths(snap, plan_lengths(snap))
	end

	function host.add_cue_item(track_index, position, fields)
		if refuse_write() then
			return
		end
		if not fields or fields.marker_id == nil then
			return nil
		end
		local item = create_cue_item(track_index, position, fields, box.project and box.project() or 0)
		if not item then
			return nil
		end
		box.structure_dirty = true
		invalidate()
		local snap = capture()
		apply_planned_lengths(snap, plan_lengths(snap))
		return project_scan.item_guid(item), reaper.GetMediaItemInfo_Value(item, "D_POSITION")
	end

	function host.land_markers()
		if refuse_write() then
			return
		end
		invalidate()
		local snap = capture()
		local linked = {}
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id ~= nil then
				linked[#linked + 1] = cue.marker_id
			end
		end
		local planned = landing.plan(snap.folders, snap.markers, linked)
		if #planned.items == 0 then
			return planned
		end
		local created = {}
		for _, track in ipairs(planned.tracks) do
			if track.create then
				created[#created + 1] = track.name
			end
			tracks.ensure_folder(reaper, track)
		end
		if reaper.TrackList_AdjustWindows then
			reaper.TrackList_AdjustWindows(false)
		end
		invalidate()
		local index_of = {}
		for _, folder in ipairs(capture().folders) do
			index_of[folder.name] = folder.index
		end
		for _, item in ipairs(planned.items) do
			local track_index = index_of[item.folder]
			if track_index ~= nil then
				create_cue_item(track_index, item.time, {
					command = item.command,
					cue_number = item.cue_number,
					cue_name = item.cue_name,
					cue_command = item.cue_command,
					fade = item.fade,
					delay = item.delay,
					marker_id = item.marker_id,
				}, box.project and box.project() or 0)
			end
		end
		invalidate()
		local landed = capture()
		apply_planned_lengths(landed, plan_lengths(landed))
		invalidate()
		for _, name in ipairs(created) do
			for _, folder in ipairs(capture().folders) do
				if folder.name == name and #folder.children == 0 then
					local track = folder.track or reaper.GetTrack(0, folder.index)
					if track then
						reaper.SetMediaTrackInfo_Value(track, "I_FOLDERDEPTH", 0)
					end
				end
			end
		end
		invalidate()
		return planned
	end

	function host.enable_overlap_offset()
		local command = command_named(reaper, OFFSET_ACTION)
		if command and reaper.GetToggleCommandState(command) == 0 then
			reaper.Main_OnCommand(command, 0)
		end
	end

	function host.place_unlinked_markers()
		if refuse_write() then
			return
		end
		invalidate()
		local snap = capture()
		local linked = {}
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id ~= nil then
				linked[#linked + 1] = cue.marker_id
			end
		end
		local planned = landing.plan(snap.folders, snap.markers, linked)
		if #planned.items > 0 then
			local ok, err = undo.run(reaper, "TCM Show markers", function()
				return host.land_markers()
			end)
			if not ok then
				error(err, 0)
			end
		end
		hide_marker_lane(reaper)
	end

	function host.follow_marker_positions()
		if refuse_write() then
			return
		end
		local state = project_state()
		if box.followed_state ~= nil and box.followed_state == state then
			return {}
		end
		local snap = capture()
		local marker_colors = {}
		for _, marker in ipairs(snap.markers) do
			marker_colors[marker.id] = marker.color
		end
		local updates = arrange.marker_updates(snap.cues, snap.markers)
		for _, update in ipairs(updates) do
			host.set_marker(update.marker_id, update.time, update.name, marker_colors[update.marker_id] or 0)
		end
		box.followed_state = project_state()
		invalidate()
		return updates
	end

	function host.close_fade_undo()
		if box.fade_drag.close() and reaper.Undo_EndBlock then
			reaper.Undo_EndBlock("TCM Fade", -1)
		end
	end

	function host.follow_cue_items()
		if refuse_write() then
			return
		end
		local now = now_seconds()
		local state = project_state()
		if box.display_state ~= nil and box.display_state == state then
			if box.fade_drag.step(false, now) == "end" and reaper.Undo_EndBlock then
				reaper.Undo_EndBlock("TCM Fade", -1)
			end
			return
		end
		local snap = capture()
		local ending = program_end_from(snap.program_item)
		local measured = {}
		for _, cue in ipairs(snap.cues) do
			local item = snap.items_by_key[cue.key]
			if item then
				measured[cue.key] = {
					length = reaper.GetMediaItemInfo_Value(item, "D_LENGTH") or 0,
					fadein = reaper.GetMediaItemInfo_Value(item, "D_FADEINLEN") or 0,
				}
			end
		end
		local actions = arrange.item_steps(snap.cues, snap.modes, ending, measured, box.display_written)
		local fade_changed = false
		for _, action in ipairs(actions) do
			if action.write_fade then
				fade_changed = true
			end
		end
		local phase = box.fade_drag.step(fade_changed, now)
		if phase == "begin" and reaper.Undo_BeginBlock then
			reaper.Undo_BeginBlock()
		end
		for _, action in ipairs(actions) do
			local item = snap.items_by_key[action.key]
			if action.write_fade then
				local marker_id = action.step.marker_id
				if marker_id ~= nil then
					host.apply_cue_fields(marker_id, { fade = action.write_fade })
				end
			end
			set_item_length(item, action.step.length)
			set_item_fadein(item, action.step.fadein)
			box.display_written[action.key] = { length = action.step.length, fadein = action.step.fadein }
		end
		if phase == "end" and reaper.Undo_EndBlock then
			reaper.Undo_EndBlock("TCM Fade", -1)
		end
		host.apply_executor_icons()
		box.display_state = project_state()
	end

	function host.selected_cue_markers()
		if not reaper.CountSelectedMediaItems or not reaper.GetSelectedMediaItem then
			return 0, {}
		end
		local snap = capture()
		local count = reaper.CountSelectedMediaItems(0) or 0
		local ids = {}
		for index = 0, count - 1 do
			local item = reaper.GetSelectedMediaItem(0, index)
			local marker_id = item and snap.cue_by_item and snap.cue_by_item[item] or nil
			if marker_id ~= nil then
				ids[#ids + 1] = marker_id
			end
		end
		return count, ids
	end

	function host.show_cue_hover()
		if not reaper.GetMousePosition or not reaper.GetItemFromPoint or not reaper.TrackCtl_SetToolTip then
			return
		end
		local x, y = reaper.GetMousePosition()
		local item = reaper.GetItemFromPoint(x, y, true)
		local cue = nil
		if item then
			local snap = capture()
			for _, candidate in ipairs(snap.cues) do
				if snap.items_by_key[candidate.key] == item then
					cue = candidate
					break
				end
			end
		end
		if not cue then
			if box.hover_shown then
				reaper.TrackCtl_SetToolTip("", x, y, true)
				box.hover_shown = false
			end
			return
		end
		reaper.TrackCtl_SetToolTip(arrange.hover_text(cue):gsub("%%", "%%%%"), x, y, true)
		box.hover_shown = true
	end

	local function cue_by_marker(marker_id)
		local snap = capture()
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id == marker_id then
				return cue, snap.items_by_key[cue.key]
			end
		end
		return nil, nil
	end

	function host.delete_cue(marker_id)
		if refuse_write() then
			return
		end
		local snap = capture()
		local keep_marker = snap.shared and snap.shared[marker_id]
		local _, item = cue_by_marker(marker_id)
		if item then
			local track = reaper.GetMediaItem_Track(item)
			if track then
				reaper.DeleteTrackMediaItem(track, item)
			end
		end
		if marker_id ~= nil and not keep_marker then
			reaper.DeleteProjectMarker(box.project and box.project() or 0, marker_id, false)
		end
		if box.batch > 0 then
			drop_cue_from_snapshot(marker_id)
		else
			invalidate()
		end
		local snap = capture()
		apply_planned_lengths(snap, plan_lengths(snap))
		if reaper.UpdateArrange then
			reaper.UpdateArrange()
		end
		return true
	end

end

return {
	attach = attach,
}
