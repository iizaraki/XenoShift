-- Local offsets in studs. X is right, -Z is the direction locked at cast time.
-- Windups and braking match clips.json (60 Hz, first frame at t=0).
local Paths = {}
Paths.radius = {0,3.6,10,3.6,4.3}
Paths.windows = {
	{0, 0.20},
	{0, 0.295},
	{0, 0.74},
	{13/60, 39/60},
	{0.15, 0.56},
}

function Paths.offset(slot, t)
	local window = Paths.windows[slot]
	local u = math.clamp((t - window[1]) / (window[2] - window[1]), 0, 1)
	-- Brake over the last fifth of each straight drive. Preserve total travel.
	if slot == 1 or slot == 2 or slot == 4 then
		u = u < .8 and u / .9 or 1 - (1-u)^2 / .36
	end
	if slot == 3 then
		local angle = 2 * math.pi * u
		return 7 * math.sin(angle), 7 * (math.cos(angle) - 1)
	elseif slot == 5 then
		return 5 * (1 - math.cos(math.pi * u)), -12 * math.sin(math.pi * u)
	end
	local length = slot == 1 and 14 or slot == 2 and 24 or 42
	return 0, -length * u
end

function Paths.damage(raw, guarding, slot)
	if not guarding or slot >= 4 then return raw end
	if slot == 0 then return 0 end
	return raw * 0.1
end

return Paths
