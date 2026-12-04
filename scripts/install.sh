#!/bin/sh
# Install TCM-UI for a new REAPER user.
# Downloads SWS and ReaImGui when they are missing, registers the cue list,
# and opens the window. Does not select a theme or save the open project.
set -eu
CDPATH=

root=$(cd -- "$(dirname "$0")/.." && pwd)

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
	if [ -n "${TCM_REAPER:-}" ]; then
		printf '%s\n' "$TCM_REAPER"
		return
	fi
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
scripts="$resource/Scripts/TCM-UI"
report="$resource/Scripts/TCM-UI/install-report.txt"

[ -d "$resource" ] || fail "REAPER has no resource folder yet. Start REAPER once, then run this again: $resource"

mkdir -p "$scripts"
install_plugins

lua_root=$(host_path "$root")
lua_scripts=$(host_path "$scripts")
lua_report=$(host_path "$report")

write_loader() {
	name=$1
	target=$2
	cat > "$scripts/$name" <<EOF
-- Installed by TCM-UI. Loads the checkout this script was generated from.
local source = [[$lua_root/scripts/$target]]
local file = io.open(source, "r")
if not file then
	reaper.MB("TCM-UI checkout was not found:\n" .. source .. "\nRun scripts/install.sh again.", "TCM-UI", 0)
	return
end
file:close()
dofile(source)
EOF
}

write_loader "tcm-cues.lua" "tcm-cues.lua"
write_loader "tcm-new-cue.lua" "tcm-new-cue.lua"
write_loader "tcm-track-color.lua" "tcm-track-color.lua"
write_loader "tcm-executor-mode.lua" "tcm-executor-mode.lua"
write_loader "tcm-arrange.lua" "tcm-arrange.lua"

skip_startup=false
if [ "${TCM_SKIP_STARTUP:-}" = "1" ]; then
	skip_startup=true
fi

ask_keys=false
cue_suggestion="Ctrl-Shift-C"
case "$(uname -s)" in
Darwin)
	cue_suggestion="Command-Shift-C"
	;;
esac

write_finish() {
	cat > "$scripts/tcm-finish-install.lua" <<EOF
-- One shot from scripts/install.sh. Registers the scripts and opens the cue list.
local cues = [[$lua_scripts/tcm-cues.lua]]
local new_cue = [[$lua_scripts/tcm-new-cue.lua]]
local track_color = [[$lua_scripts/tcm-track-color.lua]]
local executor_mode = [[$lua_scripts/tcm-executor-mode.lua]]
local arrange = [[$lua_scripts/tcm-arrange.lua]]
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

local skip_startup = $skip_startup
local ask_keys = $ask_keys
local cue_suggestion = [[$cue_suggestion]]

local function previous_startup()
	if not reaper.NF_GetGlobalStartupAction then
		return "unknown", ""
	end
	local ok, desc, cmd = reaper.NF_GetGlobalStartupAction()
	if not ok or type(cmd) ~= "string" or cmd == "" then
		return "unknown", ""
	end
	if type(desc) ~= "string" or desc == "" then
		desc = cmd
	end
	return desc, cmd
end

local new_cue_command = reaper.AddRemoveReaScript(true, 0, new_cue, true)
reaper.AddRemoveReaScript(true, 0, track_color, true)
reaper.AddRemoveReaScript(true, 0, executor_mode, true)
reaper.AddRemoveReaScript(true, 0, arrange, true)
local cues_command = reaper.AddRemoveReaScript(true, 0, cues, true)
local startup_id = named_id(cues_command)
local previous_desc, previous_cmd = previous_startup()

local function shortcut_line(label, title, suggestion, command)
	if type(command) ~= "number" or command <= 0 then
		return "shortcut " .. label .. " unavailable"
	end
	if not reaper.CountActionShortcuts or not reaper.GetActionShortcutDesc or not reaper.DoActionShortcutDialog or not reaper.SectionFromUniqueID or not reaper.GetMainHwnd then
		return "shortcut " .. label .. " unavailable"
	end
	local section = reaper.SectionFromUniqueID(0)
	if not section then
		return "shortcut " .. label .. " unavailable"
	end
	local count = reaper.CountActionShortcuts(section, command)
	if type(count) ~= "number" then
		return "shortcut " .. label .. " unavailable"
	end
	if count > 0 then
		local ok, desc = reaper.GetActionShortcutDesc(section, command, 0)
		if not ok or type(desc) ~= "string" then
			desc = ""
		end
		return "shortcut " .. label .. " already " .. desc
	end
	local hwnd = reaper.GetMainHwnd()
	if not hwnd then
		return "shortcut " .. label .. " unavailable"
	end
	if reaper.MB then
		reaper.MB("Press " .. suggestion .. " for " .. title .. ", or another key.", "TCM-UI", 0)
	end
	if not reaper.DoActionShortcutDialog(hwnd, section, command, -1) then
		return "shortcut " .. label .. " cancelled"
	end
	local ok, desc = reaper.GetActionShortcutDesc(section, command, 0)
	if not ok or type(desc) ~= "string" or desc == "" then
		desc = suggestion
	end
	return "shortcut " .. label .. " bound " .. desc
end

local new_cue_shortcut = "shortcut new-cue skipped"
local cue_list_shortcut = "shortcut cue-list skipped"
if ask_keys then
	new_cue_shortcut = shortcut_line("new-cue", "New cue", "C", new_cue_command)
	cue_list_shortcut = shortcut_line("cue-list", "the cue list", cue_suggestion, cues_command)
end

local file = io.open(report_path, "w")
if file then
	if previous_cmd ~= "" then
		file:write("startup previous " .. previous_desc .. " " .. previous_cmd .. "\n")
	else
		file:write("startup previous unknown\n")
	end
	if skip_startup then
		file:write("startup skipped 1\n")
	else
		local startup_ok = false
		if startup_id ~= "" and reaper.NF_SetGlobalStartupAction then
			startup_ok = reaper.NF_SetGlobalStartupAction(startup_id) and true or false
		end
		file:write("startup set " .. tostring(startup_ok) .. " " .. startup_id .. "\n")
	end
	file:write(new_cue_shortcut .. "\n")
	file:write(cue_list_shortcut .. "\n")
	file:close()
end
dofile([[$lua_root/scripts/tcm-cues.lua]])
EOF
}

