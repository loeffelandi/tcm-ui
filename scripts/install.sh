#!/bin/sh
# Install TCM-UI for a new REAPER user.
# Downloads SWS and ReaImGui when they are missing, copies the Sustain theme,
# registers the cue list, selects the theme, and opens the window.
# Does not save the open project.
set -eu
CDPATH=

root=$(cd -- "$(dirname "$0")/.." && pwd)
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

plugin_names() {
	case "$(uname -s):$(uname -m)" in
	Darwin:arm64)
		printf '%s\n' reaper_sws-arm64.dylib reaper_imgui-arm64.dylib
		;;
	Darwin:x86_64)
		printf '%s\n' reaper_sws-x86_64.dylib reaper_imgui-x86_64.dylib
		;;
	Linux:aarch64 | Linux:arm64)
		printf '%s\n' reaper_sws-aarch64.so reaper_imgui-aarch64.so
		;;
	Linux:x86_64)
		printf '%s\n' reaper_sws-x86_64.so reaper_imgui-x86_64.so
		;;
	Linux:armv7l)
		printf '%s\n' reaper_sws-armv7l.so reaper_imgui-armv7l.so
		;;
	Linux:i686)
		printf '%s\n' reaper_sws-i686.so reaper_imgui-i686.so
		;;
	MINGW*:x86_64 | MSYS*:x86_64 | CYGWIN*:x86_64)
		printf '%s\n' reaper_sws-x64.dll reaper_imgui-x64.dll
		;;
	MINGW*:i686 | MSYS*:i686 | CYGWIN*:i686)
		printf '%s\n' reaper_sws-x86.dll reaper_imgui-x86.dll
		;;
	*)
		fail "No SWS or ReaImGui build is listed for $(uname -s) $(uname -m)."
		;;
	esac
}

plugin_url() {
	case "$1" in
	reaper_sws-*)
		printf '%s\n' "https://github.com/reaper-oss/sws/releases/download/v2.14.0.7/$1"
		;;
	reaper_imgui-*)
		printf '%s\n' "https://github.com/cfillion/reaimgui/releases/download/v0.10.0.5/$1"
		;;
	*)
		fail "No download is listed for $1."
		;;
	esac
}

plugin_sha256() {
	case "$1" in
	reaper_sws-aarch64.so) printf '%s\n' 615b66ae9e38e01aabb2e5e2a21fb0ffe3c1bab9587c1a2620f62c6e80e9a409 ;;
	reaper_sws-arm64.dylib) printf '%s\n' 8e6ba86f4aac958871884d9285f4f063844900a04b25251bf95044334b103dba ;;
	reaper_sws-armv7l.so) printf '%s\n' c7476b0aaba07079e0a48b5041a34f1d154495a018d21e082dd968a32826f6d7 ;;
	reaper_sws-i686.so) printf '%s\n' 292db148a46636fabfe3e8c41527c083872f40441c339fcbb5a638cab484dab6 ;;
	reaper_sws-x64.dll) printf '%s\n' b52156735b21e523a755535b1e6f19887c8701cbe8fa96fbf90b6e7b4749d5f8 ;;
	reaper_sws-x86.dll) printf '%s\n' ae71783407b9b9d34bd032be4b28ba759ac60f9bac26868f62ee5467faa1c291 ;;
	reaper_sws-x86_64.dylib) printf '%s\n' 7347a74485c537e74c0ddc53437845bf46a599317475fad21c82cd8a0269d89b ;;
	reaper_sws-x86_64.so) printf '%s\n' 4cf0629aeeff346c1ed9a355ce826febfacf9775bd6f49f09b1b4f9f053b8644 ;;
	reaper_imgui-aarch64.so) printf '%s\n' 9b72753132a2ce96ae0405effaf9a8d8eeab9ab6d0f8c41ca7f62064333cdfc7 ;;
	reaper_imgui-arm64.dylib) printf '%s\n' 1f90cf004c0bbada45358609c943f601b2cb0e625ecf7739ae5df8708ab705ae ;;
	reaper_imgui-armv7l.so) printf '%s\n' da2177ebd88f8e306e84002f045080c60beb521d43395b7ef36377ff6c35d315 ;;
	reaper_imgui-i686.so) printf '%s\n' 4dadc055a1b8698e0d9fbf8ce3b63c39c9b5d30b0abc5734f14235d8545011d2 ;;
	reaper_imgui-x64.dll) printf '%s\n' 800b216e0937bf5bb6b08ba2767b7b974a746b3fc3b54943b4d3011da0a68f2a ;;
	reaper_imgui-x86.dll) printf '%s\n' 6840f7c76673018d9a42590f70c4c06ce8074b7c0f126c8deb6440a24c483082 ;;
	reaper_imgui-x86_64.dylib) printf '%s\n' 2209fec3eae03f22fe94b9d2681b04e21f41c7d4587cb0d69e4eb72e39a64e65 ;;
	reaper_imgui-x86_64.so) printf '%s\n' b967a30b356f1c689ab457f2ce393b936267e4287939ece616e10d74399e2997 ;;
	*)
		fail "No checksum is listed for $1."
		;;
	esac
}

