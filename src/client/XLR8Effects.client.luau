-- Local presentation only. Server cues start ribbons, warnings and confirmed impacts.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Tweens = game:GetService("TweenService")
local Gui = game:GetService("GuiService")
local Debris = game:GetService("Debris")
local Paths = require(Replicated:WaitForChild("XLR8Paths"))
local VFX = require(Replicated:WaitForChild("VFXEmit"))
local remote = Replicated:WaitForChild("XLR8Effects")
local folder = Instance.new("Folder")
folder.Name = "SpeedEffects"
folder.Parent = workspace

local ice = Color3.fromRGB(208, 255, 255)
local blue = Color3.fromRGB(16, 182, 255)
local cyan = Color3.fromRGB(54, 246, 255)
local deep = Color3.fromRGB(25, 74, 252)
local warning = Color3.fromRGB(255, 155, 51)
local reduced = function() return Gui.ReducedMotionEnabled end
local live = {}

local function tween(object, duration, props)
	Tweens:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function holder(name, cf, lifetime)
	local p = Instance.new("Part")
	p.Name, p.CFrame = name, cf
	p.Size = Vector3.one * 0.1
	p.Transparency, p.Anchored, p.CastShadow = 1, true, false
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	if lifetime then
		p.Parent = folder
		Debris:AddItem(p, lifetime)
	end
	return p
end

local function link(parent, pos, axis)
	local a = Instance.new("Attachment")
	a.Name = "SpeedPoint"
	a.Position = pos
	if axis then a.Axis = axis end
	a.Parent = parent
	return a
end

-- Prebuild the spark source once. No texture uploads or resting emissions.
local source = holder("Contact", CFrame.identity)
local sparks = Instance.new("ParticleEmitter")
sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
sparks.Enabled = false
sparks.Lifetime = NumberRange.new(.12,.28)
sparks.Speed = NumberRange.new(9,23)
sparks.Drag = 4
sparks.SpreadAngle = Vector2.new(180,180)
sparks.LightEmission = .85
sparks.LightInfluence = 0
sparks.Orientation = Enum.ParticleOrientation.VelocityParallel
sparks.Size = NumberSequence.new(.48,0)
sparks.Squash = NumberSequence.new(-1.6)
sparks.Transparency = NumberSequence.new(.05,1)
sparks:SetAttribute("EmitCount", 15)
sparks.Parent = source
local light = Instance.new("PointLight")
light.Range, light.Brightness = 9, 2.1
light.Enabled = false
light:SetAttribute("EmitDuration", .15)
light.Parent = source

local function burst(pos, color, scale)
	if reduced() then return end
	VFX.play(source, CFrame.new(pos), {parent=folder, scale=scale, tint=color})
end

-- Each streak tapers from a white-hot front through cyan into deep blue.
local function ribbon(group, parent, offset, span, color, life)
	local a = link(parent, offset - span/2)
	local b = link(parent, offset + span/2)
	local t = Instance.new("Trail")
	t.Name = "SpeedRibbon"
	t.Attachment0, t.Attachment1 = a, b
	t.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,ice), ColorSequenceKeypoint.new(.24,color), ColorSequenceKeypoint.new(1,deep),
	})
	t.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0,.65),
		NumberSequenceKeypoint.new(.18,1), NumberSequenceKeypoint.new(1,0)})
	t.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,.06),
		NumberSequenceKeypoint.new(.48,.28), NumberSequenceKeypoint.new(1,1)})
	t.LightEmission, t.LightInfluence = .55, 0
	t.FaceCamera = true
	t.Lifetime, t.MinLength, t.MaxLength = life, .06, 24
	t.Parent = a
	table.insert(group, {t,a,b})
end

local function stop(group)
	for _, row in group do
		row[1].Enabled = false
		for i=2,3 do Debris:AddItem(row[i], row[1].Lifetime + .04) end
	end
	table.clear(group)
end

