-- Client-only, continuous fire for the vented skin. The motion controller
-- supplies the clock and camera distance, after writing the current pose.
local Gui = game:GetService("GuiService")
local Fire = {}
local colors = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 248, 150)),
	ColorSequenceKeypoint.new(.28, Color3.fromRGB(255, 226, 59)),
	ColorSequenceKeypoint.new(.67, Color3.fromRGB(255, 144, 18)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 79, 8)),
})
local fade = NumberSequence.new({
	NumberSequenceKeypoint.new(0, .48),
	NumberSequenceKeypoint.new(.17, .09),
	NumberSequenceKeypoint.new(.63, .39),
	NumberSequenceKeypoint.new(1, 1),
})
local function socket(part, name)
	local a = Instance.new("Attachment")
	a.Name = name
	a.Parent = part
	return a
end

-- A beam's right axis is its curve tangent. Emit along the same axis.
local function along(point, tangent)
	local x = tangent.Unit
	local y = x:Cross(math.abs(x.Z) < .95 and Vector3.zAxis or Vector3.xAxis).Unit
	return CFrame.fromMatrix(point, x, y)
end

local function flame(base, crown, core, unit)
	local e = Instance.new("ParticleEmitter")
	e.Name = crown and "CrownFlame" or "SeamFlame"
	e.Enabled = false
	e.Texture = "rbxasset://textures/particles/fire_main.dds"
	e.Color, e.Transparency = colors, fade
	e.LightEmission, e.LightInfluence, e.Brightness = .58, 0, crown and 2.1 or 2.0
	e.LockedToPart = true
	e.EmissionDirection = Enum.NormalId.Right
	e.SpreadAngle = crown and Vector2.new(16, 12) or Vector2.new(26, 21)
	e.Rotation, e.RotSpeed = NumberRange.new(-24, 24), NumberRange.new(-85, 85)
	e.Rate = core and 21 or crown and 13 or 11
	e.Lifetime = crown and NumberRange.new(.16, .23) or NumberRange.new(.14, .22)
	local speed = (core and 3.55 or crown and 2.55 or .94) * unit
	e.Speed = NumberRange.new(.63 * speed, speed)
	e.Acceleration = Vector3.yAxis * (crown and 5 or 2.5) * unit
	local width = (core and .61 or crown and .42 or .23) * unit
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, width * .63),
		NumberSequenceKeypoint.new(.2, width, width * .12),
		NumberSequenceKeypoint.new(.72, width * .37),
		NumberSequenceKeypoint.new(1, .01),
	})
	e.Parent = base
	return e
end

-- The three generated head vents are deep inside the solid flame. Lift the
-- jets to the curved surface in bind-pose axes (same units as the vent map).
-- Pivot around the animated flame joint so running never leaves a jet behind.
local crestOffsets = {
	[-1] = Vector3.new(-.042, .155, .002),
	[0] = Vector3.new(.105, .235, .069),
	[1] = Vector3.new(.077, .147, .048),
}

local function crown(v, unit)
	-- Three narrow highlights lift off the sculpted flames above the brow.
	v.tip = socket(v.part, "HeatblastTip")
	local beam = Instance.new("Beam")
	beam.Name, beam.Enabled = "HeatblastTongue", false
	beam.Attachment0, beam.Attachment1 = v.base, v.tip
	beam.FaceCamera, beam.Segments = true, 10
	beam.LightInfluence, beam.LightEmission, beam.Brightness = 0, .38, 1.25
	beam.Color = colors
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, .65), NumberSequenceKeypoint.new(.45, .36),
		NumberSequenceKeypoint.new(.78, .72), NumberSequenceKeypoint.new(1, 1),
	})
	beam.Width0, beam.Width1 = (v.core and .29 or .20) * unit, .01
	beam.CurveSize0, beam.CurveSize1 = .43 * v.height, .32 * v.height
	beam.Parent = v.base
	v.beam = beam
	if not v.core then return end
	local sparks = Instance.new("ParticleEmitter")
	sparks.Name, sparks.Enabled = "CrownSparks", false
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.EmissionDirection = Enum.NormalId.Right
	sparks.SpreadAngle = Vector2.new(32, 25)
	sparks.Color, sparks.Transparency = colors, fade
	sparks.LightEmission, sparks.LightInfluence, sparks.Brightness = 1, 0, 3
	sparks.Size = NumberSequence.new(.11 * unit, .01)
	sparks.Speed, sparks.Lifetime = NumberRange.new(2.4 * unit, 4 * unit), NumberRange.new(.24, .38)
	sparks.Rate, sparks.VelocityInheritance = 6, .8
	sparks.Parent = v.base
	v.sparks = sparks
	local light = Instance.new("PointLight")
	light.Name, light.Enabled = "HeatblastGlow", false
	light.Color, light.Range, light.Shadows = Color3.fromRGB(255, 166, 43), 3.3 * unit, false
	light.Parent = v.base
	v.light = light
end

-- The carrier weld can still be aligning when AlienBody replicates. Bone
-- world frames also include ancestor animation. Compose local rest frames
-- on the imported MeshPart so neither changes the permanent binding.
function Fire.bindPose(bone)
	local frame = CFrame.identity
	while bone and bone:IsA("Bone") do
		frame = bone.CFrame * frame
		bone = bone.Parent
	end
	return frame
end

