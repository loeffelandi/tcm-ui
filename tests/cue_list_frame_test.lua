local harness = require("harness")
local eq = harness.eq
local view = require("cue_list")

local rows = {}
for index = 1, 1000 do
	local folder = "Exec " .. ((index - 1) % 40 + 1)
	rows[index] = {
		marker_id = index,
		time = index,
		folder = folder,
		cue_number = tostring(index),
		executor_color = (index - 1) % 40 + 1,
	}
end
rows[1].cue_number = "1"
rows[41].cue_number = "1"
rows[81].cue_number = "1"

local index = view.frame_index(rows, 30)
eq(#index.ordered, 1000, "one thousand ordered rows")
eq(index.at[1], 1, "first cue position")
eq(index.at[500], 500, "middle cue position")
eq(index.at[1000], 1000, "last cue position")
eq(index.ordered[2].marker_id, 2, "the first cue's next neighbour")
eq(index.ordered[499].marker_id, 499, "the middle cue's previous neighbour")
eq(index.ordered[501].marker_id, 501, "the middle cue's next neighbour")
eq(index.ordered[999].marker_id, 999, "the last cue's previous neighbour")
eq(view.gap_text(index, 1), "", "the first cue has no previous")
eq(view.gap_text(index, 500), "01:00", "the middle cue's previous gap")
eq(view.gap_text(index, 1000, "next"), "", "the last cue has no next")
eq(view.gap_text(index, 500, "next"), "01:00", "the middle cue's next gap")

local dup = view.duplicate_times(index, 41)
eq(#dup, 2, "two other times share the cue number")
eq(dup[1], 1, "the earlier duplicate")
eq(dup[2], 81, "the later duplicate")
eq(#view.duplicate_times(index, 2), 0, "a unique number has no duplicates")

eq(#index.folders, 40, "forty executors")
eq(index.folders[1], "Exec 1", "the earliest executor is first")
eq(#index.by_folder["Exec 1"], 25, "each executor keeps its rows")
eq(index.by_folder["Exec 1"][1].marker_id, 1, "folder rows stay in time order")
eq(index.colors["Exec 1"], 1, "the executor colour is stored once")

harness.ok()
