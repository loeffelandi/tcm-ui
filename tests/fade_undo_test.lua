local harness = require("harness")
local eq = harness.eq
local fade_undo = require("fade_undo")

local drag = fade_undo.new()
eq(drag.step(true, 0), "begin", "the first fade change opens the block")
eq(drag.step(true, 1), "join", "a later change joins the block")
eq(drag.step(false, 1.4), "hold", "a short pause keeps the block")
eq(drag.is_open(), true, "the block stays open during the pause")
eq(drag.step(false, 1.5), "end", "500 ms of quiet closes the block")
eq(drag.is_open(), false, "the block is closed")
eq(drag.step(false, 1.6), "idle", "a closed block stays closed")
eq(drag.step(true, 2), "begin", "the next drag opens a new block")
eq(drag.close(), true, "a close ends an open block")
eq(drag.is_open(), false, "a closed block is not open")
eq(drag.close(), false, "a second close does nothing")
eq(drag.step(false, 3), "idle", "a closed block stays idle")

harness.ok()
