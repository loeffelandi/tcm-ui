-- One undo step for a fade-handle drag.
-- A change opens the block. It closes 500 ms after the fade stops changing.

local QUIET = 0.5

local function new()
	local open = false
	local last = nil
	local function step(changed, now)
		if changed then
			local starting = not open
			open = true
			last = now
			if starting then
				return "begin"
			end
			return "join"
		end
		if open and last ~= nil and (now - last) >= QUIET then
			open = false
			return "end"
		end
		if open then
			return "hold"
		end
		return "idle"
	end
	local function is_open()
		return open
	end
	local function close()
		if not open then
			return false
		end
		open = false
		last = nil
		return true
	end
	return {
		step = step,
		is_open = is_open,
		close = close,
	}
end

return {
	new = new,
	quiet = QUIET,
}
