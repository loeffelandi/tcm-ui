#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

if command -v lua >/dev/null 2>&1; then
	LUA=lua
elif command -v lua5.4 >/dev/null 2>&1; then
	LUA=lua5.4
else
	printf '%s\n' "lua was not found" >&2
	exit 1
fi

# Language blocks go below.
"$LUA" tests/marker_syntax_test.lua
"$LUA" tests/marker_tracks_test.lua
"$LUA" tests/timecode_test.lua
"$LUA" tests/program_item_test.lua
"$LUA" tests/session_test.lua
"$LUA" tests/executor_timeline_test.lua
"$LUA" tests/marker_landing_test.lua
"$LUA" tests/cue_editor_test.lua
"$LUA" tests/cue_multi_edit_test.lua
"$LUA" tests/cue_list_view_test.lua
"$LUA" tests/cue_list_delta_test.lua
"$LUA" tests/sustain_palette_test.lua
"$LUA" tests/theme_chrome_test.lua
"$LUA" tests/sustain_theme_test.lua
"$LUA" tests/cue_color_test.lua
"$LUA" tests/project_frame_rate_test.lua
"$LUA" tests/live_fade_bar_test.lua
"$LUA" tests/syntax_switch_test.lua
