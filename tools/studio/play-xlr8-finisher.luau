-- Fresh solo Studio Play. Select XLR8, stand still, run on Server then Client.
-- Only the test harness can position the tester. Punch requests carry no target.
local Run = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
local lane = workspace:WaitForChild("SpeedPractice", 10)
assert(Run:IsStudio() and Run:IsRunning() and #game.Players:GetPlayers() == 1 and lane)
local function now()
	return workspace:GetServerTimeNow()
end

if Run:IsServer() then
	-- Exercise real joints as well as the anchored practice shapes. The root
	-- motor must stay intact while the neck is temporarily socket-driven.
	local ragdoll = require(game.ServerScriptService.FinisherRagdoll)
	local dummy = Instance.new("Model")
	dummy.Name = "StudioFinisherDummy"
	local function part(name, y)
		local obj = Instance.new("Part")
		obj.Name, obj.Position, obj.CanCollide = name, Vector3.new(0, y, 0), false
		obj.Size = Vector3.one
		obj.Parent = dummy
		return obj
	end
	local function motor(name, a, b)
		local joint = Instance.new("Motor6D")
		joint.Name, joint.Part0, joint.Part1 = name, a, b
		joint.C0 = a.CFrame:ToObjectSpace(b.CFrame)
		joint.Parent = a
		return joint
	end
	local base, torso, head = part("HumanoidRootPart", 100), part("UpperTorso", 101), part("Head", 102)
	local spine, neck = motor("Root", base, torso), motor("Neck", torso, head)
	local h = Instance.new("Humanoid")
	h.RequiresNeck = false
	h.Parent = dummy
	dummy.Parent = workspace
	game.Debris:AddItem(dummy, 3)
	ragdoll(dummy, base, Vector3.new(0, 0, -1))
	assert(dummy:GetAttribute("Ragdolled") and not neck.Enabled and spine.Enabled)
	assert(torso:FindFirstChildOfClass("BallSocketConstraint") and h.PlatformStand and not h.AutoRotate)
	task.wait(.75)
	assert(dummy:GetAttribute("Ragdolled") == nil and neck.Enabled and spine.Enabled)
	assert(h.AutoRotate and not h.PlatformStand and not h.RequiresNeck and h.Health > 0)
	assert(not dummy:FindFirstChild("FinisherJoint", true), "Temporary joints leaked")
	dummy:Destroy()

	local tester = game.Players:GetPlayers()[1]
	local marks = Instance.new("RemoteFunction")
	marks.Name = "StudioFinisherMarks"
	local npc, stats, origin, pose
	local links = {}
	local function disconnect()
		for _, link in links do link:Disconnect() end
		table.clear(links)
	end
	marks.Destroying:Once(disconnect)
	marks.OnServerInvoke = function(player, mode)
		assert(player == tester and #game.Players:GetPlayers() == 1)
		if mode == "results" then
			disconnect()
			stats.health = npc.Humanoid.Health
			stats.shift = npc.PrimaryPart.Position - origin
			stats.recovered = npc:GetAttribute("Ragdolled") == nil
				and npc.Head.CFrame:FuzzyEq(npc.PrimaryPart.CFrame * pose, .01)
			return stats
		end
		if mode == "miss" or mode == "return" then
			assert(npc == lane.Pacer)
			npc:PivotTo(CFrame.new(0, 4, mode == "miss" and -20 or -12))
			return
		end
		assert(mode == "Pacer" or mode == "Guard")
		disconnect()
		npc = lane[mode]
		local guard = mode == "Guard"
		origin = guard and Vector3.new(8, 4, -9) or Vector3.new(0, 4, -12)
		assert(npc:GetAttribute("Blocking") == guard and not npc:GetAttribute("Ragdolled"))
		npc:PivotTo(CFrame.new(origin))
		npc.Humanoid.Health = 120
		pose = npc.PrimaryPart.CFrame:ToObjectSpace(npc.Head.CFrame)
		local root = player.Character.HumanoidRootPart
		root.CFrame = CFrame.new(origin + Vector3.new(0, .2, 4))
		root.AssemblyAngularVelocity, root.AssemblyLinearVelocity = Vector3.zero, Vector3.zero
		stats = { swings = 0, falls = 0, headDrop = 0 }
		-- Capture brief transitions on the server independently of client latency.
		links[1] = tester:GetAttributeChangedSignal("XLR8Action"):Connect(function()
			stats.swings += 1
			if stats.swings == 4 then stats.fourth = now() end
		end)
		links[2] = npc:GetAttributeChangedSignal("Ragdolled"):Connect(function()
			if npc:GetAttribute("Ragdolled") then
				stats.falls += 1
				stats.start = now()
				stats.landing = npc.PrimaryPart.Position - origin
			else
				stats.finish = now()
			end
		end)
		links[3] = Run.Heartbeat:Connect(function()
			stats.headDrop = math.max(stats.headDrop, origin.Y + pose.Y - npc.Head.Position.Y)
		end)
	end
	marks.Parent = Replicated
	game.Debris:AddItem(marks, 120)
	return "Motor recovery passed. Run the same file on Client within 90 seconds."
end

local tester = game.Players.LocalPlayer
assert(tester:GetAttribute("ActiveAlien") == "XLR8" and not tester:GetAttribute("UltimateActive"))
local marks = Replicated:WaitForChild("StudioFinisherMarks", 5)
local input = Replicated.XLR8Input
local function run(name, miss)
	marks:InvokeServer(name)
	task.wait(.32)
	local npc = lane[name]
	local origin = npc.PrimaryPart.Position
	for i = 1, 4 do
		local previous = tester:GetAttribute("XLR8Action")
		local sent = now()
		input:FireServer("Punch", true)
		repeat task.wait() until tester:GetAttribute("XLR8Action") ~= previous or now() - sent > .7
		local action = tester:GetAttribute("XLR8Action")
		assert(action ~= previous and action:match("^Punch"), "Punch rejected at " .. i)
		local started = tonumber(action:match("@([%d.]+)$"))
		if i < 4 then
			task.wait(math.max(0, started + .39 - now()))
			if not miss then
				assert((npc.PrimaryPart.Position - origin).Magnitude < .05, "Target moved before the fourth punch")
				local expected = name == "Guard" and 120 or ({113, 105, 95})[i]
				assert(npc.Humanoid.Health == expected, "Unexpected health after punch " .. i)
			elseif i == 2 or i == 3 then
				marks:InvokeServer(i == 2 and "miss" or "return")
			end
			task.wait(math.max(0, started + .52 - now()))
		else
			-- Beyond the normal jab window, but still in fourth-swing recovery.
			task.wait(math.max(0, started + .43 - now()))
			input:FireServer("Punch", true)
			task.wait(.72)
		end
	end
	local s = marks:InvokeServer("results")
	assert(s.swings == 4 and s.recovered, "Fifth punch accepted or pose failed to recover")
	if name == "Guard" or miss then
		assert(s.health == (miss and 98 or 120) and s.falls == 0 and s.shift.Magnitude < .05,
			"Blocked or missed swing counted toward the finisher")
	else
		local push = Vector3.new(0, 0, -2)
		assert(s.health == 88 and s.falls == 1 and s.headDrop > 1, "Expected one physical tumble at 88 HP")
		assert((s.landing - push).Magnitude < .05 and (s.shift - push).Magnitude < .05, "Expected two studs before fall")
		assert(math.abs(s.start - s.fourth - .33) < .18 and math.abs(s.finish - s.start - .5) < .13,
			"Unexpected ragdoll timing")
		print("Pacer HP", s.health, "Z", origin.Z + s.shift.Z, "fall/recovery", s.start - s.fourth, s.finish - s.fourth)
	end
end
run("Pacer", false)
run("Guard", false)
run("Pacer", true)
return "Passed four-hit shove, half-second tumble, recovery, fifth-input lock, guard and missed third punch"
