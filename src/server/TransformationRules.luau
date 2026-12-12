-- Pure watch math. All caller timestamps are server seconds.
local Rules = {}
Rules.recharge = 90

-- Playtest durations in seconds, plus clearance below the visible feet in studs.
-- Unlocks come from the server, independently of these settings.
Rules.forms = {
	Heatblast = { duration = 600, reuse = 120 },
	["Four Arms"] = { duration = 480, reuse = 150 },
	XLR8 = { duration = 480, reuse = 150 },
	Diamondhead = { duration = 420, reuse = 150 },
	Cannonbolt = { duration = 480, reuse = 150 },
	Rath = { duration = 480, reuse = 150 },
	Humungousaur = { duration = 300, reuse = 180 },
	Swampfire = { duration = 420, reuse = 150 },
	["Big Chill"] = { duration = 360, reuse = 180, hover = 0.8 },
	["Echo Echo"] = { duration = 420, reuse = 150 },
	Lodestar = { duration = 360, reuse = 180 },
	Ghostfreak = { duration = 300, reuse = 180, hover = 1 },
	Jetray = { duration = 360, reuse = 180, hover = 1.2 },
	Chromastone = { duration = 360, reuse = 180 },
	Feedback = { duration = 360, reuse = 180 },
	Gravattack = { duration = 240, reuse = 210 },
	Clockwork = { duration = 180, reuse = 240 },
	["Way Big"] = { duration = 45, reuse = 300, height = 300, ultimateHeight = 500 },
	Atomix = { duration = 180, reuse = 240 },
	["Alien X"] = { duration = 90, reuse = 300, hover = 1.35 },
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
