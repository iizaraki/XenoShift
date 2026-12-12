-- Studio Play > Client, with a fresh human at an open spawn.
-- Exercises real watch confirms, including the recharge between queued forms.
local player = game.Players.LocalPlayer
local hud = player.PlayerGui.CombatHUD
local kits = require(game.ReplicatedStorage.HudKits)
local order = {}
for name, kit in kits do order[kit.index] = name end
assert(#order == 20)
local character = player.Character
local initial = character.Head.Transparency
local speed = character.Humanoid.WalkSpeed
local function waitUntil(predicate, limit)
	local timeout = time() + limit
	repeat task.wait(0.05) until predicate() or time() > timeout
	assert(predicate(), "Timed out: " .. hud.FormStatus.Text)
end
assert(not player:GetAttribute("ActiveAlien") and player:GetAttribute("WatchCharge") == 1)
for _, name in order do
	hud.SelectionRequested:Fire(name)
	waitUntil(function()
		return player:GetAttribute("ActiveAlien") == name and character:FindFirstChild("AlienBody")
	end, 5)
	task.wait(name == "Way Big" and 1.65 or 0.58)
	assert(character.Humanoid.WalkSpeed == player:GetAttribute("FormSpeed"))
	local count = 0
	for _, part in character.AlienBody:GetDescendants() do
		if part:IsA("BasePart") then
			assert(not part.CanCollide and not part.Anchored and part.AssemblyRootPart == character.HumanoidRootPart, part.Name)
		elseif part:IsA("Bone") then
			count += 1
		end
	end
	assert(count > 0 and character.Head.Transparency == 1 and hud.CombatDeck.Visible)
	assert(character.Humanoid.Health > 0)
	local target = math.max(12, player:GetAttribute("FormHeight") * 1.6)
	assert(math.abs(player.CameraMinZoomDistance - target) < 0.01)
	assert(player.CameraMinZoomDistance == player.CameraMaxZoomDistance)
	print(name, count, target)
	task.wait(0.15)
end
hud.SelectionRequested:Fire(order[#order])
waitUntil(function() return not player:GetAttribute("ActiveAlien") and not character:FindFirstChild("AlienBody") end, 3)
task.wait(0.6)
assert(character.Humanoid.WalkSpeed == speed and not workspace:FindFirstChild('WatchGrowth'))
assert(character.Head.Transparency == initial and not hud.CombatDeck.Visible)
assert(player.CameraMinZoomDistance == 12 and player.CameraMaxZoomDistance == 12)
return "20/20 swaps, mounts, zoom locks and final reversion passed"
