-- One open cell owns its text and the function that writes it.

local view = require("cue_list")

local sessions = {}

local function open(token, original, apply)
	local session = sessions[token]
	if session then
		session.apply = apply
		return
	end
	sessions[token] = {
		original = original,
		apply = apply,
		text = original,
	}
end

local function changed(token, text)
	local session = sessions[token]
	if not session then
		return false
	end
	session.text = text
	return view.edit_changed(session.original, text)
end

local function take(token)
	local session = sessions[token]
	if not session then
		return nil
	end
	if not view.edit_changed(session.original, session.text) then
		return nil
	end
	local ok, message = session.apply(session.text)
	if not ok then
		return nil, nil, message
	end
	local original = session.original
	local apply = session.apply
	sessions[token] = nil
	return original, apply
end

local function clear(token)
	sessions[token] = nil
end

return {
	open = open,
	changed = changed,
	take = take,
	clear = clear,
}
