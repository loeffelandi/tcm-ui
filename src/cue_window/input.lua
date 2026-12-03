-- Keyboard scope, shortcut forwarding, and click gestures.
-- Key lists live on ui. The module keeps no state of its own.

local function keyboard_scope(ui, capture, navigate)
	local api = ui.reaper
	if api.ImGui_GetConfigVar and api.ImGui_SetConfigVar and api.ImGui_ConfigVar_Flags and api.ImGui_ConfigFlags_NavEnableKeyboard then
		local flags = math.floor(api.ImGui_GetConfigVar(ui.ctx, api.ImGui_ConfigVar_Flags()))
		local nav = api.ImGui_ConfigFlags_NavEnableKeyboard()
		if navigate then
			flags = flags | nav
		else
			flags = flags & ~nav
		end
		api.ImGui_SetConfigVar(ui.ctx, api.ImGui_ConfigVar_Flags(), flags)
	end
	if api.ImGui_SetNextFrameWantCaptureKeyboard then
		api.ImGui_SetNextFrameWantCaptureKeyboard(ui.ctx, capture and true or false)
	end
end

local function key_mod(ui, mod)
	if not ui.reaper.ImGui_GetKeyMods or not mod then
		return false
	end
	return (ui.reaper.ImGui_GetKeyMods(ui.ctx) & mod()) ~= 0
end

local function main_shortcut_keys(ui)
	if ui.shortcut_keys then
		return ui.shortcut_keys
	end
	ui.shortcut_keys = {}
	local function add(name, vk)
		local fn = ui.reaper[name]
		if fn then
			ui.shortcut_keys[#ui.shortcut_keys + 1] = { fn(), vk }
		end
	end
	add("ImGui_Key_Space", 0x20)
	add("ImGui_Key_Enter", 0x0D)
	add("ImGui_Key_Escape", 0x1B)
	add("ImGui_Key_Tab", 0x09)
	add("ImGui_Key_Backspace", 0x08)
	add("ImGui_Key_Delete", 0x2E)
	add("ImGui_Key_Insert", 0x2D)
	add("ImGui_Key_LeftArrow", 0x25)
	add("ImGui_Key_UpArrow", 0x26)
	add("ImGui_Key_RightArrow", 0x27)
	add("ImGui_Key_DownArrow", 0x28)
	add("ImGui_Key_PageUp", 0x21)
	add("ImGui_Key_PageDown", 0x22)
	add("ImGui_Key_Home", 0x24)
	add("ImGui_Key_End", 0x23)
	add("ImGui_Key_Apostrophe", 0xDE)
	add("ImGui_Key_Comma", 0xBC)
	add("ImGui_Key_Minus", 0xBD)
	add("ImGui_Key_Period", 0xBE)
	add("ImGui_Key_Slash", 0xBF)
	add("ImGui_Key_Semicolon", 0xBA)
	add("ImGui_Key_Equal", 0xBB)
	add("ImGui_Key_LeftBracket", 0xDB)
	add("ImGui_Key_Backslash", 0xDC)
	add("ImGui_Key_RightBracket", 0xDD)
	add("ImGui_Key_GraveAccent", 0xC0)
	add("ImGui_Key_KeypadEnter", 0x0D | 0x8000)
	add("ImGui_Key_KeypadDecimal", 0x6E)
	add("ImGui_Key_KeypadDivide", 0x6F)
	add("ImGui_Key_KeypadMultiply", 0x6A)
	add("ImGui_Key_KeypadSubtract", 0x6D)
	add("ImGui_Key_KeypadAdd", 0x6B)
	for index = 0, 25 do
		add("ImGui_Key_" .. string.char(65 + index), 0x41 + index)
	end
	for index = 0, 9 do
		add("ImGui_Key_" .. tostring(index), 0x30 + index)
		add("ImGui_Key_Keypad" .. tostring(index), 0x60 + index)
	end
	for index = 1, 12 do
		add("ImGui_Key_F" .. tostring(index), 0x6F + index)
	end
	return ui.shortcut_keys
end

local function shortcut_modifiers(ui)
	local mods = 0
	if key_mod(ui, ui.reaper.ImGui_Mod_Shift) then
		mods = mods | 8
	end
	if key_mod(ui, ui.reaper.ImGui_Mod_Alt) then
		mods = mods | 16
	end
	local osname = ui.reaper.GetOS and ui.reaper.GetOS() or ""
	if osname:find("OSX", 1, true) or osname:find("macOS", 1, true) then
		if key_mod(ui, ui.reaper.ImGui_Mod_Super) then
			mods = mods | 4
		end
	else
		if key_mod(ui, ui.reaper.ImGui_Mod_Ctrl) then
			mods = mods | 4
		end
		if key_mod(ui, ui.reaper.ImGui_Mod_Super) then
			mods = mods | 32
		end
	end
	return mods
end

local function forward_main_shortcuts(ui)
	if not ui.reaper.CF_SendActionShortcut or not ui.reaper.ImGui_IsKeyPressed or not ui.reaper.GetMainHwnd then
		return
	end
	local mods = shortcut_modifiers(ui)
	local main = ui.reaper.GetMainHwnd()
	for _, key in ipairs(main_shortcut_keys(ui)) do
		if ui.reaper.ImGui_IsKeyPressed(ui.ctx, key[1], false) then
			ui.reaper.CF_SendActionShortcut(main, 0, key[2], mods)
		end
	end
end

local function click_gesture(ui)
	if key_mod(ui, ui.reaper.ImGui_Mod_Ctrl) or key_mod(ui, ui.reaper.ImGui_Mod_Super) then
		return "command"
	end
	if key_mod(ui, ui.reaper.ImGui_Mod_Shift) then
		return "shift"
	end
	return "click"
end

local function plain_click(ui)
	return click_gesture(ui) == "click"
end

local function enter_pressed(ui)
	if not ui.reaper.ImGui_IsKeyPressed then
		return false
	end
	if ui.reaper.ImGui_Key_Enter and ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_Enter()) then
		return true
	end
	if ui.reaper.ImGui_Key_KeypadEnter and ui.reaper.ImGui_IsKeyPressed(ui.ctx, ui.reaper.ImGui_Key_KeypadEnter()) then
		return true
	end
	return false
end


return {
	scope = keyboard_scope,
	forward = forward_main_shortcuts,
	click = click_gesture,
	plain = plain_click,
	enter = enter_pressed,
	key = key_mod,
}
