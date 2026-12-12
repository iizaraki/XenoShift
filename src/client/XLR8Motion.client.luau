-- Client playback of the packed 60 Hz Blender keys on each visible Studio rig.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tracks = require(Replicated:WaitForChild("XLR8Clips"))
local data = tracks.data
local stride = 6 + #tracks.names * 8
local read = buffer.readi16
local rigs = {}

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

local function sample(base, i, scale)
	local j = base + 6 + (i - 1) * 8
	local x, y, z = 0, 0, 0
	if tracks.names[i] == "Hips" then
		x = read(data, base) * scale / 8192
		y = read(data, base + 2) * scale / 8192
		z = read(data, base + 4) * scale / 8192
	end
	return CFrame.new(x, y, z, read(data, j)/32767, read(data, j+2)/32767,
		read(data, j+4)/32767, read(data, j+6)/32767)
end

local function selectClip(p, root, now)
	local action = p:GetAttribute("XLR8Action")
	if action then
		local key, stamp = action:match("^(%w+)@([%d%.]+)$")
		if key and tracks.clips[key] then
			local age = math.max(0, now - tonumber(stamp))
			if age < tracks.clips[key].intervals / 60 then return key, age, action end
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
	local key, age, token = selectClip(p, root, now)
	local clip = tracks.clips[key]
	if state.token ~= (token or key) then
		state.token, state.elapsed = token or key, 0
		for _, joint in state.joints do joint.start = joint.bone.Transform end
		state.body:SetAttribute("PlayingClip", key)
	end
	state.elapsed += dt
	local frame = (age or state.elapsed) * 60
	frame = clip.loop and frame % clip.intervals or math.min(frame, clip.intervals)
	local index = math.floor(frame)
	local a = clip.offset + index * stride
	local b = index < clip.intervals and a + stride or a
	local blend = math.min(1, state.elapsed / (clip.loop and 0.095 or 0.045))
	for i, joint in state.joints do
		local rotation = sample(a, i, state.scale):Lerp(sample(b, i, state.scale), frame - index)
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
