-- Fresh solo Studio Play. Select XLR8. Run this once on Server and once on Client.
-- The temporary server reset only moves the solo tester to fixed marks.
local Run = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
assert(Run:IsStudio() and Run:IsRunning() and #game.Players:GetPlayers() == 1)
if Run:IsServer() then
	local player = game.Players:GetPlayers()[1]
	local reset = Instance.new("RemoteFunction")
	reset.Name = "StudioSpeedMarks"
	local marks = {Vector3.new(0,4.2,0),Vector3.new(8,4.2,-5)}
	reset.OnServerInvoke = function(p, index)
		if p ~= player or not marks[index] then return end
		local root = player.Character.HumanoidRootPart
		assert(not root:FindFirstChild("XLR8Drive"))
		root.CFrame = CFrame.new(marks[index])
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	reset.Parent = Replicated
	game.Debris:AddItem(reset,90)
	return "Run the same script on Client within 90 seconds"
end
local player = game.Players.LocalPlayer
local character = player.Character
local root = character.HumanoidRootPart
local humanoid = character.Humanoid
local lane = workspace.SpeedPractice
local moves = game.ReplicatedStorage.MoveInput
local input = game.ReplicatedStorage.XLR8Input
local reduced = game:GetService("GuiService").ReducedMotionEnabled
assert(player:GetAttribute("ActiveAlien") == "XLR8", "Select XLR8 first")
local function reset(x,z)
	Replicated.StudioSpeedMarks:InvokeServer(x == 8 and 2 or 1)
	task.wait(.32)
	assert((root.Position-Vector3.new(x or 0,4.2,z or 0)).Magnitude < .25, "Test mark missed")
end
local function close(actual, expected, tolerance)
	assert(math.abs(actual-expected) <= tolerance, tostring(actual) .. " expected " .. expected)
end
local function health(name)
	return lane[name].Humanoid.Health
end
local function cast(slot, x, z, direction)
	reset(x,z)
	local origin = root.Position
	local flags = {warning=false,trail=false,hit=false}
	local start = time()
	local distance = 0
	moves:FireServer("XLR8",slot,direction)
	repeat
		task.wait(.02)
		distance = math.max(distance,(root.Position-origin).Magnitude)
		if workspace.SpeedEffects:FindFirstChild("Unblockable") then flags.warning=true end
		if root:FindFirstChild("SpeedRibbon",true) then flags.trail=true end
		if workspace.SpeedEffects:FindFirstChild("HitReadout") then flags.hit=true end
	until time()-start >= 1.12
	assert(humanoid.AutoRotate and not root:FindFirstChild("XLR8Drive"), "Drive leaked")
	assert(flags.trail or reduced, "Trail missing")
	if slot >= 4 then assert(flags.warning,"Guard bypass missing path warning") end
	print("Slot",slot, "Peak displacement",distance,"Hit feedback",flags.hit)
	return (slot==3 and distance or (root.Position-origin).Magnitude)
end
local startCharge = player:GetAttribute("UltimateCharge")
local first = health("Pacer")
close(cast(1,0,0,Vector3.xAxis),14,2)
close(root.Position.X,14,2)
close(health("Pacer"),first,.01)
close(player:GetAttribute("UltimateCharge"),startCharge,.001)
close(cast(2),24,2)
close(first-health("Pacer"),18,.01)
close(player:GetAttribute("UltimateCharge"),math.min(1,startCharge+.18),.001)
local before=health("Anchor")
close(cast(4),42,2)
close(before-health("Anchor"),32,.01)
local guarded = health("Guard")
cast(5)
close(root.Position.X,10,2)
close(root.Position.Z,0,2)
close(guarded-health("Guard"),24,.01)
local position = lane.Pacer:GetPivot().Position
local defended = lane.Guard:GetPivot().Position
guarded = health("Guard")
close(cast(3),14,2)
assert((position-lane.Pacer:GetPivot().Position).Magnitude > 2, "Missing pull")
close((defended-lane.Guard:GetPivot().Position).Magnitude,0,.05)
close(guarded-health("Guard"),1.2,.01)
reset(8,-5)
guarded = health("Guard")
input:FireServer("Punch",true)
task.wait(.56)
close(health("Guard"),guarded,.01)
reset(0,0)
task.wait(.8)
assert(#workspace.SpeedEffects:GetChildren()==0, "Stale effect")
return "Passed five casts, guard, pull, charge, recovery and VFX cleanup"
