-- In-memory stand-in for the reaper.* calls the host uses.

local function new()
	local reaper = {
		undo_blocks = {},
		undo_flags = {},
		fail_next_marker = false,
		project_frame_rate = 30,
		config = {},
	}
	local tracks = {}
	local markers = {}
	local next_marker_id = 1
	local next_guid = 1
	local ext = {}
	local state = 1
	local undo_open = 0
	local undo_marks = {}
	local undo_stack = {}
	local selected_items = {}

	local function copy_pairs(source)
		local out = {}
		for key, value in pairs(source or {}) do
			out[key] = value
		end
		return out
	end

	local function take_snapshot()
		local copied_tracks = {}
		for _, track in ipairs(tracks) do
			local items = {}
			for _, item in ipairs(track.items) do
				items[#items + 1] = {
					position = item.position,
					length = item.length,
					fadein = item.fadein,
					fadein_auto = item.fadein_auto,
					color = item.color,
					strings = copy_pairs(item.strings),
					take = copy_pairs(item.take),
				}
			end
			copied_tracks[#copied_tracks + 1] = {
				name = track.name,
				depth = track.depth,
				color = track.color,
				strings = copy_pairs(track.strings),
				items = items,
			}
		end
		local copied_markers = {}
		for index, marker in ipairs(markers) do
			copied_markers[index] = {
				id = marker.id,
				pos = marker.pos,
				name = marker.name,
				color = marker.color,
			}
		end
		return {
			tracks = copied_tracks,
			markers = copied_markers,
			ext = copy_pairs(ext),
			state = state,
			next_marker_id = next_marker_id,
			next_guid = next_guid,
		}
	end

	local function restore(snap)
		for index = #tracks, 1, -1 do
			tracks[index] = nil
		end
		for index, track in ipairs(snap.tracks) do
			local items = {}
			local restored = {
				name = track.name,
				depth = track.depth,
				color = track.color,
				strings = copy_pairs(track.strings),
				items = items,
			}
			for _, item in ipairs(track.items) do
				items[#items + 1] = {
					track = restored,
					position = item.position,
					length = item.length,
					fadein = item.fadein,
					fadein_auto = item.fadein_auto,
					color = item.color,
					strings = copy_pairs(item.strings),
					take = copy_pairs(item.take),
				}
			end
			tracks[index] = restored
		end
		for index = #markers, 1, -1 do
			markers[index] = nil
		end
		for index, marker in ipairs(snap.markers) do
			markers[index] = {
				id = marker.id,
				pos = marker.pos,
				name = marker.name,
				color = marker.color,
			}
		end
		for key in pairs(ext) do
			ext[key] = nil
		end
		for key, value in pairs(snap.ext) do
			ext[key] = value
		end
		state = snap.state
		next_marker_id = snap.next_marker_id
		next_guid = snap.next_guid
		for index = #selected_items, 1, -1 do
			selected_items[index] = nil
		end
	end

	local function bump()
		state = state + 1
	end

	local function item_values()
		return {
			D_POSITION = "position",
			D_LENGTH = "length",
			D_FADEINLEN = "fadein",
			D_FADEINLEN_AUTO = "fadein_auto",
			I_CUSTOMCOLOR = "color",
		}
	end

	function reaper.CountTracks()
		return #tracks
	end

	function reaper.GetTrack(_, index)
		return tracks[index + 1]
	end

	function reaper.InsertTrackAtIndex(index, _)
		local track = {
			name = "",
			depth = 0,
			color = 0,
			strings = {},
			items = {},
		}
		table.insert(tracks, index + 1, track)
		bump()
		return true
	end

	function reaper.GetTrackName(track)
		if not track then
			return false, ""
		end
		return true, track.name or ""
	end

	function reaper.GetSetMediaTrackInfo_String(track, parm, value, set)
		if not track then
			return false, ""
		end
		if set then
			track.strings[parm] = value or ""
			if parm == "P_NAME" then
				track.name = value or ""
			end
			bump()
			return true
		end
		if parm == "P_NAME" then
			return true, track.name or ""
		end
		return true, track.strings[parm] or ""
	end

	function reaper.GetMediaTrackInfo_Value(track, parm)
		if not track then
			return 0
		end
		if parm == "I_FOLDERDEPTH" then
			return track.depth or 0
		end
		if parm == "I_CUSTOMCOLOR" then
			return track.color or 0
		end
		return 0
	end

	function reaper.SetMediaTrackInfo_Value(track, parm, value)
		if not track then
			return false
		end
		if parm == "I_FOLDERDEPTH" then
			track.depth = value
		elseif parm == "I_CUSTOMCOLOR" then
			track.color = value
		end
		bump()
		return true
	end

	function reaper.CountTrackMediaItems(track)
		if not track then
			return 0
		end
		return #track.items
	end

	function reaper.GetTrackMediaItem(track, index)
		if not track then
			return nil
		end
		return track.items[index + 1]
	end

	function reaper.SetMediaItemSelected(item, selected)
		for index, candidate in ipairs(selected_items) do
			if candidate == item then
				table.remove(selected_items, index)
				break
			end
		end
		if selected then
			selected_items[#selected_items + 1] = item
		end
		return true
	end

	function reaper.CountSelectedMediaItems()
		return #selected_items
	end

	function reaper.GetSelectedMediaItem(_, index)
		return selected_items[index + 1]
	end

	function reaper.AddMediaItemToTrack(track)
		local item = {
			track = track,
			position = 0,
			length = 0,
			fadein = 0,
			fadein_auto = 0,
			color = 0,
			strings = { GUID = "{" .. tostring(next_guid) .. "}" },
			take = { name = "" },
		}
		next_guid = next_guid + 1
		track.items[#track.items + 1] = item
		bump()
		return item
	end

	function reaper.MoveMediaItemToTrack(item, track)
		if not item or not track or not item.track then
			return false
		end
		local from = item.track
		for index, candidate in ipairs(from.items) do
			if candidate == item then
				table.remove(from.items, index)
				break
			end
		end
		item.track = track
		track.items[#track.items + 1] = item
		bump()
		return true
	end

	function reaper.DeleteTrackMediaItem(track, item)
		if not track then
			return false
		end
		for index, candidate in ipairs(track.items) do
			if candidate == item then
				table.remove(track.items, index)
				reaper.SetMediaItemSelected(item, false)
				item.track = nil
				bump()
				return true
			end
		end
		return false
	end

	function reaper.ValidatePtr2(_, value, kind)
		if kind == "MediaItem*" then
			return type(value) == "table" and value.track ~= nil
		end
		return value ~= nil
	end

	function reaper.GetMediaItem_Track(item)
		return item and item.track or nil
	end

	function reaper.AddTakeToMediaItem(item)
		item.take = item.take or { name = "" }
		return item.take
	end

	function reaper.GetActiveTake(item)
		return item and item.take or nil
	end

	function reaper.GetSetMediaItemTakeInfo_String(take, parm, value, set)
		if not take then
			return false, ""
		end
		if set then
			take[parm] = value or ""
			return true
		end
		return true, take[parm] or ""
	end

	function reaper.GetSetMediaItemInfo_String(item, parm, value, set)
		if not item then
			return false, ""
		end
		if set then
			item.strings[parm] = value or ""
			bump()
			return true
		end
		return true, item.strings[parm] or ""
	end

	function reaper.GetMediaItemInfo_Value(item, parm)
		if not item or not item.track then
			error("MediaItem expected", 2)
		end
		if not item then
			return 0
		end
		local key = item_values()[parm]
		if not key then
			return 0
		end
		return item[key] or 0
	end

	function reaper.SetMediaItemInfo_Value(item, parm, value)
		if not item then
			return false
		end
		local key = item_values()[parm]
		if key then
			item[key] = value
			bump()
		end
		return true
	end

	function reaper.EnumProjectMarkers3(_, index)
		local marker = markers[index + 1]
		if not marker then
			return 0
		end
		return #markers, false, marker.pos, 0, marker.name, marker.id, marker.color or 0
	end

	function reaper.AddProjectMarker2(_, _, pos, _, name, _, color)
		if reaper.fail_next_marker then
			reaper.fail_next_marker = false
			return -1
		end
		local id = next_marker_id
		next_marker_id = next_marker_id + 1
		markers[#markers + 1] = {
			id = id,
			pos = pos,
			name = name or "",
			color = color or 0,
		}
		bump()
		return id
	end

	function reaper.SetProjectMarker3(_, id, _, pos, _, name, color)
		if reaper.fail_next_set then
			reaper.fail_next_set = false
			return false
		end
		for _, marker in ipairs(markers) do
			if marker.id == id then
				marker.pos = pos
				marker.name = name or ""
				marker.color = color or 0
				bump()
				return true
			end
		end
		return false
	end

	function reaper.DeleteProjectMarker(_, id, _)
		for index, marker in ipairs(markers) do
			if marker.id == id then
				table.remove(markers, index)
				bump()
				return true
			end
		end
		return false
	end

	function reaper.GetProjExtState(_, section, key)
		local value = ext[tostring(section) .. "\0" .. tostring(key)]
		if value == nil then
			return 0, ""
		end
		return 1, value
	end

	function reaper.SetProjExtState(_, section, key, value)
		ext[tostring(section) .. "\0" .. tostring(key)] = value or ""
		bump()
		return 1
	end

	function reaper.GetProjectStateChangeCount()
		return state
	end

	function reaper.Undo_BeginBlock()
		undo_open = undo_open + 1
		undo_marks[undo_open] = { state = state, snap = take_snapshot() }
	end

	function reaper.Undo_EndBlock(name, flags)
		local mark = undo_open > 0 and undo_marks[undo_open] or nil
		if undo_open > 0 then
			undo_marks[undo_open] = nil
			undo_open = undo_open - 1
		end
		if mark == nil or state ~= mark.state then
			reaper.undo_blocks[#reaper.undo_blocks + 1] = name or ""
			reaper.undo_flags[#reaper.undo_flags + 1] = flags
			if mark then
				undo_stack[#undo_stack + 1] = mark.snap
			end
		end
	end

	function reaper.Undo_DoUndo()
		local snap = undo_stack[#undo_stack]
		if not snap then
			return false
		end
		undo_stack[#undo_stack] = nil
		reaper.undo_blocks[#reaper.undo_blocks] = nil
		reaper.undo_flags[#reaper.undo_flags] = nil
		restore(snap)
		return true
	end

	function reaper.GetPlayState()
		return 0
	end

	function reaper.GetPlayPosition()
		return 0
	end

	function reaper.GetCursorPosition()
		return 0
	end

	function reaper.SetEditCurPos()
		return true
	end

	function reaper.TimeMap_curFrameRate()
		return reaper.project_frame_rate
	end

	function reaper.SNM_SetIntConfigVar(name, value)
		reaper.config[name] = value
		if name == "projfrbase" then
			reaper.project_frame_rate = value
		end
		bump()
		return true
	end

	function reaper.UpdateTimeline()
	end

	function reaper.UpdateArrange()
	end

	function reaper.TrackList_AdjustWindows()
	end

	return reaper
end

return {
	new = new,
}
