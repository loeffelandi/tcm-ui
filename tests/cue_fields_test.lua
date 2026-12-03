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
local migrated, id, stored, notes, changed = fields.migrate("", legacy)
eq(changed, true, "legacy notes migrate")
eq(id, 4, "the legacy marker id is kept")
eq(migrated.command, "Go", "the legacy command is kept")
eq(migrated.cue_name, "spot", "the legacy name is kept")
eq(notes, "keep this\nunknown=line", "unknown lines stay in the notes")
local again = fields.classify(stored)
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

local plain_fields, plain_id, _, plain_notes, plain_changed = fields.migrate("", "just a note")
eq(plain_fields, nil, "a note without cue keys is not a cue")
eq(plain_id, nil, "a plain note has no marker")
eq(plain_changed, false, "a plain note is not rewritten")
eq(plain_notes, "just a note", "a plain note is unchanged")

harness.ok()
