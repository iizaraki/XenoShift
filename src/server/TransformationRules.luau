-- Pure watch math. All caller timestamps are server seconds.
local Rules = {}
Rules.recharge = 90

-- Playtest durations in seconds, plus clearance below the visible feet in studs.
-- Unlocks come from the server, independently of these settings.
Rules.forms = {
	Heatblast = { speed = 23, duration = 600, reuse = 120 },
	["Four Arms"] = { speed = 20, duration = 480, reuse = 150 },
	XLR8 = { speed = 36, duration = 480, reuse = 150 },
	Diamondhead = { speed = 21, duration = 420, reuse = 150 },
	Cannonbolt = { speed = 24, duration = 480, reuse = 150 },
	Rath = { speed = 28, duration = 480, reuse = 150 },
	Humungousaur = { speed = 22, duration = 300, reuse = 180 },
	Swampfire = { speed = 22, duration = 420, reuse = 150 },
	["Big Chill"] = { speed = 26, duration = 360, reuse = 180, hover = 0.8 },
	["Echo Echo"] = { speed = 23, duration = 420, reuse = 150 },
	Lodestar = { speed = 24, duration = 360, reuse = 180 },
	Ghostfreak = { speed = 25, duration = 300, reuse = 180, hover = 1 },
	Jetray = { speed = 32, duration = 360, reuse = 180, hover = 1.2 },
	Chromastone = { speed = 23, duration = 360, reuse = 180 },
	Feedback = { speed = 26, duration = 360, reuse = 180 },
	Gravattack = { speed = 19, duration = 240, reuse = 210 },
	Clockwork = { speed = 18, duration = 180, reuse = 240 },
	["Way Big"] = { speed = 60, duration = 45, reuse = 300, height = 300, ultimateHeight = 500, ultimateSpeed = 80 },
	Atomix = { speed = 24, duration = 180, reuse = 240 },
	["Alien X"] = { speed = 30, duration = 90, reuse = 300, hover = 1.35 },
}

function Rules.new()
	return { readyAt = 0, cooldown = {}, lockUntil = 0 }
end

function Rules.charge(state, now)
	if state.name then
		return math.clamp(1 - (now - state.began) / Rules.forms[state.name].duration, 0, 1)
	end
	return math.clamp(1 - (state.readyAt - now) / Rules.recharge, 0, 1)
end

function Rules.available(state, name, now)
	return Rules.forms[name] ~= nil and now >= state.readyAt and now >= (state.cooldown[name] or 0)
end

function Rules.enter(state, name, now)
	assert(not state.name and Rules.available(state, name, now))
	state.name = name
	state.began = now
	state.pending = nil
end

function Rules.leave(state, now)
	local form = state.name
	if not form then return end
	local used = 1 - Rules.charge(state, now)
	state.readyAt = now + Rules.recharge * used
	state.cooldown[form] = now + Rules.forms[form].reuse * used
	state.name = nil
	state.began = nil
end

return Rules
