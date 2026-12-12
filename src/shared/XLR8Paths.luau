-- Horizontal paths shared by the server drive, animation and telegraphs.
-- Units are studs and seconds. Forward is -Z. Slot 0 is a punch, -1 the launch.
local Paths = {}
Paths.radius = {4, 2.5, 4.25, 5}
-- Only the four numbered windows are compressed. The launch keeps its timing.
Paths.driveLimit = 620
Paths.windows = {
	[-1] = {0, .36},
	{0, 2.784},
	{0, 4.64},
	{.288, 3.072},
	{.112, 3.488},
}

-- Six three-leg combinations on the same lane. Each one starts exactly
-- where the last one finished, so every turn is physical and continuous.
Paths.combos = 6
Paths.legs = 3
local normal = {11, 12, Paths.combos*Paths.legs, 9}
local boosted = {13, 16, Paths.combos*Paths.legs, 11}
local totals = {72, 72, 90, 72}

function Paths.count(slot, ultimate)
	if slot == -1 then return 1 end
	return (ultimate and boosted or normal)[slot]
end

-- Pay a fixed damage budget across the passes. Keep heavier finishers
-- without multiplying damage or meter gain by the higher turn frequency.
function Paths.hitDamage(slot, pass, ultimate)
	local n = Paths.count(slot,ultimate)
	local total = totals[slot] * (ultimate and 1.5 or 1)
	local base = math.floor(total / (slot == 1 and n+2 or n))
	local extra = total - base*n
	if slot == 1 then return base + (pass == n and extra or 0) end
	return base + math.floor(extra*pass/n) - math.floor(extra*(pass-1)/n)
end

function Paths.phase(slot, t, ultimate)
	local window = Paths.windows[slot]
	local u = math.clamp((t - window[1]) / (window[2] - window[1]), 0, 1)
	local count = Paths.count(slot,ultimate)
	local index = math.min(math.floor(u * count) + 1, count)
	return index, math.clamp(u * count - index + 1,0,1), u
end

function Paths.vortexRadius(u, limit)
	return 6 + ((limit or 20) - 6) * u
end

-- Linear cruise with short acceleration and braking zones. Endpoints have
-- zero speed, allowing the drive to reverse cleanly on the next leg.
local function cruise(v, ramp)
	if v < ramp then return v*v / (2*ramp*(1-ramp)) end
	if v > 1-ramp then return 1 - (1-v)^2 / (2*ramp*(1-ramp)) end
	return (v-ramp*.5)/(1-ramp)
end

local function flank(index, count, d)
	if index == 0 then return 0, d end
	if index == count then return 0, 4 end
	local side = index%2 == 1 and 1 or -1
	local angle = math.rad(34 + (math.floor((index-1)/2)%3)*19)
	return side * 12 * math.cos(angle), -side * 12 * math.sin(angle)
end

function Paths.offset(slot, t, range, ultimate)
	local pass, phase, u = Paths.phase(slot, t, ultimate)
	local count = Paths.count(slot,ultimate)
	if slot == -1 then
		return 0, -(ultimate and 176 or 66) * (1 - (1-u)^1.35)
	elseif slot == 1 then
		local d = range or 17
		-- Cross the mark at the midpoint of every pass, alternating the flanks.
		local x,z = flank(phase < .5 and pass-1 or pass, count, d)
		local weight = math.abs(1-2*cruise(phase,.19))
		return weight*x, weight*z-d
	elseif slot == 2 then
		local angle = 2 * math.pi * count * u
		local r = Paths.vortexRadius(u,range)
		return r * math.sin(angle), r * math.cos(angle) - 6
	elseif slot == 3 then
		local v = cruise(phase,ultimate and .30 or .21)
		return 0, -54 * (pass%2 == 0 and 1-v or v)
	end
	local angle = 2 * math.pi * cruise(phase,.14)
	return (pass%2 == 0 and -1 or 1) * 8 * math.sin(angle), -9 * (1-math.cos(angle))
end

function Paths.damage(raw, guarding, slot)
	if not guarding or slot >= 3 then return raw end
	if slot == 0 then return 0 end
	return raw * 0.1
end

return Paths
