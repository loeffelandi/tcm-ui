-- Cue edits: fields, colour, insert, time, and a recreated marker.
-- The host owns the snapshot, the batch, and the marker writes.

local timeline = require("executor_timeline")
local editor = require("cue_editor")
local colors = require("cue_color")
local syntax = require("marker_syntax")
local cue_fields = require("cue_fields")
local project_scan = require("project_scan")
local tracks = require("executor_tracks")

local function set_take_line(item, fields)
	local take = reaper.GetActiveTake(item)
	if take then
		reaper.GetSetMediaItemTakeInfo_String(take, "P_NAME", timeline.item_line(fields), true)
	end
end


local function attach(host, box)
	local capture = box.capture
	local invalidate = box.invalidate
	local refuse_write = box.refuse_write

	local function cue_by_marker(marker_id)
		local snap = capture()
		for _, cue in ipairs(snap.cues) do
			if cue.marker_id == marker_id then
				return cue, snap.items_by_key[cue.key]
			end
		end
		return nil, nil
	end

	local function marker_record(marker_id)
		local map = capture().marker_by_id
		if not map then
			return nil
		end
		return map[marker_id]
	end

	function host.set_syntax(value)
		if refuse_write() then
			return
		end
		if value ~= "ma2" and value ~= "ma3" then
			return false
		end
		host.set_ext("syntax", value)
		local rows = {}
		for _, cue in ipairs(capture().cues) do
			rows[#rows + 1] = {
				cue = true,
				id = cue.marker_id,
				executor = cue.folder,
				command = cue.command,
				cue_number = cue.cue_number,
				cue_name = cue.cue_name,
				cue_command = cue.cue_command,
				fade = cue.fade,
				delay = cue.delay,
			}
		end
		for _, row in ipairs(syntax.plan_switch(rows, value)) do
			local marker = row.id and marker_record(row.id) or nil
			if marker then
				host.set_marker(row.id, marker.pos, row.name, marker.color or 0)
			end
		end
		invalidate()
		return true
	end

	local function executor_cues(folder)
		if folder == nil or folder == "" then
			return nil
		end
		local rows = {}
		for _, cue in ipairs(capture().cues) do
			if (cue.folder or "") == folder then
				rows[#rows + 1] = cue
			end
		end
		return rows
	end

	function host.create_cue_at_cursor()
		if refuse_write() then
			return
		end
		local context = host.track_context()
		local cues = context and executor_cues(context.folder) or nil
		local planned = editor.plan_new(context, host.edit_position(), host.syntax(), cues)
		if not planned or not context then
			return nil
		end
		local executor_color = 0
		if context.folder ~= "" then
			for _, folder in ipairs(capture().folders) do
				if folder.name == context.folder then
					local track = folder.track or reaper.GetTrack(box.project and box.project() or 0, folder.index)
					executor_color = colors.custom_color(reaper.GetMediaTrackInfo_Value(track, "I_CUSTOMCOLOR"))
				end
			end
		end
		local marker_id = host.add_marker(planned.time, planned.marker_name, colors.shown(0, executor_color))
		if marker_id == nil then
			return false
		end
		local fields = {
			command = planned.fields.command,
			cue_number = planned.fields.cue_number,
			cue_name = planned.fields.cue_name,
			cue_command = planned.fields.cue_command,
			fade = planned.fields.fade,
			delay = planned.fields.delay,
			marker_id = marker_id,
		}
		host.add_cue_item(context.index, planned.time, fields)
		return {
			marker_id = marker_id,
			name = planned.marker_name,
			time = planned.time,
			cue_number = planned.fields.cue_number,
		}
	end

	local function unlinked(marker_id)
		return { accepted = false, reason = "unlinked", marker_id = marker_id }
	end

	function host.apply_cue_fields(marker_id, patch)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local edited = editor.edit_fields(cue, patch, marker_id, marker.name or "", host.syntax())
		if not edited.accepted then
			return edited
		end
		local wrote = host.set_marker(marker_id, marker.pos, edited.name, marker.color or 0)
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if edited.fields then
			cue.command = edited.fields.command
			cue.cue_number = edited.fields.cue_number
			cue.cue_name = edited.fields.cue_name
			cue.cue_command = edited.fields.cue_command
			cue.fade = edited.fields.fade
			cue.delay = edited.fields.delay
		end
		if item then
			cue_fields.write(item, edited.fields, marker_id)
			set_take_line(item, edited.fields)
		end
		invalidate()
		return edited
	end

	function host.rename_cues(cues, text, interval)
		if refuse_write() then
			return
		end
		local planned = editor.rename(cues, text, interval)
		host.begin_batch()
		for _, row in ipairs(planned) do
			if row.marker_id ~= nil then
				host.apply_cue_fields(row.marker_id, { cue_name = row.cue_name })
			end
		end
		host.end_batch()
		return planned
	end

	function host.number_cues(cues, syntax)
		if refuse_write() then
			return
		end
		local planned = editor.number_cues(cues, syntax)
		host.begin_batch()
		for _, row in ipairs(planned) do
			if row.marker_id ~= nil then
				host.apply_cue_fields(row.marker_id, { cue_number = row.cue_number })
			end
		end
		host.end_batch()
		return planned
	end

	function host.set_cue_color(marker_id, color)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local stored = colors.store_color(color)
		local wrote = host.set_marker(marker_id, marker.pos, marker.name, colors.shown(stored, cue.executor_color))
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if item then
			reaper.SetMediaItemInfo_Value(item, "I_CUSTOMCOLOR", stored)
		end
		return true
	end

	function host.set_executor_color(folder_name, color)
		if refuse_write() then
			return
		end
		local stored = colors.store_color(color)
		local track = tracks.folder_track(capture().folders, folder_name)
		if not track then
			return false
		end
		host.begin_batch()
		tracks.paint(reaper, track, stored)
		local snap = capture()
		for _, cue in ipairs(snap.cues) do
			if cue.folder == folder_name and (cue.cue_color or 0) == 0 and cue.marker_id then
				local marker = snap.marker_by_id and snap.marker_by_id[cue.marker_id]
				if marker then
					host.set_marker(cue.marker_id, marker.pos, marker.name, colors.shown(0, stored))
				end
			end
		end
		host.end_batch()
		invalidate()
		return true
	end

	function host.set_selected_track_color(color)
		if refuse_write() then
			return
		end
		local context = host.track_context()
		if not context then
			return false
		end
		if context.folder ~= "" then
			local folder_index = nil
			for _, folder in ipairs(capture().folders) do
				if folder.name == context.folder then
					folder_index = folder.index
				end
			end
			if folder_index ~= nil and context.index == folder_index then
				return host.set_executor_color(context.folder, color)
			end
			return host.set_child_track_color(context.folder, context.name, color)
		end
		local track = reaper.GetSelectedTrack and reaper.GetSelectedTrack(box.project and box.project() or 0, 0) or nil
		if not tracks.paint(reaper, track, colors.store_color(color)) then
			return false
		end
		invalidate()
		return true
	end

	function host.insert_cue_at(marker_id, time)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or not item or time == nil then
			return nil
		end
		local track = reaper.GetMediaItem_Track(item)
		if not track then
			return nil
		end
		local track_index
		for index = 0, reaper.CountTracks(box.project and box.project() or 0) - 1 do
			if reaper.GetTrack(box.project and box.project() or 0, index) == track then
				track_index = index
				break
			end
		end
		if track_index == nil then
			return nil
		end
		local name = project_scan.track_name(track)
		if name == "" then
			name = cue.folder ~= "" and cue.folder or "Track"
		end
		local folder = cue.folder or ""
		local planned = editor.plan_new({ name = name, folder = folder }, time, host.syntax(), executor_cues(folder))
		if not planned then
			return nil
		end
		local created = host.add_marker(planned.time, planned.marker_name, colors.shown(0, cue.executor_color or 0))
		if created == nil then
			return false
		end
		host.add_cue_item(track_index, planned.time, {
			command = planned.fields.command,
			cue_number = planned.fields.cue_number,
			cue_name = planned.fields.cue_name,
			cue_command = planned.fields.cue_command,
			fade = planned.fields.fade,
			delay = planned.fields.delay,
			marker_id = created,
		})
		if reaper.UpdateArrange then
			reaper.UpdateArrange()
		end
		return created
	end

	function host.apply_cue_time(marker_id, time)
		if refuse_write() then
			return
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or cue.link ~= "ok" then
			return unlinked(marker_id)
		end
		local marker = marker_record(marker_id)
		if not marker then
			return unlinked(marker_id)
		end
		local planned = editor.move_time(marker_id, marker.name or "", time)
		local wrote = host.set_marker(marker_id, planned.time, planned.name, marker.color or 0)
		if not wrote then
			local refused = unlinked(marker_id)
			refused.message = "The marker write failed."
			return refused
		end
		if item then
			reaper.SetMediaItemInfo_Value(item, "D_POSITION", planned.time)
		end
		invalidate()
		return planned
	end

	function host.relink_cue(marker_id)
		if refuse_write() then
			return nil
		end
		local cue, item = cue_by_marker(marker_id)
		if not cue or not item or cue.link == "ok" then
			return nil
		end
		local position = reaper.GetMediaItemInfo_Value(item, "D_POSITION") or cue.time or 0
		local name_fields = {
			executor = cue.folder or "",
			command = cue.command or "",
			cue_number = cue.cue_number or "",
			cue_name = cue.cue_name or "",
			cue_command = cue.cue_command or "",
			fade = cue.fade or "",
			delay = cue.delay or "",
		}
		local named, name = syntax.write_for(name_fields, host.syntax())
		if not named then
			name = cue.cue_name or ""
		end
		reaper.Undo_BeginBlock()
		local id = host.add_marker(position, name, colors.shown(cue.cue_color or 0, cue.executor_color or 0))
		if id == nil then
			reaper.Undo_EndBlock("TCM Re-create marker", -1)
			return nil
		end
		cue_fields.write(item, {
			command = name_fields.command,
			cue_number = name_fields.cue_number,
			cue_name = name_fields.cue_name,
			cue_command = name_fields.cue_command,
			fade = name_fields.fade,
			delay = name_fields.delay,
		}, id)
		reaper.Undo_EndBlock("TCM Re-create marker", -1)
		invalidate()
		return id
	end

end
return {
	attach = attach,
}
