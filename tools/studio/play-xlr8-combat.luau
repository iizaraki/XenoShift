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
	local marks = {Vector3.new(0,4.2,0),Vector3.new(8,4.2,-5),Vector3.new(0,664,0),Vector3.new(0,4.2,0)}
	local platform = Instance.new("Part")
	platform.Anchored = true
	platform.Size = Vector3.new(240,1,1100)
	platform.Position = Vector3.new(0,660,0)
	platform.Name = "TestRunway"
	platform.Parent = workspace
	local tracker
	local crossings, turns, hits, previous
	local connections = {}
	for npc in originals do
		table.insert(connections,npc.Humanoid.HealthChanged:Connect(function()
			if hits then hits[npc.Name] += 1 end
		end))
	end
	reset.Destroying:Once(function()
		if tracker then tracker:Disconnect() end
		for _,connection in connections do connection:Disconnect() end
		platform:Destroy()
	end)
	reset.OnServerInvoke = function(p, index)
		if p ~= player then return end
		if index == "results" then return crossings,turns,hits end
		if not marks[index] then return end
		local root = player.Character.HumanoidRootPart
		assert(not root:FindFirstChild("XLR8Drive"))
		if tracker then tracker:Disconnect() end
		hits = nil
		for npc, cf in originals do
			assert(npc.Parent, "Start a fresh solo session")
			-- Keep both lane targets alive through all 135 damage in Thunder Run.
			npc.Humanoid.MaxHealth = index == 4 and 200 or 120
			npc.Humanoid.Health = npc.Humanoid.MaxHealth
			npc:PivotTo(cf)
		end
		root.CFrame = CFrame.new(marks[index])
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		crossings, turns, previous = 0, 0, marks[index]
		local eye = Vector3.new(0,0,-6)
		-- Measure the real trajectory on the server, independent of phase math.
		tracker = Run.PostSimulation:Connect(function()
			if not root:FindFirstChild("XLR8Drive") then return end
			if not hits then hits = {Anchor=0, Pacer=0, Guard=0, Runner=0} end
			local current = root.Position
			if (current.Z < -27) ~= (previous.Z < -27) then crossings += 1 end
			local a,b = previous-eye,current-eye
			turns += math.atan2(a.Z*b.X-a.X*b.Z,a.X*b.X+a.Z*b.Z)/(2*math.pi)
			previous = current
		end)
	end
	reset.Parent = Replicated
	game.Debris:AddItem(reset,190)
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
local function reset(x,z,tough)
	Replicated.StudioSpeedMarks:InvokeServer(tough and 4 or x == 8 and 2 or 1)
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
local function cast(slot,boosted)
	reset(0,0,boosted and slot == 3)
	local name = boosted and kit.ultimateMoves[slot] or kit.moves[slot]:gsub(" ","")
	local chest = character.AlienBody:FindFirstChild("Chest",true)
	local startPose = chest.Transform
	local flags = {}
	local peak, duration = 0, kit.actionTimes[slot]
	close(duration,({2.88,4.8,3.2,3.6})[slot],.0001)
	local start = now()
	local x0 = player:GetAttribute("XLR8Action")
	moves:FireServer("XLR8",slot)
	repeat
		task.wait(.035)
		local position = root.Position
		if character.AlienBody:GetAttribute("PlayingClip") == name then
			local _,twist = startPose:ToObjectSpace(chest.Transform):ToAxisAngle()
			if math.abs(twist)>.035 then flags.pose=true end
		end
		peak = math.max(peak,(position-Vector3.new(0,4.2,-6)).Magnitude)
		if root:FindFirstChild("SpeedRibbon",true) then flags.trail=true end
		for _,v in workspace.SpeedEffects:GetChildren() do flags[v.Name]=true end
	until now()-start >= duration+.42
	assert(player:GetAttribute("XLR8Action")~=x0, "Action rejected or interrupted")
	assert(humanoid.AutoRotate and not root:FindFirstChild("XLR8Drive"), "Drive leaked")
	assert(reduced or (flags.trail and flags.Arc), "Trail or electricity missing")
	assert(flags.pose,"Missing motion for "..name)
	assert(flags.HitReadout, "No target feedback")
	if slot >= 3 then assert(flags.Unblockable,"Missing path warning") end
	if slot == 2 then
		assert(peak > 13 and peak < 21.5, "Orbit did not expand")
		assert(root.Position.Z > 7 and root.Position.Z <= 15, "Last lap hit scenery")
	end
	local crossings,turns,hits = Replicated.StudioSpeedMarks:InvokeServer("results")
	local target = slot == 4 and "Guard" or slot == 3 and "Anchor" or "Pacer"
	local expected = (boosted and {13,16,18,11} or {11,12,18,9})[slot]
	assert(hits[target] == expected, target.." received "..hits[target].." hits, expected "..expected)
	if slot == 2 then close(turns,expected,.04) end
	if slot == 3 then assert(crossings == 18, "Expected 18 crossings") end
	print("Slot",slot,"end point",root.Position,"peak radius",peak,"hits",hits[target])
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
close(health("Pacer"),48,.01)
close(player:GetAttribute("UltimateCharge"),.144,.001)
cast(3)
close(root.Position.Z,0,1)
close(health("Anchor"),30,.01)
close(player:GetAttribute("UltimateCharge"),.504,.001)
activate()
assert(not player:GetAttribute("UltimateActive"),"252 damage should not fill the meter")
cast(4)
close(health("Guard"),48,.01)
close(root.Position.Z,0,.6)
cast(2)
close(health("Pacer"),48,.01)
close(health("Guard"),112.8,.01)
assert((lane.Pacer:GetPivot().Position-Vector3.new(0,4,-6)).Magnitude < 2,"Missing pull")
assert((lane.Guard:GetPivot().Position-Vector3.new(8,4,-9)).Magnitude < .1,"Guard pulled")
-- A partial Vortex can miss the outer target. Earn the last hits with a
-- fresh attack if needed, keeping slot 1 ready for the Ultimate check.
if player:GetAttribute("UltimateCharge") < 1 then
	task.wait(3.5)
	cast(3)
