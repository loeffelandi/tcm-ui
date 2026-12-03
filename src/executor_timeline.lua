-- Plans Timecode Mate markers from executor folder cues.
-- The folder name is the executor. The sub-track name is overview only.

local syntax = require("marker_syntax")

local function contains(list, id)
	for _, existing in ipairs(list) do
		if existing == id then
			return true
		end
	end
	return false
end

local function plan(cues, owned_ids, existing_markers)
	local present = {}
	for _, marker in ipairs(existing_markers or {}) do
		present[marker.id] = true
	end
	local writes = {}
	local kept = {}
	for _, cue in ipairs(cues or {}) do
		local ok, name = syntax.write({
			executor = cue.folder or "",
			command = cue.command,
			cue_number = cue.cue_number,
			cue_name = cue.cue_name,
			cue_command = cue.cue_command,
			fade = cue.fade,
			delay = cue.delay,
		})
		local marker_id = cue.marker_id
		if marker_id ~= nil and not present[marker_id] then
			marker_id = nil
		end
		writes[#writes + 1] = {
			key = cue.key,
			marker_id = marker_id,
			time = cue.time,
			name = ok and name or nil,
		}
		if marker_id ~= nil then
			kept[marker_id] = true
		end
	end
	local deletes = {}
	for _, id in ipairs(owned_ids or {}) do
		if not kept[id] and present[id] and not contains(deletes, id) then
			deletes[#deletes + 1] = id
		end
	end
	return {
		writes = writes,
		deletes = deletes,
	}
end

return {
	plan = plan,
}