function Fire.bind(body, root, scale, vents)
	if body:GetAttribute("HeatblastRemodel") ~= true then return end
	local unit = scale / 1.74
	local state = {root = root, vents = {}, unit = unit, clock = 0, elapsed = 0, lean = 0}
	-- Only the tip weights use this joint. Older imports may omit it.
	local tip = body:FindFirstChild("FX_Crown", true)
	if tip and tip:IsA("Bone") then
		local basis = Fire.bindPose(tip).Rotation
		state.tip = {bone = tip, rest = tip.Transform, basis = basis, inverse = basis:Inverse()}
	end
	local center
	for _, vent in vents do
		if vent.kind == "crown" and (not center or math.abs(vent.point.X) < math.abs(center.point.X)) then
			center = vent
		end
	end
	for i, vent in vents do
		local bone = body:FindFirstChild(vent.bone, true)
		if not bone or not bone:IsA("Bone") then continue end
		local part = bone:FindFirstAncestorWhichIsA("BasePart")
		if not part then continue end
		-- Vents are offsets from the bind-pose bone head in root axes.
		local bind = Fire.bindPose(bone)
		local basis = bind.Rotation
		local isCrown = vent.kind == "crown"
		local v = {
			bone = bone, part = part, core = vent == center,
			point = basis:VectorToObjectSpace(vent.point * scale),
			normal = basis:VectorToObjectSpace(vent.normal.Unit),
			base = socket(part, isCrown and "HeatblastCrown" or "HeatblastVent"),
		}
		v.flame = flame(v.base, isCrown, v.core, unit)
		if isCrown then
			v.side = v.core and 0 or math.sign(vent.point.X)
			v.height = unit * (v.core and .71 or v.side < 0 and .52 or .48)
			local origin = bind.Position + (vent.point + crestOffsets[v.side]) * scale
			v.bone = state.tip and state.tip.bone or bone
			v.point = Fire.bindPose(v.bone):PointToObjectSpace(origin)
			v.phase = i * 2.4
			crown(v, unit)
		end
		table.insert(state.vents, v)
	end
	return state
end

local function enabled(emitter, on)
	emitter.Enabled = on
	if not on then emitter:Clear() end
end

local function restoreTip(state)
	local tip = state.tip
	if tip and tip.bone.Parent then tip.bone.Transform = tip.rest end
end

function Fire.update(state, speed, distance, dt)
	if not state or not state.root then return end
	local reduced = Gui.ReducedMotionEnabled
	local level = distance > 155 and 0 or reduced and 1 or distance > 64 and 2 or 3
	state.elapsed += dt
	state.clock += dt
	local unit, t = state.unit, state.clock
	-- Update the weighted tips at animation rate, independent of emitter LOD.
	-- The center tip is .361 Blender units above the joint. At 1.74 scale a
	-- .15 radian roll moves it about .094 studs sideways in the idle pose.
	local sway = 0
	if level > 1 then
		state.lean += (math.clamp(speed / 36, 0, 1) - state.lean) * (1 - math.exp(-9 * dt))
		sway = .72 * math.sin(6.8*t) + .28 * math.sin(11.7*t + .5)
		local tip = state.tip
		if tip and tip.bone.Parent then
			local pitch = .024 + .046 * math.sin(7.4*t + .8) + .43 * state.lean
			local rotation = CFrame.Angles(pitch, .052 * math.sin(5.4*t), -.15 * sway)
			tip.bone.Transform = tip.inverse * rotation * tip.basis * tip.rest
		end
	elseif level ~= state.level then
		state.lean = 0
		restoreTip(state)
	end
	if level == state.level then
		if level == 0 or state.elapsed < (level == 3 and 1/30 or 1/15) then return end
	end
	state.elapsed = 0
	local lean = state.lean
	for _, v in state.vents do
		if level ~= state.level then
			enabled(v.flame, level == 3 or level == 2 and v.core)
			if v.beam then v.beam.Enabled = level > 0 end
			if v.sparks then
				enabled(v.sparks, level == 3)
				v.light.Enabled = level == 3
			end
		end
		if level == 0 or (not v.beam and level < 3) then continue end
		-- Follow the deformed bone, using its actual skinned MeshPart as the
		-- attachment parent. No invisible carrier parts or per-vent callbacks.
		local mesh = v.part.CFrame
		local pose = mesh:ToObjectSpace(v.bone.TransformedWorldCFrame)
		local point = pose:PointToWorldSpace(v.point)
		local normal = pose:VectorToWorldSpace(v.normal)
		local up = mesh:VectorToObjectSpace(Vector3.yAxis)
		if v.beam then
			local right = mesh:VectorToObjectSpace(state.root.CFrame.RightVector)
			local back = mesh:VectorToObjectSpace(-state.root.CFrame.LookVector)
			local wave = reduced and 0 or math.sin(10*t + v.phase)
			local flicker = reduced and 0 or .65 * math.sin(15*t + v.phase) + .35 * math.sin(27*t - v.phase)
			local drift = back * (.055 + .37 * lean) + right * (.12 * sway)
			local bend = right * (.14 * v.side + .28 * wave)
			local endPoint = point + (up * (1 + .10 * flicker - .09 * lean) + drift + bend * .48) * v.height
			v.base.CFrame = along(point, up + drift + bend * 1.08)
			v.tip.CFrame = along(endPoint, up + drift - bend * 2.25 + right * (.39 * flicker))
			if v.light and level == 3 then v.light.Brightness = .43 + .07 * flicker end
		else
			v.base.CFrame = along(point + normal * (.024 * unit), normal + up * .68)
		end
	end
	state.level = level
end

function Fire.destroy(state)
	if not state then return end
	restoreTip(state)
	state.tip = nil
	for _, v in state.vents do
		v.base:Destroy()
		if v.tip then v.tip:Destroy() end
	end
	table.clear(state.vents)
	state.root = nil
end

return Fire
