-- Normal move admission. Only a server-assigned form can emit MoveStarted.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local kits = require(ReplicatedStorage:WaitForChild("HudKits"))

local Combat = require(script.Parent:WaitForChild("XLR8Combat"))

local input = Instance.new("RemoteEvent")
input.Name = "MoveInput"
local started = Instance.new("BindableEvent")
started.Name = "MoveStarted"
started.Parent = script

local sessions = {}
Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
end)

input.OnServerEvent:Connect(function(player, form, slot)
	local now = workspace:GetServerTimeNow()
	local state = sessions[player]
	if not state then
		state = { nextCheck = 0, cooldowns = {} }
		sessions[player] = state
	end
	if now < state.nextCheck then return end
	state.nextCheck = now + 0.05
	if now < (player:GetAttribute("ActionEndsAt") or 0) or player:GetAttribute("Blocking") then return end
	if typeof(form) ~= "string" or #form > 32 or typeof(slot) ~= "number"
		or slot % 1 ~= 0 or slot < 1 or slot > 5 then return end
	local active = player:GetAttribute("ActiveAlien")
	if active ~= form then return end
	local kit = kits[form]
	if not kit or not kit.moves[slot] then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:IsDescendantOf(workspace) then return end

	if form == "XLR8" and not Combat.canStart(character) then return end

	local timers = state.cooldowns[form]
	if not timers then
		timers = {}
		state.cooldowns[form] = timers
	end
	if now < (timers[slot] or 0) then return end

	-- ActionEndsAt is shared with punches, guard and interruption recovery.
	local actionEnd = now + kit.actionTimes[slot]
	player:SetAttribute("ActionEndsAt", actionEnd)
	local cooldownStart = now
	if kit.moves[slot] == "Celestial Verdict" then
		-- Reserve the full cooldown after the preview's deliberation window.
		cooldownStart = actionEnd
	end
	timers[slot] = cooldownStart + kit.cooldowns[slot]
	input:FireClient(player, form, slot, actionEnd, timers[slot])
	started:Fire(player, form, slot, actionEnd, timers[slot])
end)

-- Expose the remote only once its handler is ready.
input.Parent = ReplicatedStorage
