local harness = require("harness")
local eq = harness.eq
local fields = require("cue_fields")

local encoded = fields.encode({
	command = "Go",
	cue_number = "1",
	cue_name = "a=b",
	cue_command = "line\nbreak",
	fade = "2",
	delay = "0",
}, 7)
local decoded, marker_id, other, cue = fields.classify(encoded)
eq(cue, true, "an encoded record is a cue")
eq(marker_id, 7, "the marker id round-trips")
eq(decoded.cue_name, "a=b", "a value may contain an equals sign")
eq(decoded.cue_command, "line break", "a newline in a value becomes a space")
eq(decoded.command, "Go", "the command round-trips")
eq(other, "", "a pure record has no leftover notes")

local legacy = "keep this\ncommand=Go\ncue_name=spot\nmarker=4\nunknown=line"
local migrated, id, move = fields.reconcile("", legacy)
eq(move ~= nil, true, "legacy notes are stored")
eq(id, 4, "the legacy marker id is kept")
eq(migrated.command, "Go", "the legacy command is kept")
eq(migrated.cue_name, "spot", "the legacy name is kept")
eq(move.notes:find("keep this", 1, true) ~= nil, true, "other note text stays")
eq(move.notes:find("unknown=line", 1, true) ~= nil, true, "an unknown line stays")
eq(move.notes:find("keep this", 1, true) < move.notes:find("unknown=line", 1, true), true, "other lines keep their order")
eq(move.notes:find("cue_name=spot", 1, true) ~= nil, true, "the cue block stays in the notes")
eq(move.notes:find("marker=", 1, true) == nil, true, "the notes do not list the marker id")
local again = fields.classify(move.state)
eq(again.cue_name, "spot", "the stored record classifies")

local dirty = "marker=12\r\ncommand=Go\r\ncue_number=5.4\r\ncue_name=Pad Bump\r\nfade=3\r\n"
local parsed, dirty_id = fields.classify(dirty)
eq(dirty_id, 12, "a carriage return does not stick to the marker id")
eq(parsed.command, "Go", "a carriage return does not stick to the command")
eq(parsed.cue_number, "5.4", "a carriage return does not stick to the cue number")
eq(parsed.cue_name, "Pad Bump", "a carriage return does not stick to the name")
eq(parsed.fade, "3", "a carriage return does not stick to the fade")
local syntax = require("marker_syntax")
local wrote, written = syntax.write({
	executor = "Main",
	command = parsed.command,
	cue_number = parsed.cue_number,
	cue_name = "kept",
	fade = parsed.fade,
})
eq(wrote, true, "a windows record can be written after it is read")
eq(written, "{Main} <Go> 5.4 kept [fade=3]", "the written marker keeps the cue number and the new name")

local plain_fields, plain_id, plain_move = fields.reconcile("", "just a note")
eq(plain_fields, nil, "a note without cue keys is not a cue")
eq(plain_id, nil, "a plain note has no marker")
eq(plain_move, nil, "a plain note is not rewritten")

local stored = fields.encode({
	command = "Go",
	cue_number = "4",
	cue_name = "hit",
	cue_command = "",
	fade = "2",
	delay = "",
}, 19)
local comma_fields, _, comma_move = fields.reconcile(stored, "fade=2,50\nkeep this")
eq(comma_fields.fade, "2.5", "a comma fade is stored as a point")
eq(comma_fields.command, "Go", "a fade line keeps the other stored fields")
eq(comma_move.notes:find("fade=2.5", 1, true) ~= nil, true, "the notes show the stored fade")
eq(comma_move.notes:find("keep this", 1, true) ~= nil, true, "the fade edit keeps other text")

local refused_fields, _, refused_move = fields.reconcile(stored, "command=Bump\nfade=2\nkeep this")
eq(refused_fields.command, "Go", "a bad command stays stored")
eq(refused_fields.fade, "2", "an accepted fade in the same save is stored")
eq(refused_move.notes:find("command=Go", 1, true) ~= nil, true, "the refused command line is put back")

local missing_fade = "command=Go\ncue_number=4\ncue_name=hit\nmarker=19"
local kept_fade, kept_id, kept_move = fields.reconcile(stored, missing_fade)
eq(kept_fade.fade, "2", "a missing fade line keeps the stored fade")
eq(kept_id, 19, "the stored marker id wins")
eq(kept_move.notes:find("fade=2", 1, true) ~= nil, true, "the missing fade line is written back")

local cleared, cleared_id, cleared_move = fields.reconcile(stored, "fade=\nmarker=4")
eq(cleared.fade, "", "an empty fade line clears the fade")
eq(cleared_id, 19, "a marker line does not retarget the cue")
eq(cleared_move.notes:find("marker=", 1, true) == nil, true, "a marker line is left out of the notes")

local negative = fields.encode({ command = "Go", cue_number = "", cue_name = "hit", cue_command = "", fade = "", delay = "" }, 19)
local _, negative_id, negative_move = fields.reconcile(negative, "marker=-1\ncommand=Go\ncue_name=hit")
eq(negative_id, 19, "a negative marker line does not retarget")
eq(negative_move.notes:find("marker=", 1, true) == nil, true, "a negative marker line is left out of the notes")

local restored_notes = "keep this"
local _, _, restored = fields.reconcile(stored, restored_notes)
eq(restored.changed, false, "a missing block does not change the fields")
eq(restored.notes:find("keep this", 1, true) ~= nil, true, "restoring the block keeps other text")
eq(restored.notes:find("cue_name=hit", 1, true) ~= nil, true, "restoring the block writes the cue name")
eq(restored.notes:find("fade=2", 1, true) ~= nil, true, "restoring the block writes the fade")

local same_fields, _, same_move = fields.reconcile(stored, restored.notes)
eq(same_fields.cue_name, "hit", "a matching block still reads the cue")
eq(same_move, nil, "a matching block is not rewritten")

local crlf_notes = restored.notes:gsub("\n", "\r\n")
local _, _, crlf_move = fields.reconcile(stored, crlf_notes)
eq(crlf_move, nil, "windows line endings do not cause a rewrite")

local with_command = fields.encode({
	command = "Go",
	cue_number = "4",
	cue_name = "hit",
	cue_command = "Top",
	fade = "2",
	delay = "",
}, 19)
local kept_command, _, command_move = fields.reconcile(with_command, "cue_command=Other\ncommand=Go")
eq(kept_command.cue_command, "Top", "a cue command line does not change the stored command")
eq(command_move.notes:find("cue_command=", 1, true) == nil, true, "the notes do not list the cue command")
eq(command_move.state, nil, "the stored cue command is left as it is")

local adopted, _, adopted_move = fields.reconcile("", "command=Go\ncue_command=Top\nmarker=8")
eq(adopted.cue_command, "Top", "a legacy cue command is stored")
eq(adopted_move.notes:find("cue_command=", 1, true) == nil, true, "the legacy cue command leaves the notes")
eq(adopted_move.state:find("cue_command=Top", 1, true) ~= nil, true, "the stored record keeps the legacy cue command")

harness.ok()