host_path() {
	path=$1
	case "$(uname -s)" in
	MINGW* | MSYS* | CYGWIN*)
		case "$path" in
		/[a-zA-Z]/*)
			drive=$(printf '%s' "$path" | cut -c2 | tr '[:lower:]' '[:upper:]')
			rest=$(printf '%s' "$path" | cut -c3-)
			printf '%s\n' "${drive}:${rest}"
			;;
		*)
			printf '%s\n' "$path"
			;;
		esac
		;;
	*)
		printf '%s\n' "$path"
		;;
	esac
}

has_plugin() {
	prefix=$1
	for existing in "$plugins"/"$prefix"*; do
		if [ -f "$existing" ]; then
			return 0
		fi
	done
	return 1
}

file_sha256() {
	if command -v shasum >/dev/null 2>&1; then
		shasum -a 256 "$1" | awk '{ print $1 }'
	else
		sha256sum "$1" | awk '{ print $1 }'
	fi
}

install_plugins() {
	plugins="$resource/UserPlugins"
	mkdir -p "$plugins"
	plugin_names >/dev/null
	fetched=0
	while IFS= read -r name; do
		[ -n "$name" ] || continue
		dest="$plugins/$name"
		case "$name" in
		reaper_sws-*) kind=reaper_sws ;;
		reaper_imgui-*) kind=reaper_imgui ;;
		*) kind=$name ;;
		esac
		if [ -f "$dest" ] || has_plugin "$kind"; then
			printf '%s\n' "Already installed: $name"
			continue
		fi
		command -v curl >/dev/null 2>&1 || fail "curl is required to download $name."
		tmp=$(mktemp)
		printf '%s\n' "Downloading $name"
		if ! curl -fL --retry 3 -o "$tmp" "$(plugin_url "$name")"; then
			rm -f "$tmp"
			fail "Could not download $name."
		fi
		got=$(file_sha256 "$tmp")
		if [ "$got" != "$(plugin_sha256 "$name")" ]; then
			rm -f "$tmp"
			fail "Checksum mismatch for $name."
		fi
		mv "$tmp" "$dest"
		if [ "$(uname -s)" = "Darwin" ]; then
			xattr -d com.apple.quarantine "$dest" 2>/dev/null || true
		fi
		fetched=1
		printf '%s\n' "Installed $name"
	done <<EOF
$(plugin_names)
EOF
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
install_plugins
cp -f "$theme_source" "$theme_dest"

lua_root=$(host_path "$root")
lua_scripts=$(host_path "$scripts")
lua_theme=$(host_path "$theme_dest")
lua_report=$(host_path "$report")

write_loader() {
	name=$1
	target=$2
	cat > "$scripts/$name" <<EOF
-- Installed by TCM-UI. Loads the checkout this script was generated from.
dofile([[$lua_root/scripts/$target]])
EOF
}

write_loader "tcm-cues.lua" "tcm-cues.lua"
write_loader "tcm-new-cue.lua" "tcm-new-cue.lua"

cat > "$scripts/tcm-finish-install.lua" <<EOF
-- One shot from scripts/install.sh. Selects the theme and opens the cue list.
local theme = [[$lua_theme]]
local cues = [[$lua_scripts/tcm-cues.lua]]
local new_cue = [[$lua_scripts/tcm-new-cue.lua]]
local report_path = [[$lua_report]]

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
dofile([[$lua_root/scripts/tcm-cues.lua]])
EOF

running=0
if pgrep -x REAPER >/dev/null 2>&1 || pgrep -x reaper >/dev/null 2>&1; then
	running=1
fi

if [ "$running" -eq 0 ] && [ -f "$ini" ]; then
	mode=$(stat -f %OLp "$ini" 2>/dev/null || stat -c %a "$ini")
	tmp=$(mktemp)
	awk -v path="$lua_theme" '
		BEGIN { placed = 0; in_reaper = 0 }
		/^lastthemefn5=/ { next }
		/^\[/ {
			if (in_reaper && !placed) {
				print "lastthemefn5=" path
				placed = 1
			}
			in_reaper = ($0 == "[REAPER]")
		}
		{ print }
		END {
			if (!placed) {
				if (!in_reaper) print "[REAPER]"
				print "lastthemefn5=" path
			}
		}
	' "$ini" > "$tmp"
	mv "$tmp" "$ini"
	if [ -n "$mode" ]; then
		chmod "$mode" "$ini"
	fi
fi

if [ "$fetched" -eq 1 ] && [ "$running" -eq 1 ]; then
	printf '%s\n' "SWS and ReaImGui are installed. Quit REAPER and run this script again so they load. macOS may ask once, in Privacy & Security, to allow them."
	exit 0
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
