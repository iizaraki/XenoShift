-- Fresh solo Studio Play. Select XLR8. Run this once on Server and once on Client.
-- The temporary server reset uses fixed marks and resets the four practice targets.
local Run = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
assert(Run:IsStudio() and Run:IsRunning() and #game.Players:GetPlayers() == 1)
if Run:IsServer() then
	local player = game.Players:GetPlayers()[1]
	local reset = Instance.new("RemoteFunction")
	reset.Name = "StudioSpeedMarks"
	local originals = {}
	for _, npc in workspace.SpeedPractice:GetChildren() do originals[npc] = npc:GetPivot() end
	local marks = {Vector3.new(0,4.2,0),Vector3.new(8,4.2,-5)}
	reset.OnServerInvoke = function(p, index)
		if p ~= player or not marks[index] then return end
		local root = player.Character.HumanoidRootPart
		assert(not root:FindFirstChild("XLR8Drive"))
		for npc, cf in originals do
			if npc.Parent then
				npc.Humanoid.Health = npc.Humanoid.MaxHealth
				npc:PivotTo(cf)
			end
		end
		root.CFrame = CFrame.new(marks[index])
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
	reset.Parent = Replicated
	game.Debris:AddItem(reset,155)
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
local function now()
	return workspace:GetServerTimeNow()
end
local kit = require(Replicated.HudKits).XLR8
local function cast(slot)
	reset(0,0)
	local flags = {}
	local peak, duration = 0, kit.actionTimes[slot]
	local start = now()
	local x0 = player:GetAttribute("XLR8Action")
	moves:FireServer("XLR8",slot)
	repeat
		task.wait(.035)
		local position = root.Position
		peak = math.max(peak,(position-Vector3.new(0,4.2,-6)).Magnitude)
		if root:FindFirstChild("SpeedRibbon",true) then flags.trail=true end
		for _,v in workspace.SpeedEffects:GetChildren() do flags[v.Name]=true end
	until now()-start >= duration+.42
	assert(player:GetAttribute("XLR8Action")~=x0, "Action rejected or interrupted")
	assert(humanoid.AutoRotate and not root:FindFirstChild("XLR8Drive"), "Drive leaked")
	assert(reduced or (flags.trail and flags.Arc), "Trail or electricity missing")
	assert(flags.HitReadout, "No target feedback")
	if slot >= 3 then assert(flags.Unblockable,"Missing path warning") end
	if slot == 2 then
		assert(peak > 13 and peak < 21.5, "Orbit did not expand")
		assert(root.Position.Z > 7 and root.Position.Z <= 15, "Last lap hit scenery")
	end
	print("Slot",slot,"end point",root.Position,"peak radius",peak)
end
assert(player:GetAttribute("UltimateCharge")==0,"Fresh form required")
local function activate()
	Replicated.TransformInput:FireServer("XLR8","XLR8","Ultimate")
	task.wait(.35)
end
activate()
assert(not player:GetAttribute("UltimateActive"), "Early activation")
reset(8,-5)
input:FireServer("Punch",true)
task.wait(.6)
close(health("Guard"),120,.01)
moves:FireServer("XLR8",5)
task.wait(.18)
assert(not root:FindFirstChild("XLR8Drive"),"Retired slot admitted")
cast(1)
close(root.Position.Z,-8,1)
close(health("Pacer"),52,.01)
close(player:GetAttribute("UltimateCharge"),.68,.001)
cast(4)
close(health("Guard"),58,.01)
close(root.Position.Z,0,.6)
cast(3)
close(root.Position.Z,-54,1)
close(health("Anchor"),44,.01)
cast(2)
close(health("Pacer"),54,.01)
close(health("Guard"),113.4,.01)
assert((lane.Pacer:GetPivot().Position-Vector3.new(0,4,-6)).Magnitude < 2,"Missing pull")
assert((lane.Guard:GetPivot().Position-Vector3.new(8,4,-9)).Magnitude < .1,"Guard pulled")
assert(player:GetAttribute("UltimateCharge")==1)
activate()
local expiry = assert(player:GetAttribute("XLR8UltimateEndsAt"))
assert(player:GetAttribute("UltimateActive") and player:GetAttribute("UltimateCharge")==0)
close(expiry-now(),29.65,.6)
close(humanoid.WalkSpeed,48,.01)
cast(1)
close(health("Pacer"),18,.01)
assert(player:GetAttribute("UltimateCharge")==0, "Ultimate refilled itself")
reset(0,0)
input:FireServer("Ultra",true)
task.wait(.24)
assert(reduced or workspace.SpeedEffects:FindFirstChild("MachRing"),"Missing launch ring")
task.wait(.56)
local start = assert(player:GetAttribute("XLR8UltraAt"))
local ready = assert(player:GetAttribute("XLR8UltraReady"))
close(ready-start,40,.01)
close(root.Position.Z,-44,2)
close(humanoid.WalkSpeed,150,.01)
task.wait(math.max(0,start+14.6-now()))
assert(player:GetAttribute("XLR8UltraAt")==start)
task.wait(1)
assert(not player:GetAttribute("XLR8UltraAt"))
close(humanoid.WalkSpeed,48,.01)
input:FireServer("Ultra",true)
task.wait(.35)
assert(not player:GetAttribute("XLR8UltraAt"),"Recharged too early")
task.wait(math.max(0,expiry+.7-now()))
assert(not player:GetAttribute("UltimateActive") and player:GetAttribute("UltimateCharge")==0)
close(humanoid.WalkSpeed,36,.01)
assert(#workspace.SpeedEffects:GetChildren()==0 and not root:FindFirstChild("SpeedRibbon",true), "Stale effect")
task.wait(math.max(0,ready+.2-now()))
reset(0,0)
input:FireServer("Ultra",true)
task.wait(.7)
close(root.Position.Z,-33,2)
close(humanoid.WalkSpeed,112,.01)
return "Passed four moves, guard, pull, activation, expiry, boost cooldown, VFX and recovery"
