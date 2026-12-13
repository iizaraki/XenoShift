-- The imported model is a 28-bone skin. These clips drive that skin locally
-- for every visible player. Only server-admitted cues can start an action.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local tracks = require(game:GetService("ReplicatedStorage"):WaitForChild("HeatblastClips"))
local Fire = require(script.Parent:WaitForChild("HeatblastFire"))
local vents = require(game:GetService("ReplicatedStorage"):WaitForChild("HeatblastVents"))
local data, clips = tracks.data, tracks.clips
local stride = 6 + #tracks.names * 8
local read = buffer.readi16
local rigs, active = {}, {}

local function bind(body, root)
	local state = {body = body, joints = {}, phase = 0, clock = 0, moving = 0}
	for i, name in tracks.names do
		local bone = body:FindFirstChild(name, true)
		if not bone or not bone:IsA("Bone") then return end
		local basis = root.CFrame:ToObjectSpace(bone.WorldCFrame).Rotation
		state.joints[i] = {
			bone = bone, basis = basis, inverse = basis:Inverse(), start = bone.Transform,
			leg = name == "Pelvis" or name:match("^Thigh") or name:match("^Shin") or name:match("^Foot"),
		}
	end
	local hips, origin = body:FindFirstChild("Pelvis", true), body:FindFirstChild("Root", true)
	state.scale = (hips.WorldPosition - origin.WorldPosition).Magnitude / 1.41
	state.fire = Fire.bind(body, root, state.scale, vents)
	return state
end

local function sample(base, i, scale)
	local offset = base + 6 + (i-1)*8
	local x, y, z = 0, 0, 0
	if tracks.names[i] == "Pelvis" then
		x, y, z = read(data,base)*scale/8192, read(data,base+2)*scale/8192, read(data,base+4)*scale/8192
	end
	return CFrame.new(x, y, z, read(data,offset)/32767, read(data,offset+2)/32767,
		read(data,offset+4)/32767, read(data,offset+6)/32767)
end

local function pose(clip, frame, i, scale)
	local index = math.floor(frame)
	local a = clip.offset + index * stride
	local b = index < clip.intervals and a + stride or a
	return sample(a, i, scale):Lerp(sample(b, i, scale), frame - index)
end

local function choose(p, now)
	local action = p:GetAttribute("HeatblastAction")
	if action then
		local key, start = action:match("^(%w+)@([%d.]+)$")
		local clip = clips[key]
		if clip and tonumber(start) then
			local age = math.max(0, now - tonumber(start))
			if age * clip.fps < clip.intervals then return key, age, action end
		end
	end
	if p:GetAttribute("Blocking") then return "GuardHold" end
end

-- Small, local embers trace the cast hand. Use the bone itself as the
-- emitter's attachment so a sprint or camera change cannot detach the cue.
local hands = {
	Fireball = {10/60, "R"}, FlameBurst = {16/60, "LR"}, JetDash = {7/60, "LR"},
	FlamePillar = {25/60, "LR"}, Firebreak = {22/60, "R"}, FireSurf = {24/60, "LR"},
	Punch01 = {6/24, "L"}, Punch02 = {8/24, "R"}, Punch03 = {9/24, "L"},
}

local Debris = game:GetService("Debris")
local flame = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255,240,144)),
	ColorSequenceKeypoint.new(.34, Color3.fromRGB(255,153,27)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(235,49,6)),
})

-- Only sustain a trail during the sweep or glide, with no parts in the world.
local function streak(bone, duration, width)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Name, b.Name = "HeatEdge", "HeatEdge"
	a.Position, b.Position = -Vector3.xAxis * width/2, Vector3.xAxis * width/2
	a.Parent, b.Parent = bone, bone
	local trail = Instance.new("Trail")
	trail.Name = "HeatTrace"
	trail.Color = flame
	trail.LightEmission, trail.LightInfluence = .65, 0
	trail.WidthScale = NumberSequence.new(1,0)
	trail.Transparency = NumberSequence.new(.08,1)
	trail.Lifetime, trail.MaxLength, trail.MinLength = .18, 5, .04
	trail.FaceCamera = true
	trail.Attachment0, trail.Attachment1 = a, b
	trail.Parent = a
	task.delay(duration, function()
		if trail.Parent then trail.Enabled = false end
	end)
	Debris:AddItem(a, duration + .2)
	Debris:AddItem(b, duration + .2)
end

