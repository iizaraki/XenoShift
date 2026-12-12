-- Horizontal paths shared by the server drive and client telegraphs.
-- Units are studs and seconds. Forward is -Z. Slot 0 is a punch, -1 the launch.
local Paths = {}
Paths.radius = {4, 2.5, 4.25, 5}
Paths.damageByPass = {
	{16, 20, 32},
	{12, 14, 16, 24},
	{20, 22, 34},
	{16, 18, 28},
}
Paths.windows = {
	[-1] = {0, .36},
	{0, 3.6},
	{0, 5.8},
	{.65, 3.8},
	{0, 4.5},
}

function Paths.phase(slot, t)
	local window = Paths.windows[slot]
	local u = math.clamp((t - window[1]) / (window[2] - window[1]), 0, 1)
	local count = slot == -1 and 1 or #Paths.damageByPass[slot]
	local index = math.min(math.floor(u * count) + 1, count)
	return index, u * count - index + 1, u
end

function Paths.vortexRadius(u, limit)
	return 6 + ((limit or 20) - 6) * u
end

local function smooth(u)
	return u * u * (3 - 2 * u)
end

-- Three approaches through a common mark. Keep each leg continuous and
-- brake on the near side of the target, ready for a follow-up punch.
function Paths.offset(slot, t, range, ultimate)
	local pass, phase, u = Paths.phase(slot, t)
	if slot == -1 then
		return 0, -(ultimate and 44 or 33) * (1 - (1-u)^1.35)
	elseif slot == 1 then
		local d = range or 17
		local x0, z0, x1, z1
		if pass == 1 then
			x0, z0, x1, z1 = 0, d, 8, -8
		elseif pass == 2 then
			x0, z0, x1, z1 = 8, -8, -10, 4
		else
			x0, z0, x1, z1 = -10, 4, 0, 4
		end
		local v = smooth(phase)
		-- Quadratic through (0,0) at the midpoint.
		return (1-2*v) * ((1-v)*x0 - v*x1), (1-2*v) * ((1-v)*z0 - v*z1) - d
	elseif slot == 2 then
		local angle = 8 * math.pi * u
		local r = Paths.vortexRadius(u, range)
		return r * math.sin(angle), r * math.cos(angle) - 6
	elseif slot == 3 then
		local v = smooth(phase)
		return 0, -54 * (pass == 2 and 1-v or v)
	end
	local angle = 2 * math.pi * smooth(phase)
	return (pass == 2 and -1 or 1) * 8 * math.sin(angle), -9 * (1-math.cos(angle))
end

function Paths.damage(raw, guarding, slot)
	if not guarding or slot >= 3 then return raw end
	if slot == 0 then return 0 end
	return raw * 0.1
end

return Paths
