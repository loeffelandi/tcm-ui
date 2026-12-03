local links = require("cue_links")
local mr24 = require("fixtures.mr24")

local harness = require("harness")
local fail, eq = harness.fail, harness.eq

local source = assert(io.open("src/cue_links.lua", "r"))
local body = source:read("*a")
source:close()
if body:lower():find("reaper", 1, true) then
	fail("module references the host")
end

local function item(id, name)
	return { marker_id = id, cue_name = name }
end

local markers = {
	{ id = 19, pos = 1, name = "Hero" },
	{ id = 20, pos = 4, name = "Bump" },
}

local linked = links.classify({
	item(19, "Hero"),
	item(20, "Bump"),
}, markers)
eq(#linked.linked, 2, "both markers are linked")
eq(#linked.missing, 0, "present markers are not missing")
eq(linked.duplicates, 0, "distinct ids are not duplicates")
eq(#linked.without_id, 0, "ids are present")
eq(linked.linked[1].link, "ok", "the first row is linked")
eq(linked.linked[1].cue_name, "Hero", "track order keeps the first item")

local missing = links.classify({ item(19, "gone") }, {})
eq(#missing.linked, 0, "a missing marker is not linked")
eq(#missing.missing, 1, "a stored id with no marker is missing")
eq(missing.missing[1].link, "missing", "the missing row records the link")
eq(missing.duplicates, 0, "one missing id is not a duplicate")

local copied = links.classify({
	item(19, "owner"),
	item(19, "copy"),
	item(20, "other"),
}, markers)
eq(#copied.linked, 2, "the owner and the other id stay")
eq(copied.linked[1].cue_name, "owner", "the first item owns the id")
eq(copied.duplicates, 1, "the later item is one duplicate")
eq(copied.shared[19], true, "the shared id is recorded")
eq(#copied.missing, 0, "the copy is not a second missing row")

local absent = links.classify({
	item(7, "first"),
	item(7, "second"),
}, {})
eq(#absent.missing, 1, "the first missing id owns the row")
eq(absent.missing[1].cue_name, "first", "track order owns a missing id")
eq(absent.duplicates, 1, "a later copy of a missing id is a duplicate")

local plain = links.classify({
	item(nil, "notes"),
	item(19, "Hero"),
}, markers)
eq(#plain.without_id, 1, "an item without a marker id is reported")
eq(plain.without_id[1].cue_name, "notes", "the no-id item is kept aside")
eq(#plain.linked, 1, "the item with an id is still linked")
eq(plain.without_id[1].link, nil, "a no-id item is not a cue row")

local empty = links.classify(nil, nil)
eq(#empty.linked, 0, "empty input has no linked row")
eq(#empty.missing, 0, "empty input has no missing row")
eq(empty.duplicates, 0, "empty input has no duplicate")
eq(#empty.without_id, 0, "empty input has no no-id item")

local fixture = {}
for _, row in ipairs(mr24) do
	fixture[#fixture + 1] = item(row.id, row.cue_name)
end
local mr = links.classify(fixture, mr24)
eq(#mr.linked, 40, "the Mr24 fixture yields 40 rows")
eq(#mr.missing, 0, "every Mr24 id is present")
eq(mr.duplicates, 0, "Mr24 has no duplicate id")
eq(#mr.without_id, 0, "every Mr24 item has an id")

harness.ok()
