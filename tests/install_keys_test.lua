local harness = require("harness")

local function read_file(path)
	local file = assert(io.open(path, "r"))
	local body = file:read("*a")
	file:close()
	return body
end

local install = read_file("scripts/install.sh")

local function require_text(body, needle, message)
	if not body:find(needle, 1, true) then
		harness.fail(message)
	end
end

require_text(install, "TCM_SKIP_KEYS", "install does not honor TCM_SKIP_KEYS")
require_text(install, "[ -t 0 ]", "install does not check for a terminal")
require_text(install, "Command-Shift-C", "install does not suggest Command-Shift-C")
require_text(install, "Ctrl-Shift-C", "install does not suggest Ctrl-Shift-C")
require_text(install, "C for New cue", "install does not suggest C for New cue")
require_text(install, "for the cue list", "install does not name the cue list")
require_text(install, "local ask_keys = $ask_keys", "the finish script does not bake ask_keys")
require_text(install, "ask_keys=false", "ask_keys does not default to skip")

local prompt = install:find("C for New cue", 1, true)
local plugins_exit = install:find("Quit REAPER and run this script again", 1, true)
local missing = install:find("REAPER was not found", 1, true)
if not prompt or not plugins_exit or not missing or prompt < plugins_exit or prompt < missing then
	harness.fail("the shortcut prompt is not only on the launch path")
end

local default_skip = install:find("ask_keys=false", 1, true)
if not default_skip or not prompt or default_skip > prompt then
	harness.fail("ask_keys does not default to skip before the prompt")
end

local verbs = {
	'" unavailable"',
	'" already "',
	'" cancelled"',
	'" bound "',
	'"shortcut new-cue skipped"',
	'"shortcut cue-list skipped"',
}
for _, verb in ipairs(verbs) do
	require_text(install, verb, "finish script is missing " .. verb)
end
require_text(install, "CountActionShortcuts", "finish script does not count shortcuts")
require_text(install, "GetActionShortcutDesc", "finish script does not read a shortcut")
require_text(install, "DoActionShortcutDialog", "finish script does not open the shortcut dialog")
require_text(install, "SectionFromUniqueID(0)", "finish script does not use the main section")
require_text(install, "GetMainHwnd", "finish script does not require the main window")
require_text(install, 'shortcut_line("new-cue", "New cue", "C"', "New cue is not offered first")
require_text(install, 'shortcut_line("cue-list", "the cue list", cue_suggestion', "the cue list is not offered")
require_text(
	install,
	"Bind a missing shortcut from the Actions window. The steps are in docs/manual.md.",
	"install does not name the manual when a shortcut is left unbound"
)
require_text(
	install,
	"grep -E -q '^shortcut (new-cue|cue-list) (skipped|cancelled|unavailable)$'",
	"install does not limit the manual note to unbound shortcuts"
)

if install:find("reaper-kb.ini", 1, true) then
	harness.fail("install writes reaper-kb.ini")
end
if install:find("DeleteActionShortcut", 1, true) then
	harness.fail("install deletes a shortcut")
end

local function at(needle)
	local found = install:find(needle, 1, true)
	if not found then
		harness.fail("missing " .. needle)
		return 0
	end
	return found
end

local already_at = at('" already "')
local dialog_at = at("reaper.DoActionShortcutDialog(hwnd, section, command, -1)")
local skip_at = at('"shortcut new-cue skipped"')
local ask_at = at("if ask_keys then")
local new_at = at('shortcut_line("new-cue"')
local list_at = at('shortcut_line("cue-list"')
local open_at = at("dofile([[$lua_root/scripts/tcm-cues.lua]])")
if already_at > dialog_at or dialog_at > skip_at or skip_at > ask_at or ask_at > new_at or new_at > list_at or list_at > open_at then
	harness.fail("shortcut offer is out of order")
end

local manual = read_file("docs/manual.md")
local manual_lines = {
	"Script: tcm-cues.lua",
	"Script: tcm-new-cue.lua",
	"Script: tcm-track-color.lua",
	"Script: tcm-executor-mode.lua",
	"Script: tcm-arrange.lua",
	"Suggested shortcut: Command-Shift-C",
	"Suggested shortcut: C.",
	"A shortcut belongs to the REAPER resource and is not stored in the project.",
	"open the Actions window",
	"add a shortcut in the Main section",
	"An idle cue list passes a main shortcut through.",
	"lands unlinked markers",
	"hides the ruler marker lane",
	"Settings contains Land markers",
	"The toolbar icon Export markers opens REAPER's marker and region export.",
	"is the follow loop",
}
for _, line in ipairs(manual_lines) do
	require_text(manual, line, "manual is missing " .. line)
end

local readme = read_file("README.md")
local readme_lines = {
	"C for New cue",
	"Command-Shift-C",
	"Ctrl-Shift-C",
	"TCM_SKIP_KEYS=1",
	"docs/manual.md",
}
for _, line in ipairs(readme_lines) do
	require_text(readme, line, "README is missing " .. line)
end

harness.ok()
