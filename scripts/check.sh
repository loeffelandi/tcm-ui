#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

# Language blocks go below.
lua tests/marker_syntax_test.lua
lua tests/marker_tracks_test.lua
lua tests/timecode_test.lua
lua tests/program_item_test.lua
lua tests/session_test.lua
lua tests/executor_timeline_test.lua
lua tests/marker_landing_test.lua
lua tests/cue_editor_test.lua
lua tests/cue_multi_edit_test.lua
lua tests/cue_list_view_test.lua
lua tests/cue_list_delta_test.lua
lua tests/sustain_palette_test.lua
lua tests/sustain_theme_test.lua
lua tests/cue_color_test.lua
lua tests/project_frame_rate_test.lua
lua tests/live_fade_bar_test.lua
