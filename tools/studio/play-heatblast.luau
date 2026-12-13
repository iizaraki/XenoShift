-- Solo Studio Play > Client. Select Heatblast with fresh cooldowns, then
-- stand still on a level street with at least 55 clear studs toward world -Z.
local Run = game:GetService("RunService")
local Replicated = game:GetService("ReplicatedStorage")
local p = game.Players.LocalPlayer
assert(Run:IsStudio() and Run:IsRunning() and Run:IsClient() and #game.Players:GetPlayers() == 1)
assert(p:GetAttribute("ActiveAlien") == "Heatblast" and not p:GetAttribute("UltimateActive"))
local character = p.Character
local body, root = character.AlienBody, character.HumanoidRootPart
local input, moves = Replicated.XLR8Input, Replicated.MoveInput
local kit = require(Replicated.HudKits).Heatblast
local bones = {}
for _, node in body:GetDescendants() do
	if node:IsA("Bone") then table.insert(bones, node) end
end
assert(#bones > 0, "Heatblast has no mounted bones")
local hands = {assert(body:FindFirstChild("Hand.L", true)), assert(body:FindFirstChild("Hand.R", true))}
local function now()
	return workspace:GetServerTimeNow()
end
local began = now()
local result = {movingBones = {}, count = 0, samples = 0}
-- A remodel carries a weighted flame tip. Retain support for the old rig
-- so the same check can be run after restoring the previous template.
local crown = body:GetAttribute("HeatblastRemodel") and assert(body:FindFirstChild("FX_Crown", true))
local reduced = game:GetService("GuiService").ReducedMotionEnabled
local endpoints = {}
if crown then
	local vents = 0
	for _, item in body:GetDescendants() do
		if item:IsA("Beam") and item.Name == "HeatblastTongue" then table.insert(endpoints, item) end
		if item:IsA("Attachment") and item.Name == "HeatblastVent" then vents += 1 end
	end
	assert(#endpoints == 3 and vents == 12, "Missing flame anchors")
	result.crownDegrees = {}
end
local function clip(name, duration, action)
	local low, high = math.huge, 0
	local requested = now()
	local first, last, stamp
	local refs, moved, wrists = {}, {}, {}
	local frames, count = 0, 0
	local guardLift = 0
	repeat
		Run.PostSimulation:Wait()
		local t = now()
		assert(t - began < 23 and body.Parent == character, "Session interrupted at " .. name)
		if action and not stamp then
			local cue = p:GetAttribute("HeatblastAction") or ""
			stamp = tonumber(cue:match("^" .. name .. "@([%d.]+)$"))
		end
		if body:GetAttribute("PlayingClip") == name then
			first = first or t
			last = t
			-- Skip the crossfade on loops so breathing and strides must move
			-- the rig themselves. Measure in local space, independent of travel.
			if action or t - first >= .11 then
				frames += 1
				if crown then
					local angle = math.deg(select(2, crown.Transform:ToAxisAngle()))
					low, high = math.min(low, angle), math.max(high, angle)
					for _, beam in endpoints do
						local length = (beam.Attachment1.WorldPosition - beam.Attachment0.WorldPosition).Magnitude
						assert(beam.Enabled and length > .27 and length < 1.12, "Crown detached during " .. name)
					end
				end
				for _, bone in bones do
					if moved[bone] then continue end
					local pose = bone.Transform
					local ref = refs[bone]
					if not ref then
						refs[bone] = pose
					elseif (pose.Position - ref.Position).Magnitude > .0002
						or (pose.UpVector - ref.UpVector).Magnitude > .0002
						or (pose.RightVector - ref.RightVector).Magnitude > .0002 then
						moved[bone] = true
						count += 1
					end
				end
				if name == "GuardHold" then
					for _, hand in hands do
						local point = root.CFrame:PointToObjectSpace(hand.TransformedWorldCFrame.Position)
						wrists[hand] = wrists[hand] or point
						guardLift = math.max(guardLift, (point - wrists[hand]).Magnitude)
					end
				end
			end
		elseif first then
			break
		end
		if first and t - first >= duration then break end
		assert(first or t - requested < 1, "Missing " .. name .. ", playing " .. tostring(body:GetAttribute("PlayingClip")))
	until false
	assert(not action or stamp, "No server cue for " .. name)
	assert(frames >= 2 and count > 0, name .. " lacked animated Bone.Transform samples (" .. frames .. " frames)")
	if name == "GuardHold" then
		assert(p:GetAttribute("Blocking") and guardLift > .0002, "Guard held without visible hand motion")
		result.guardHandStuds = math.round(guardLift * 10000) / 10000
	elseif name == "FireSurf" then
		assert(last - first > 2.65, "Fire Surf ended early")
		result.surfSeconds = math.round((last - first) * 100) / 100
	end
	if crown then
		result.crownDegrees[name] = {minimum = low, maximum = high}
		if reduced then
			assert(high < .1, "Crown sway stayed active with reduced motion")
		elseif name == "Ready" then
			assert(high - low > 1, "Crown was static at idle")
		elseif name == "Sprint" then
			assert(high > 18 and high > result.crownDegrees.Ready.maximum, "Crown did not lean back during sprint")
		end
	end
	result.movingBones[name] = count
	result.samples += frames
	result.count += 1
	if action and name ~= "GuardEnter" then task.wait(math.max(.15, stamp + duration + .15 - now())) end
end

local moving, sprint, guard = false, false, false
local function stop()
	if moving then
		Run:UnbindFromRenderStep("HeatblastTestMovement")
		p:Move(Vector3.zero, false)
		moving = false
	end
	if sprint then input:FireServer("Sprint", false) sprint = false end
	if guard then input:FireServer("Guard", false) guard = false end
end
local ok, reason = pcall(function()
	clip("Ready", .85)
	local start = root.Position
	moving = true
	Run:BindToRenderStep("HeatblastTestMovement", Enum.RenderPriority.Input.Value + 1, function()
		p:Move(Vector3.new(0, 0, -1), false)
	end)
	clip("Run", .55)
	assert(start.Z - root.Position.Z > 1, "Run blocked")
	start = root.Position
	sprint = true
	input:FireServer("Sprint", true)
	clip("Sprint", .55)
	assert(p:GetAttribute("HeatblastSprint") and start.Z - root.Position.Z > 1, "Sprint blocked or not admitted")
	stop()
	task.wait(.2)
	assert(not p:GetAttribute("HeatblastSprint"), "Sprint stuck")
	-- Blender source at 24 fps. Left jab, right hook, left uppercut.
	for i, frames in {13, 16, 18} do
		input:FireServer("Punch", true)
		clip("Punch0" .. i, frames / 24, true)
	end
	guard = true
	input:FireServer("Guard", true)
	clip("GuardEnter", 7 / 24, true)
	clip("GuardHold", .85)
	input:FireServer("Guard", false)
	guard = false
	clip("GuardExit", 8 / 24, true)
	assert(not p:GetAttribute("Blocking"), "Guard stuck")
	for slot, name in {"Fireball", "FlameBurst", "JetDash", "FlamePillar", "Firebreak"} do
		assert(kit.moves[slot]:gsub(" ", "") == name, "Unexpected kit order")
		moves:FireServer("Heatblast", slot)
		clip(name, kit.actionTimes[slot], true)
	end
	input:FireServer("Ultra", true)
	clip("FireSurf", 3, true)
	assert(body:GetAttribute("PlayingClip") == "Ready", "Did not return to Ready after Fire Surf")
end)
stop()
result.elapsed = math.round((now() - began) * 100) / 100
result.passed = ok and result.count == 15
result.reason = reason
return result
