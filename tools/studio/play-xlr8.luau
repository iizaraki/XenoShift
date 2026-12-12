-- Run in Play > Client after confirming normal XLR8, completely off cooldown.
-- Face world -Z on a level, empty platform. Leave 550 studs free ahead.
local p = game.Players.LocalPlayer
local remote = game.ReplicatedStorage.XLR8Input
local moves = game.ReplicatedStorage.MoveInput
local kit = require(game.ReplicatedStorage.HudKits).XLR8
assert(p:GetAttribute("ActiveAlien") == "XLR8" and not p:GetAttribute("UltimateActive"))
assert(#kit.moves == 4 and #kit.actionTimes == 4, "Expected four active moves")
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
local walk
local function stopMoving()
	if walk then
		game:GetService("RunService"):UnbindFromRenderStep("TestXLR8Movement")
		walk = nil
		p:Move(Vector3.zero)
	end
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
	for slot, duration in kit.actionTimes do
		moves:FireServer("XLR8", slot)
		task.wait(duration + 0.35)
		assert(seen[kit.moves[slot]:gsub(" ", "")], "No pose for " .. kit.moves[slot])
	end
	local direction = Vector3.new(0,0,-1)
	walk = true
	game:GetService("RunService"):BindToRenderStep("TestXLR8Movement", Enum.RenderPriority.Input.Value+1, function()
		p:Move(direction, false)
	end)
	task.wait(0.68)
	local f1 = workspace.CurrentCamera.FieldOfView
	intent("Sprint", true, 0.72)
	local f2 = workspace.CurrentCamera.FieldOfView
	intent("Sprint", false, 0.24)
	intent("Ultra", true, 0.85)
	local f3 = workspace.CurrentCamera.FieldOfView
	stopMoving()
	print("Run, Sprint, Ultra FOV", f1, f2, f3)
	if not game:GetService("GuiService").ReducedMotionEnabled then
		assert(f1 > 71 and f2 > f1 and math.abs(f3-98)<1.5, "Check unobstructed movement and boost FOV")
	end
	assert(p.CameraMinZoomDistance == p.CameraMaxZoomDistance, "Zoom unlocked")
	local started = assert(p:GetAttribute("XLR8UltraAt"), "Ultra Speed did not start")
	local ready = assert(p:GetAttribute("XLR8UltraReady"), "Missing Ultra Speed cooldown")
	assert(math.abs(ready - started - 40) < .05, "Expected a 15-second boost and 25-second recharge")
	task.wait(math.max(0, started + 14.5 - workspace:GetServerTimeNow()))
	assert(p:GetAttribute("XLR8UltraAt") == started, "Ultra Speed ended early")
	task.wait(1.1)
	assert(not p:GetAttribute("XLR8UltraAt"), "Ultra Speed still active")
	assert(not seen.QuickStep, "Archived clip played")
end)
stopMoving()
probe:Disconnect()
local missing = {}
for key in require(game.ReplicatedStorage.XLR8Clips).clips do
	if key ~= "QuickStep" and not seen[key] then table.insert(missing, key) end
end
return {passed = ok and #missing == 0 and total == 16 and maximum > 0.1, reason = tostring(err), samples = samples, count = total, missing = table.concat(missing, ", "), armDelta = maximum}