local function light(state, key, age)
	local mark = hands[key]
	if not mark or age < mark[1] or state.lit or Gui.ReducedMotionEnabled then return end
	state.lit = true
	local sustain = key == "FireSurf" and 2.68 - age or 0
	if age - mark[1] > .12 and sustain <= 0 then return end
	for side in mark[2]:gmatch(".") do
		local foot = key == "FireSurf"
		local bone = state.body:FindFirstChild((foot and "Foot." or "Hand.") .. side, true)
		local fx = Instance.new("ParticleEmitter")
		fx.Name = "HeatblastEmbers"
		fx.Enabled = false
		fx.Texture = "rbxasset://textures/particles/fire_main.dds"
		fx.LightEmission = .84
		fx.LightInfluence = 0
		fx.Color = flame
		fx.Size = NumberSequence.new(foot and 1.55 or 1.05, .06)
		fx.Transparency = NumberSequence.new(.14, 1)
		fx.Lifetime = NumberRange.new(.15,.29)
		fx.Speed = NumberRange.new(1.7,4)
		fx.SpreadAngle = Vector2.new(120,120)
		fx.Rotation = NumberRange.new(-90,90)
		fx.RotSpeed = NumberRange.new(-120,120)
		fx.Acceleration = Vector3.new(0,12,0)
		fx.Parent = bone
		fx:Emit(foot and 10 or 7)
		if foot then
			streak(bone, sustain, .84)
			fx.Rate, fx.Enabled = 34, true
			task.delay(sustain, function()
				if fx.Parent then fx.Enabled = false end
			end)
		elseif key == "Firebreak" or key == "JetDash" or key == "FlamePillar" then
			streak(bone, .21, .52)
		end
		Debris:AddItem(fx, sustain + .4)
	end
end

local function step(p, root, state, now, dt, distance)
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local moving = speed > 1.2
	local sprint = p:GetAttribute("HeatblastSprint") and not p:GetAttribute("Blocking")
	local gaitName = sprint and "Sprint" or "Run"
	local gait = clips[gaitName]
	-- Preserve the planted side when changing speed. Scale cadence against
	-- the stride of the imported rig, with limits for slopes and knockbacks.
	local cadence = math.clamp(speed / (sprint and 27 or 18), .65, 1.3)
	if moving then
		state.phase = (state.phase + dt * cadence * gait.fps / gait.intervals) % 1
	end
	state.moving += math.clamp((moving and 1 or 0) - state.moving, -dt*9, dt*9)
	local key, age, token = choose(p, now)
	if not key then key = moving and gaitName or "Ready" end
	if state.key ~= key or state.token ~= token then
		state.key, state.token, state.clock, state.lit = key, token, 0, false
		state.body:SetAttribute("PlayingClip", key)
		for _, joint in state.joints do joint.start = joint.bone.Transform end
	end
	state.clock += dt
	local clip = clips[key]
	local frame = (age or state.clock) * clip.fps
	if key == gaitName then frame = state.phase * gait.intervals end
	frame = clip.loop and frame % clip.intervals or math.min(clip.intervals, frame)
	local blend = math.min(1, state.clock / (clip.loop and .11 or .058))
	blend = blend*blend*(3-2*blend)
	local strideWeight = state.moving
	if key == "FireSurf" then strideWeight = 0 end
	for i, joint in state.joints do
		local rotation = pose(clip, frame, i, state.scale)
		-- Keep the legs running through a moving jab or block. A stationary
		-- cast retains the animator's planted feet, hip drive and weight shift.
		if joint.leg and strideWeight > 0 and clip ~= gait then
			rotation = rotation:Lerp(pose(gait, state.phase * gait.intervals, i, state.scale), strideWeight)
		end
		local target = joint.inverse * rotation * joint.basis
		joint.bone.Transform = blend < 1 and joint.start:Lerp(target, blend) or target
	end
	if age then light(state, key, age) end
	Fire.update(state.fire, speed, distance, dt)
end

local function release(p)
	local state = rigs[p]
	if state then Fire.destroy(state.fire) end
	rigs[p] = nil
end

local function watch(p)
	local function update()
		active[p] = p:GetAttribute("ActiveAlien") == "Heatblast" or nil
		if not active[p] then release(p) end
	end
	p:GetAttributeChangedSignal("ActiveAlien"):Connect(update)
	update()
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(function(p) release(p) active[p] = nil end)
for _, p in Players:GetPlayers() do watch(p) end

Run.PreSimulation:Connect(function(dt)
	if not next(active) then return end
	local now = workspace:GetServerTimeNow()
	for p in active do
		local c = p.Character
		local body = c and c:FindFirstChild("AlienBody")
		local root = c and c:FindFirstChild("HumanoidRootPart")
		if not body or not root or body:GetAttribute("RosterIndex") ~= 1 then release(p) continue end
		local camera = workspace.CurrentCamera
		local distance = camera and (root.Position - camera.CFrame.Position).Magnitude or 0
		local state = rigs[p]
		if state and state.body ~= body then release(p) state = nil end
		if distance > 320 and p ~= Players.LocalPlayer then
			if state then Fire.update(state.fire, 0, distance, dt) end
			continue
		end
		if not state then
			state = bind(body, root)
			rigs[p] = state
		end
		if state then step(p, root, state, now, dt, distance) end
	end
end)
