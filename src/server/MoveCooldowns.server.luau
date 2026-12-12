-- Normal move admission. Only a server-assigned form can emit MoveStarted.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local kits = require(ReplicatedStorage:WaitForChild("HudKits"))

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
		state = { nextCheck = 0, busyUntil = 0, cooldowns = {} }
		sessions[player] = state
	end
	if now < state.nextCheck or now < state.busyUntil then return end
	state.nextCheck = now + 0.05
	if typeof(form) ~= "string" or #form > 32 or typeof(slot) ~= "number"
		or slot % 1 ~= 0 or slot < 1 or slot > 5 then return end
	local active = player:GetAttribute("ActiveAlien")
	local preview = active == nil and RunService:IsStudio()
	if not preview and active ~= form then return end
	local kit = kits[form]
	if not kit or not kit.moves[slot] then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 or not character:IsDescendantOf(workspace) then return end

	local timers = state.cooldowns[form]
	if not timers then
		timers = {}
		state.cooldowns[form] = timers
	end
	if now < (timers[slot] or 0) then return end

	-- Reserve both windows without yielding. A second slot can start only
	-- after this action finishes, even if the player switches forms.
	state.busyUntil = now + kit.actionTimes[slot]
	local cooldownStart = now
	if kit.moves[slot] == "Celestial Verdict" then
		-- Reserve the full cooldown after the preview's deliberation window.
		cooldownStart = state.busyUntil
	end
	timers[slot] = cooldownStart + kit.cooldowns[slot]
	input:FireClient(player, form, slot, state.busyUntil, timers[slot])
	if not preview then
		started:Fire(player, form, slot, state.busyUntil, timers[slot])
	end
end)

-- Expose the remote only once its handler is ready.
input.Parent = ReplicatedStorage