local function wake(root, kind)
	local group = {}
	if reduced() then return group end
	local low = kind == 5
	local fast = kind == "Ultra" or kind == 4
	for _, sign in {-1,1} do
		ribbon(group, root, Vector3.new(sign*.56,-2.64,0),Vector3.xAxis*.23,cyan,low and .45 or .2)
		ribbon(group, root, Vector3.new(sign*.81,low and -1.7 or .48,.1),
			Vector3.yAxis * (fast and .48 or .23),blue,fast and .29 or .18)
		if fast then
			ribbon(group,root,Vector3.new(sign*1.03,-.42,.22),Vector3.yAxis*.085,ice,.2)
		end
	end
	return group
end

local function beam(parent, a, b, width, endWidth, color, opacity)
	local line = Instance.new("Beam")
	line.Attachment0, line.Attachment1 = a, b
	line.Color = ColorSequence.new(color)
	line.Width0, line.Width1 = width, endWidth
	line.FaceCamera = true
	line.LightEmission, line.LightInfluence = .42, 0
	line.Transparency = NumberSequence.new(opacity)
	line.Segments = 1
	line.Parent = parent
	return line
end

-- Open curved ribbons, staggered in height, leave the center readable.
local function spiral(cf, radius, high, color, seconds, phase)
	local base = holder("Slipstream", cf * CFrame.Angles(0,phase,0), seconds + .04)
	local last
	for i=0,3 do
		local angle = i * 1.27
		local n = Vector3.new(math.cos(angle),0,math.sin(angle))
		local a = link(base, n * radius + Vector3.yAxis*(i*high/3), Vector3.new(-n.Z,0,n.X))
		if last then
			local w = high > 1 and .32 or .15
			local line = beam(base,last,a,w*(i-1)/3,w*i/3,color,.11)
			line.Segments = 7
			line.CurveSize0, line.CurveSize1 = radius*.44, radius*.44
			tween(line, seconds, {Width0=0, Width1=0})
		end
		last = a
	end
	tween(base, seconds, {CFrame = cf * CFrame.Angles(0,phase-2.85,0) + Vector3.yAxis*.42})
end

local function warnPath(root, frame, slot)
	local carrier = holder("Unblockable",frame,.62)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {root.Parent,folder}
	params.RespectCanCollide = true
	local prev = frame.Position
	local left, right
	local window = Paths.windows[slot]
	local count = slot == 4 and 7 or 12
	for i=0,count do
		local x,z = Paths.offset(slot,window[1]+(window[2]-window[1])*i/count)
		local pos = frame:PointToWorldSpace(Vector3.new(x,0,z))
		if i>0 and workspace:Raycast(prev,pos-prev,params) then break end
		local ground = workspace:Raycast(pos,Vector3.new(0,-7,0),params)
		if not ground then break end
		local tangent = i == 0 and frame.LookVector or (pos-prev).Unit
		local side = tangent:Cross(Vector3.yAxis) * Paths.radius[slot]
		local middle = ground.Position + Vector3.yAxis*.18
		local a = link(carrier, frame:PointToObjectSpace(middle-side))
		local b = link(carrier, frame:PointToObjectSpace(middle+side))
		if left then
			for _, ends in {{left,a},{right,b}} do
				local line = beam(carrier,ends[1],ends[2],.22,.12,warning,.1)
				task.delay(window[1], function()
					if line.Parent then tween(line,.34,{Width0=0,Width1=0}) end
				end)
			end
		end
		left,right,prev = a,b,pos
	end
	return carrier
end

local function clearCast(root, started)
	local state = live[root]
	if not state or state.started ~= started then return end
	live[root] = nil
	stop(state.trails)
	if state.path then state.path:Destroy() end
end

