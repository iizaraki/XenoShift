-- Client playback of the packed 60 Hz Blender keys on each visible Studio rig.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local tracks = require(Replicated:WaitForChild("XLR8Clips"))
local times = require(Replicated:WaitForChild("HudKits")).XLR8.actionTimes
local Paths = require(Replicated:WaitForChild("XLR8Paths"))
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
-- Keep a single playing clip across rapid direction changes. The optional
-- seam blends to a mirrored windup or to the previous 17-frame stride.
local function actionFrame(key, age, boosted)
	if key == "PassingStrike" or key == "SkidSweep" then
		local passing = key == "PassingStrike"
		local slot = passing and 1 or 4
		if age >= times[slot] then return end
		local windup, brake = Paths.windows[slot][1], Paths.windows[slot][2]
		local setup, release = passing and 3 or 7, passing and 18 or 30
		if age < windup then return key, setup * age / windup end
		if age >= brake then
			local recovery = (age - brake) / (times[slot] - brake)
			return key, release + (tracks.clips[key].intervals - release) * recovery
		end
		local pass, phase = Paths.phase(slot, age, boosted)
		local last = pass == Paths.count(slot, boosted)
		local start = pass == 1 and windup == 0 and 0 or setup
		local contact = passing and 10 or 19
		local frame = phase < 0.5 and start + (contact - start) * phase * 2
			or contact + (release - contact) * (phase * 2 - 1)
		local mirror = pass % 2 == 0
		if not last and phase > 0.8 then
			return key, frame, mirror, (phase - 0.8) * 5, setup
		end
		return key, frame, mirror
	elseif key == "VortexRun" then
		if age >= times[2] then return end
		-- Accelerate through the expanding laps. Save the release for the brake.
		local stop = Paths.windows[2][2]
		if age >= stop then return key, 37 + 11 * (age - stop) / (times[2] - stop) end
		local _, _, u = Paths.phase(2, age, boosted)
		local extra = (Paths.count(2, boosted) * 1.5 - 1) * 17
		local frame = u * (0.82 + 0.18 * u) * (37 + extra)
		if frame < 11 then return key, frame end
		if frame >= 11 + extra then return key, frame - extra end
		frame = 11 + (frame - 11) % 17
		return key, frame, false, math.max(0, (frame - 25) / 3)
	elseif key == "RedlineRush" then
		if age >= times[3] then return end
		local start, stop = Paths.windows[3][1], Paths.windows[3][2]
		if age < start then return key, age / start * 13 end
		if age >= stop then return key, 37 + 8 * (age - stop) / (times[3] - stop) end
		-- Two full strides per three-crossing combo, with one launch and brake.
		-- Source frames 16 and 33 match except for the spinning rollers.
		local pass, phase = Paths.phase(3, age, boosted)
		local cycle = (pass - 1 + phase) * 2 / Paths.legs
		local t = cycle % 1
		if cycle >= Paths.count(3, boosted) * 2 / Paths.legs - 1 then return key, 16 + 21 * t end
		local frame = cycle < 1 and 13 + 20 * t or 16 + 17 * t
		return key, frame, false, math.max(0, (frame - 31) / 2)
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
			local clip, frame, mirror, seam, setup = actionFrame(key, math.max(0, now - tonumber(stamp)),
				p:GetAttribute("XLR8CastUltimate") == true)
			if clip then return clip, frame, action, mirror, seam, setup end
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
	local key, sourceFrame, token, mirror, seam, setup = selectClip(p, root, now)
	local clip = tracks.clips[key]
	if state.key ~= key or state.token ~= token then
		state.key, state.token, state.elapsed, state.cycle = key, token, 0, 0
		for _, joint in state.joints do joint.start = joint.bone.Transform end
		state.body:SetAttribute("PlayingClip", key)
	end
	state.elapsed += dt
	local rate = 1
	if key == "UltraSpeed" then
		-- Keep individual kicks readable even at 600 studs/s. Integrate the
		-- rate so changing speed mid-run never skips to a different foot.
		local velocity = root.AssemblyLinearVelocity
		local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		rate += math.min(speed / 1200, 0.5)
	elseif (key == "Sprint" or key == "Run") and p:GetAttribute("UltimateActive") then
		rate = 1.2
	end
	state.cycle += dt * 60 * rate
	local frame = sourceFrame or state.cycle
	frame = clip.loop and frame % clip.intervals or math.min(frame, clip.intervals)
	local index = math.floor(frame)
	local a = clip.offset + index * stride
	local b = index < clip.intervals and a + stride or a
	local blend = math.min(1, state.elapsed / (clip.loop and 0.095 or 0.06))
	for i, joint in state.joints do
		local rotation = sample(a, i, state.scale, mirror):Lerp(sample(b, i, state.scale, mirror), frame - index)
		if setup then
			rotation = rotation:Lerp(sample(clip.offset + setup * stride, i, state.scale, not mirror), seam)
		elseif seam and seam > 0 then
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