end
assert(player:GetAttribute("UltimateCharge")==1)
activate()
local expiry = assert(player:GetAttribute("XLR8UltimateEndsAt"))
assert(player:GetAttribute("UltimateActive") and player:GetAttribute("UltimateCharge")==0)
close(expiry-now(),44.65,.6)
close(humanoid.WalkSpeed,48,.01)
cast(1,true)
close(health("Pacer"),12,.01)
assert(player:GetAttribute("UltimateCharge")==0, "Ultimate refilled itself")
local function boost(speed, distance)
	Replicated.StudioSpeedMarks:InvokeServer(3)
	task.wait(.64)
	input:FireServer("Ultra",true)
	task.wait(.24)
	assert(reduced or workspace.SpeedEffects:FindFirstChild("MachRing"),"Missing launch ring")
	task.wait(.56)
	close(root.Position.Z,-distance,3)
	close(humanoid.WalkSpeed,speed,.01)
	local started = assert(player:GetAttribute("XLR8UltraAt"))
	local ready = assert(player:GetAttribute("XLR8UltraReady"))
	close(ready-started,40,.01)
	return started, ready
end
local start, ready = boost(600,176)
task.wait(math.max(0,start+14.6-now()))
assert(player:GetAttribute("XLR8UltraAt")==start)
task.wait(1)
assert(not player:GetAttribute("XLR8UltraAt"))
close(humanoid.WalkSpeed,48,.01)
input:FireServer("Ultra",true)
task.wait(.35)
assert(not player:GetAttribute("XLR8UltraAt"),"Recharged too early")
cast(3,true)
close(health("Anchor"),65,.01)
cast(2,true)
close(health("Pacer"),12,.01)
cast(4,true)
close(health("Guard"),12,.01)
task.wait(math.max(0,expiry+.8-now()))
assert(not player:GetAttribute("UltimateActive") and player:GetAttribute("UltimateCharge")==0)
close(humanoid.WalkSpeed,36,.01)
assert(#workspace.SpeedEffects:GetChildren()==0 and not root:FindFirstChild("SpeedRibbon",true), "Stale effect")
task.wait(math.max(0,ready+.2-now()))
boost(224,66)
return "Passed physical crossings, hits, pulls, meter gate, stronger forms, expiry, recharge and VFX"
