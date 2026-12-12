--!strict
-- Server-only. Call from a validated combat resolver, never from an input remote.
-- Both meters are normalized and independent. The server owns every change.
local kits = require(game:GetService("ReplicatedStorage"):WaitForChild("HudKits"))
local Meter = {}
local DAMAGE_FOR_FULL = 100 -- provisional tuning, applied health loss

local function finite(value: number): boolean
	return value == value and math.abs(value) < math.huge
end

function Meter.setWatch(player: Player, remaining: number)
	assert(finite(remaining), "invalid watch charge")
	player:SetAttribute("WatchCharge", math.clamp(remaining, 0, 1))
end

function Meter.setForm(player: Player, name: string?)
	assert(name == nil or kits[name] ~= nil, "unknown form")
	if name ~= player:GetAttribute("ActiveAlien") then
		player:SetAttribute("UltimateCharge", 0)
		player:SetAttribute("ActiveAlien", name)
	end
end

-- Pass only an already resolved, eligible target and post-guard damage.
-- A force field, dead target or miss contributes nothing. Overkill is capped
-- by the health actually lost. No client can award charge by pressing a key.
function Meter.applyDamage(player: Player, target: Humanoid, damage: number, suppressCharge: boolean?): number
	local character = player.Character
	local source = character and character:FindFirstChildOfClass("Humanoid")
	local form = player:GetAttribute("ActiveAlien")
	if not form or not kits[form] or not character or not source or source.Health <= 0 then return 0 end
	if not finite(damage) or damage <= 0 or not target:IsDescendantOf(workspace)
		or target:IsDescendantOf(character) or target.Health <= 0 then return 0 end
	local before = target.Health
	target:TakeDamage(damage)
	local lost = math.clamp(before - target.Health, 0, math.min(before, damage))
	if lost > 0 and not suppressCharge and player:GetAttribute("ActiveAlien") == form and not player:GetAttribute("UltimateActive") then
		local old = player:GetAttribute("UltimateCharge") or 0
		local needed = kits[form].damageForFull or DAMAGE_FOR_FULL
		local value = old + lost / needed
		player:SetAttribute("UltimateCharge", value >= 1-1e-7 and 1 or value)
	end
	return lost
end

-- Invoke only after the caller has validated that Ultimate can start.
function Meter.spendUltimate(player: Player): boolean
	if not player:GetAttribute("ActiveAlien") or (player:GetAttribute("UltimateCharge") or 0) < 1 then
		return false
	end
	player:SetAttribute("UltimateCharge", 0)
	return true
end

return Meter