running=0
if pgrep -x REAPER >/dev/null 2>&1 || pgrep -x reaper >/dev/null 2>&1; then
	running=1
fi

if [ "$fetched" -eq 1 ] && [ "$running" -eq 1 ]; then
	write_finish
	printf '%s\n' "SWS and ReaImGui are installed. Quit REAPER and run this script again so they load. macOS may ask once, in Privacy & Security, to allow them."
	exit 0
fi

if [ ! -x "$reaper" ] && [ ! -f "$reaper" ]; then
	write_finish
	printf '%s\n' "REAPER was not found. Scripts are installed. Start REAPER and run Scripts/TCM-UI/tcm-finish-install.lua once."
	exit 0
fi

if [ "${TCM_SKIP_KEYS:-}" != "1" ] && [ -t 0 ]; then
	printf '%s' "Assign shortcuts now? Suggested: C for New cue, ${cue_suggestion} for the cue list. Press Enter to choose them in REAPER, or n to skip: "
	reply=""
	read -r reply || reply=n
	case "$reply" in
	n|N) ask_keys=false ;;
	*) ask_keys=true ;;
	esac
fi
write_finish

rm -f "$report"
launch_log=$(mktemp)
launch_status=0
if [ "$running" -eq 1 ]; then
	set +e
	"$reaper" "$scripts/tcm-finish-install.lua" >"$launch_log" 2>&1
	launch_status=$?
	set -e
else
	"$reaper" "$scripts/tcm-finish-install.lua" >"$launch_log" 2>&1 &
fi

wait_ticks=20
if [ "$ask_keys" = true ]; then
	wait_ticks=600
fi
i=0
while [ "$i" -lt "$wait_ticks" ]; do
	if [ -f "$report" ]; then
		break
	fi
	i=$((i + 1))
	sleep 0.5
done

if [ -f "$report" ]; then
	printf '%s\n' "TCM-UI is installed. The cue list opens with REAPER."
	cat "$report"
	if grep -q '^startup skipped 1$' "$report"; then
		printf '%s\n' "The startup action was left alone."
	else
		printf '%s\n' "Restore the previous startup action from the Actions window with SWS/S&M: Set global startup action and the previous command id. Clear it with SWS/S&M: Clear global startup action."
	fi
	if grep -E -q '^shortcut (new-cue|cue-list) (skipped|cancelled|unavailable)$' "$report"; then
		printf '%s\n' "Bind a missing shortcut from the Actions window. The steps are in docs/manual.md."
	fi
	if [ "$launch_status" -ne 0 ]; then
		printf '%s\n' "REAPER output:"
		printf '%s\n' "Report path: $report"
		cat "$launch_log"
	fi
	rm -f "$launch_log"
else
	printf '%s\n' "Scripts are installed. REAPER did not finish the setup. Quit REAPER and run Scripts/TCM-UI/tcm-finish-install.lua once."
	printf '%s\n' "Report path: $report"
	printf '%s\n' "REAPER output:"
	cat "$launch_log"
	rm -f "$launch_log"
	if [ "$launch_status" -ne 0 ]; then
		exit "$launch_status"
	fi
	exit 1
fi
