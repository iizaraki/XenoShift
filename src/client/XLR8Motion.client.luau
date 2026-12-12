-- Client playback of the packed 60 Hz Blender keys on each visible Studio rig.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tracks = require(Replicated:WaitForChild("XLR8Clips"))
local times = require(Replicated:WaitForChild("HudKits")).XLR8.actionTimes
local data = tracks.data
local stride = 6 + #tracks.names * 8
local read = buffer.readi16
local rigs = {}

-- The packer stores rotations in a common rest basis. Swap limbs and
-- reflect across the sagittal plane before converting to the rig basis.
local opposite = {}
for i, name in tracks.names do
	local other = name:gsub("%.[LR]$", {[".L"] = ".R", [".R"] = ".L"})
	opposite[i] = table.find(tracks.names, other) or i
end

local function bind(body, root)
	local state = {body = body, joints = {}, elapsed = 0}
	for i, name in tracks.names do
		local b = body:FindFirstChild(name, true)
		if not b or not b:IsA("Bone") then return end
		local bind = root.CFrame:ToObjectSpace(b.WorldCFrame).Rotation
		state.joints[i] = {bone = b, basis = bind, inverse = bind:Inverse(), start = b.Transform}
	end
	-- Imported hip-to-root separation divided by the same distance in Blender.
	local hips = body:FindFirstChild("Hips", true)
	local origin = body:FindFirstChild("Root", true)
	state.scale = (hips.WorldPosition - origin.WorldPosition).Magnitude / Vector3.new(0, 1.81, 0.15).Magnitude
	return state
end

local function sample(base, i, scale, mirror)
	if mirror then i = opposite[i] end
	local j = base + 6 + (i - 1) * 8
	local x, y, z = 0, 0, 0
	if tracks.names[i] == "Hips" then
		x = read(data, base) * scale / 8192
		y = read(data, base + 2) * scale / 8192
		z = read(data, base + 4) * scale / 8192
	end
	local side = mirror and -1 or 1
	return CFrame.new(x * side, y, z, read(data, j)/32767, read(data, j+2)*side/32767,
		read(data, j+4)*side/32767, read(data, j+6)/32767)
end

-- Return a zero-based source frame on the shared server timeline.
-- Sample only the strike portion of each hook, with live strides between.
local function actionFrame(key, age)
	if key == "PassingStrike" or key == "SkidSweep" then
		local passing = key == "PassingStrike"
		local duration = times[passing and 1 or 4]
		if age >= duration then return end
		local part = duration / 3
		local beat = math.floor(age / part)
		local contact = (beat + 0.5) * part
		local frame = passing and 10 + (age - contact) * 42 or 19 + (age - contact) * 32
		if frame >= 2 and frame <= tracks.clips[key].intervals - 2 then
			return key, frame, beat == 1
		end
		return "Sprint", age * 60
	elseif key == "VortexRun" then
		if age >= times[2] then return end
		-- Keep the bank through all four laps. Only enter and release once.
		-- Repeat the matching 17-frame stride, blending its last three frames.
		local u = age / times[2]
		local extra = 18 * 17
		local frame = u * (0.82 + 0.18 * u) * (48 + extra)
		if frame < 11 then return key, frame end
		if frame >= 11 + extra then return key, frame - extra end
		frame = 11 + (frame - 11) % 17
		return key, frame, false, math.max(0, (frame - 25) / 3)
	elseif key == "RedlineRush" then
		if age >= times[3] then return end
		if age < 0.65 then return key, age / 0.65 * 13 end
		local dash = (times[3] - 0.65 - 0.2) / 3
		local t = age - 0.65
		if t >= 3 * dash then return key, 37 + (t - 3 * dash) * 40 end
		local phase = t % dash
		if phase < 0.2 then return key, 13 + phase * 60 end
		if phase > dash - 0.18 and t < 2 * dash then
			return key, 13 - (dash - phase) * 60
		end
		return "Sprint", t * 72
	elseif key == "UltraSpeedEnter" then
		if age < 0.4 then return key, age / 0.4 * tracks.clips[key].intervals end
	elseif key == "UltraSpeedExit" or key == "GuardEnter" or key == "GuardExit"
		or key == "Punch01" or key == "Punch02" or key == "Punch03" then
		if age * 60 < tracks.clips[key].intervals then return key, age * 60 end
	end
end

local function selectClip(p, root, now)
	local action = p:GetAttribute("XLR8Action")
	if action then
		local key, stamp = action:match("^(%w+)@([%d%.]+)$")
		if key and tonumber(stamp) then
			local clip, frame, mirror, seam = actionFrame(key, math.max(0, now - tonumber(stamp)))
			if clip then return clip, frame, action, mirror, seam end
		end
	end
	if p:GetAttribute("Blocking") then return "GuardHold" end
	local velocity = root.AssemblyLinearVelocity
	local moving = Vector3.new(velocity.X, 0, velocity.Z).Magnitude > 1.2
	if not moving then return "Ready" end
	if p:GetAttribute("XLR8UltraAt") then return "UltraSpeed" end
	return p:GetAttribute("XLR8Sprint") and "Sprint" or "Run"
end

local function step(p, root, state, now, dt)
	local key, sourceFrame, token, mirror, seam = selectClip(p, root, now)
	local clip = tracks.clips[key]
	if state.key ~= key or state.token ~= token then
		state.key, state.token, state.elapsed = key, token, 0
		for _, joint in state.joints do joint.start = joint.bone.Transform end
		state.body:SetAttribute("PlayingClip", key)
	end
	state.elapsed += dt
	local rate = (key == "Sprint" or key == "Run" or key == "UltraSpeed")
		and p:GetAttribute("UltimateActive") and 1.2 or 1
	local frame = sourceFrame or state.elapsed * 60 * rate
	frame = clip.loop and frame % clip.intervals or math.min(frame, clip.intervals)
	local index = math.floor(frame)
	local a = clip.offset + index * stride
	local b = index < clip.intervals and a + stride or a
	local blend = math.min(1, state.elapsed / (clip.loop and 0.095 or 0.06))
	for i, joint in state.joints do
		local rotation = sample(a, i, state.scale, mirror):Lerp(sample(b, i, state.scale, mirror), frame - index)
		if seam and seam > 0 then
			local c = a - 17 * stride
			local nextStride = sample(c, i, state.scale):Lerp(sample(c + stride, i, state.scale), frame - index)
			rotation = rotation:Lerp(nextStride, seam)
		end
		local target = joint.inverse * rotation * joint.basis
		joint.bone.Transform = blend < 1 and joint.start:Lerp(target, blend) or target
	end
end

local active = {}
local function watch(p)
	local function changed()
		active[p] = p:GetAttribute("ActiveAlien") == "XLR8" or nil
		if not active[p] then rigs[p] = nil end
	end
	p:GetAttributeChangedSignal("ActiveAlien"):Connect(changed)
	changed()
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(p) active[p], rigs[p] = nil, nil end)
for _, p in Players:GetPlayers() do watch(p) end

RunService.PreSimulation:Connect(function(dt)
	if not next(active) then return end
	local now = workspace:GetServerTimeNow()
	for p in active do
		local c = p.Character
		local body = c and c:FindFirstChild("AlienBody")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if not root or not body or body:GetAttribute("RosterIndex") ~= 3 then rigs[p] = nil continue end
		if p ~= Players.LocalPlayer and (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > 320 then continue end
		local state = rigs[p]
		if not state or state.body ~= body then
			state = bind(body, root)
			rigs[p] = state
		end
		if state then step(p, root, state, now, dt) end
	end
end)