local function cast(root, slot, frame, started, ends)
	if live[root] then clearCast(root,live[root].started) end
	local state = {started=started, trails=wake(root,slot)}
	live[root] = state
	local feet = frame * CFrame.new(0,-2.62,0)
	if slot >= 4 then state.path = warnPath(root, frame, slot) end
	if not reduced() then
		if slot == 3 then
			local eye = feet * CFrame.new(0,.22,-7)
			for i=0,5 do
				task.delay(i*.105, function()
					if live[root] == state then
						spiral(eye,7.7-i*.66,2+i*.4,i%2 == 0 and cyan or ice,.37,i*2)
					end
				end)
			end
		elseif slot == 4 then
			local hoop = frame * CFrame.Angles(math.pi/2,0,0)
			spiral(hoop,2.8,.3,warning,.3,0)
			spiral(hoop,2.5,.3,ice,.28,math.pi)
		elseif slot == 5 then
			spiral(feet,2.5,.6,cyan,.33,0)
		else
			spiral(feet,1.68,.5,blue,.27,0)
		end
		task.delay(Paths.windows[slot][1], function()
			if live[root] == state then burst(root.Position - Vector3.yAxis*2,cyan,1) end
		end)
	end
	task.delay(math.max(0,ends-workspace:GetServerTimeNow())+.1,clearCast,root,started)
end

local function contact(root, position, damage, guard)
	local color = guard and cyan or warning
	burst(position, color, guard and .74 or 1.1)
	local anchor = holder("HitReadout",CFrame.new(position),.69)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(106,38)
	gui.StudsOffsetWorldSpace = Vector3.new(1.65,1.4,0)
	gui.MaxDistance = 92
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.FontFace = Font.new("rbxasset://fonts/families/Bangers.json")
	label.Size = UDim2.fromScale(1,1)
	label.TextColor3 = color
	label.TextStrokeTransparency = .1
	label.TextSize = guard and 20 or 27
	label.BackgroundTransparency = 1
	local amount = math.abs(damage-math.round(damage)) < .01 and tostring(math.round(damage))
		or string.format("%.1f",damage)
	label.Text = guard and (damage == 0 and "BLOCK" or "GUARD  -" .. amount) or "-" .. amount
	label.Parent = gui
	if not reduced() then
		tween(gui,.63,{StudsOffsetWorldSpace=Vector3.new(2.4,3,0)})
		if root and root.Parent then
			local glint = Instance.new("Highlight")
			glint.Adornee = root.Parent
			glint.DepthMode = Enum.HighlightDepthMode.Occluded
			glint.FillColor, glint.OutlineColor = color, ice
			glint.FillTransparency = .24
			glint.Parent = anchor
			tween(glint,.19,{FillTransparency=1,OutlineTransparency=1})
		end
	end
	task.delay(.37, function()
		if label.Parent then tween(label,.25,{TextTransparency=1,TextStrokeTransparency=1}) end
	end)
end

remote.OnClientEvent:Connect(function(kind, root, ...)
	if not root then return end
	if kind == "End" then clearCast(root,...) return end
	if not root.Parent then return end
	if (workspace.CurrentCamera.CFrame.Position-root.Position).Magnitude > 220 then return end
	if kind == "Cast" then
		cast(root,...)
	elseif kind == "Hit" then
		contact(root,...)
	elseif kind == "Punch" and not reduced() then
		local variant = ...
		local body = root.Parent:FindFirstChild("AlienBody")
		local hand = body and body:FindFirstChild(variant == 2 and "Hand.R" or "Hand.L", true)
		if hand then
			local group = {}
			ribbon(group,hand,Vector3.zero,Vector3.xAxis*.43,cyan,.115)
			task.delay(.24,stop,group)
		end
	end
end)

local boosts = {}
local function clearBoost(player)
	if boosts[player] then stop(boosts[player]) boosts[player] = nil end
end
local function watch(player)
	local function sync()
		clearBoost(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or not player:GetAttribute("XLR8UltraAt") or reduced() then return end
		boosts[player] = wake(root,"Ultra")
		burst(root.Position,blue,1.2)
		spiral(root.CFrame*CFrame.new(0,-2.5,0),3.1,1.5,cyan,.48,0)
	end
	player:GetAttributeChangedSignal("XLR8UltraAt"):Connect(sync)
	player.CharacterRemoving:Connect(function() clearBoost(player) end)
	sync()
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(clearBoost)
for _, player in Players:GetPlayers() do watch(player) end
