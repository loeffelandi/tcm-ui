#!/bin/sh
# Install TCM-UI for a new REAPER user.
# Copies the Sustain theme, registers the cue list and the new-cue action,
# selects the theme, and opens the cue list. Later launches open it again
# when SWS is installed. Does not save the open project.
set -eu

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
theme_source="$root/themes/Sustain.ReaperThemeZip"

resource_path() {
	case "$(uname -s)" in
	Darwin)
		printf '%s\n' "$HOME/Library/Application Support/REAPER"
		;;
	Linux)
		printf '%s\n' "${XDG_CONFIG_HOME:-$HOME/.config}/REAPER"
		;;
	MINGW* | MSYS* | CYGWIN*)
		printf '%s\n' "$APPDATA/REAPER"
		;;
	*)
		printf '%s\n' "$HOME/.config/REAPER"
		;;
	esac
}

reaper_bin() {
	case "$(uname -s)" in
	Darwin)
		printf '%s\n' "/Applications/REAPER.app/Contents/MacOS/REAPER"
		;;
	MINGW* | MSYS* | CYGWIN*)
		printf '%s\n' "/c/Program Files/REAPER (x64)/reaper.exe"
		;;
	*)
		command -v reaper || true
		;;
	esac
}

fail() {
	printf '%s\n' "$1" >&2
	exit 1
}

resource=$(resource_path)
reaper=$(reaper_bin)
ini="$resource/reaper.ini"
scripts="$resource/Scripts/TCM-UI"
theme_dest="$resource/ColorThemes/Sustain.ReaperThemeZip"
report="$resource/Scripts/TCM-UI/install-report.txt"

[ -f "$theme_source" ] || fail "Theme not found: $theme_source"
[ -d "$resource" ] || fail "REAPER has no resource folder yet. Start REAPER once, then run this again: $resource"

mkdir -p "$scripts" "$resource/ColorThemes"
cp -f "$theme_source" "$theme_dest"

write_loader() {
	name=$1
	target=$2
	cat > "$scripts/$name" <<EOF
-- Installed by TCM-UI. Loads the checkout this script was generated from.
dofile([[$root/scripts/$target]])
EOF
}

write_loader "tcm-cues.lua" "tcm-cues.lua"
write_loader "tcm-new-cue.lua" "tcm-new-cue.lua"

cat > "$scripts/tcm-finish-install.lua" <<EOF
-- One shot from scripts/install.sh. Selects the theme and opens the cue list.
local theme = [[$theme_dest]]
local cues = [[$scripts/tcm-cues.lua]]
local new_cue = [[$scripts/tcm-new-cue.lua]]
local report_path = [[$report]]

local function named_id(command)
	if not command or command <= 0 or not reaper.ReverseNamedCommandLookup then
		return ""
	end
	local name = reaper.ReverseNamedCommandLookup(command)
	if not name or name == "" then
		return ""
	end
	return "_" .. name
end

local theme_ok = false
if reaper.OpenColorThemeFile then
	theme_ok = pcall(reaper.OpenColorThemeFile, theme)
end
reaper.AddRemoveReaScript(true, 0, new_cue, true)
local cues_command = reaper.AddRemoveReaScript(true, 0, cues, true)
local startup_id = named_id(cues_command)
local startup_ok = false
if startup_id ~= "" and reaper.NF_SetGlobalStartupAction then
	startup_ok = reaper.NF_SetGlobalStartupAction(startup_id) and true or false
end
local file = io.open(report_path, "w")
if file then
	file:write("theme " .. tostring(theme_ok) .. "\n")
	file:write("startup " .. tostring(startup_ok) .. " " .. startup_id .. "\n")
	file:close()
end
dofile([[$root/scripts/tcm-cues.lua]])
EOF

running=0
if pgrep -x REAPER >/dev/null 2>&1; then
	running=1
fi

if [ "$running" -eq 0 ] && [ -f "$ini" ]; then
	tmp=$(mktemp)
	awk -v path="$theme_dest" '
		BEGIN { found = 0 }
		/^lastthemefn5=/ { print "lastthemefn5=" path; found = 1; next }
		{ print }
		END { if (!found) print "lastthemefn5=" path }
	' "$ini" > "$tmp"
	mv "$tmp" "$ini"
fi

imgui=0
for plugin in "$resource/UserPlugins"/reaper_imgui*; do
	if [ -f "$plugin" ]; then
		imgui=1
	fi
done
if [ "$imgui" -eq 0 ]; then
	printf '%s\n' "ReaImGui is not in UserPlugins. Install it from ReaPack, then run this again. The theme is in place."
fi

if [ ! -x "$reaper" ] && [ ! -f "$reaper" ]; then
	printf '%s\n' "REAPER was not found. Theme and scripts are installed. Start REAPER and run Scripts/TCM-UI/tcm-finish-install.lua once."
	exit 0
fi

rm -f "$report"
if [ "$running" -eq 1 ]; then
	"$reaper" "$scripts/tcm-finish-install.lua" >/dev/null 2>&1 || true
else
	"$reaper" "$scripts/tcm-finish-install.lua" >/dev/null 2>&1 &
fi

i=0
while [ "$i" -lt 20 ]; do
	if [ -f "$report" ]; then
		break
	fi
	i=$((i + 1))
	sleep 0.5
done

if [ -f "$report" ]; then
	printf '%s\n' "TCM-UI is installed. The cue list opens with REAPER."
	cat "$report"
else
	printf '%s\n' "Theme and scripts are installed. REAPER did not finish the setup. Quit REAPER and run Scripts/TCM-UI/tcm-finish-install.lua once."
fi
