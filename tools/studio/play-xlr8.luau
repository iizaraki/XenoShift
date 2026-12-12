-- Run in Play > Client after confirming XLR8, completely off cooldown.
local p = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.XLR8Input
local moves = game.ReplicatedStorage.MoveInput
local c = p.Character
local body = c.AlienBody
local seen = {}
local total = 0
local root = c.HumanoidRootPart
local joint = body:FindFirstChild("Forearm.L", true)
local baseline = root.CFrame:PointToObjectSpace(joint.TransformedWorldCFrame.Position)
local maximum, samples = 0, 0
local probe = game:GetService("RunService").PostSimulation:Connect(function()
	if not body.Parent then return end
	local key = body:GetAttribute("PlayingClip")
	if key and not seen[key] then total += 1 seen[key] = true end
	local delta = (root.CFrame:PointToObjectSpace(joint.TransformedWorldCFrame.Position) - baseline).Magnitude
	maximum = math.max(maximum, delta)
	samples += 1
end)
local function intent(key, held, duration)
	remote:FireServer(key, held)
	task.wait(duration)
end
local ok, err = pcall(function()
	task.wait(0.35)
	for _,duration in {0.45, 0.55, 0.62, 0.46} do intent("Punch", true, duration) end
	local last = p:GetAttribute("XLR8Action")
	intent("Punch", true, 0.12)
	assert(last == p:GetAttribute("XLR8Action"), "fourth hit recovery")
	task.wait(0.42)
	intent("Guard", true, 0.42)
	moves:FireServer("XLR8", 1)
	task.wait(0.18)
	assert(p:GetAttribute("Blocking") and body:GetAttribute("PlayingClip") == "GuardHold")
	intent("Guard", false, 0.4)
	for slot, duration in {0.25,0.35,0.8,0.75,0.6} do
		moves:FireServer("XLR8", slot)
		task.wait(duration + 0.2)
	end
	local direction = Vector3.new(0,0,-1)
	local walk = game:GetService("RunService").PreSimulation:Connect(function() p:Move(direction, false) end)
	task.delay(7.4, function() walk:Disconnect() p:Move(Vector3.zero) end)
	task.wait(0.68)
	local f1 = workspace.CurrentCamera.FieldOfView
	intent("Sprint", true, 0.72)
	local f2 = workspace.CurrentCamera.FieldOfView
	intent("Sprint", false, 0.24)
	intent("Ultra", true, 0.85)
	local f3 = workspace.CurrentCamera.FieldOfView
	print("Run, Sprint, Ultra FOV", f1, f2, f3)
	task.wait(4.72)
	assert(f1 > 71 and f2 > f1 and f3 > f2, "Check unobstructed movement")
end)
probe:Disconnect()
local missing = {}
for key in require(game.ReplicatedStorage.XLR8Clips).clips do
	if not seen[key] then table.insert(missing, key) end
end
return {passed = ok and total == 17 and maximum > 0.1, reason = tostring(err), samples = samples, count = total, missing = table.concat(missing, ", "), armDelta = maximum}
