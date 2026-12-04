local harness = require("harness")
local eq = harness.eq
local session = require("edit_session")

local applied = {}
local function apply(text)
	applied[#applied + 1] = text
	return true
end

session.open("name", "Hero", apply)
eq(session.changed("name", "Hero"), false, "the same text is not a change")
eq(session.take("name"), nil, "an unchanged text is not taken")
eq(#applied, 0, "an unchanged text does not apply")

session.changed("name", "Villain")
local original, taken = session.take("name")
eq(original, "Hero", "take returns the original")
eq(taken, apply, "take returns the apply callback")
eq(applied[1], "Villain", "a changed text is applied")
eq(session.take("name"), nil, "a changed text is taken once")

session.open("time", "1", function()
	return nil, "Time uses a number of seconds or hours:minutes:seconds:frames."
end)
session.changed("time", "99:99")
local failed, callback, message = session.take("time")
eq(failed, nil, "a failed apply does not return the original")
eq(callback, nil, "a failed apply does not return the callback")
eq(message, "Time uses a number of seconds or hours:minutes:seconds:frames.", "the reason is returned")
eq(session.changed("time", "99:99"), true, "a failed apply keeps the session")

harness.ok()
