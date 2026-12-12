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
	local low = kind == 4
	local fast = kind == "Ultra" or kind == 3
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

-- A circle is four cubic Beziers with shared tangents. Expanding both the
-- radius and handles keeps the shock front round throughout its lifetime.
local violet = Color3.fromRGB(151, 117, 255)
local compact = game:GetService("UserInputService").TouchEnabled
local rng = Random.new()
local function ring(cf, start, radius, color, width, life)
	if reduced() then return end
	local base = holder("MachRing", cf, life+.035)
	local points = {}
	for i=1,4 do
		local a = (i-1) * math.pi/2
		local n = Vector3.new(math.cos(a),math.sin(a),0)
		points[i] = link(base, n*start, Vector3.new(-n.Y,n.X,0))
		tween(points[i], life, {Position=n*radius})
	end
	for i=1,4 do
		local curve = beam(base,points[i],points[i%4+1],width,width,color,.12)
		curve.Segments = compact and 7 or 11
		curve.LightEmission = .8
		curve.CurveSize0, curve.CurveSize1 = .552285*start, .552285*start
		tween(curve,life,{CurveSize0=.552285*radius,CurveSize1=.552285*radius,Width0=0,Width1=0})
	end
end

-- Short, jagged discharge with a thin white core. Fixed world samples keep
-- the tail in place when the runner turns. No per-frame part updates.
local function bolt(from, to, color, strength)
	local delta = to - from
	if delta.Magnitude < .1 or reduced() then return end
	local base = holder("Arc", CFrame.lookAt(from,to), .16)
	local last = link(base,Vector3.zero)
	local count = compact and 4 or 7
	for i=1,count do
		local f = i/count
		local scatter = math.sin(math.pi*f)*strength
		local nextPoint = link(base,Vector3.new(rng:NextNumber(-1,1)*scatter,
			rng:NextNumber(-1,1)*scatter,-delta.Magnitude*f))
		local line = beam(base,last,nextPoint,.14*strength,.1*strength,color,.08)
		line.LightEmission = 1
		tween(line,.135,{Width0=0,Width1=0})
		if not compact then
			local core = beam(base,last,nextPoint,.048,.034,ice,.02)
			tween(core,.11,{Width0=0,Width1=0})
		end
		last = nextPoint
	end
end

local function shock(frame, color, power)
	ring(frame,1.15,6.2*power,ice,.31,.38)
	ring(frame*CFrame.new(0,0,1.3),1.95,8*power,color,.22,.49)
	burst(frame.Position,color,1.25)
end

local function warnPath(root, frame, slot, ultimate, lifetime)
	local carrier = holder("Unblockable",frame,lifetime+.1)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {root.Parent,folder}
	params.RespectCanCollide = true
	local left, right, prev
	local window = Paths.windows[slot]
	local count = slot == 3 and 9 or 22
	for i=0,count do
		local u = (i/count)/Paths.count(slot,ultimate)
		local x,z = Paths.offset(slot,window[1]+(window[2]-window[1])*u,nil,ultimate)
		local pos = frame:PointToWorldSpace(Vector3.new(x,0,z))
		if prev and workspace:Raycast(prev,pos-prev,params) then break end
		local ground = workspace:Raycast(pos,Vector3.new(0,-7,0),params)
		if not ground then break end
		local tangent = prev and (pos-prev).Unit or (slot == 3 and frame.LookVector or frame.RightVector)
		local side = tangent:Cross(Vector3.yAxis) * (Paths.radius[slot]+(ultimate and 1.5 or 0))
		local middle = ground.Position + Vector3.yAxis*.18
		local a = link(carrier,frame:PointToObjectSpace(middle-side))
		local b = link(carrier,frame:PointToObjectSpace(middle+side))
		if left then
			for _, ends in {{left,a},{right,b}} do
				local line = beam(carrier,ends[1],ends[2],.2,.15,warning,.1)
				tween(line,.42,{Width0=.09,Width1=.09})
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

local function cast(root, slot, frame, started, ends, ultimate, range)
	if live[root] then clearCast(root,live[root].started) end
	local state = {started=started, trails=slot == -1 and {} or wake(root,slot)}
	live[root] = state
	local color = ultimate and violet or cyan
	local feet = frame * CFrame.new(0,-2.62,0)
	local eye = feet * CFrame.new(0,.16,-6)
	local function at(t, effect)
		task.delay(math.max(0,started+t-workspace:GetServerTimeNow()),function()
			if live[root] == state and root.Parent then effect() end
		end)
	end
	local count = Paths.count(slot,ultimate)
	local window = Paths.windows[slot]
	local beat = (window[2]-window[1])/count
	if slot >= 3 then
		-- Reuse a single warning for the whole lane or loop. Rebuilding it
		-- every 0.19 s would strobe and repeat the same terrain probes.
		state.path = warnPath(root,frame,slot,ultimate,ends-started)
	end
	if not reduced() then
		if slot == -1 then
			shock(frame,color,1.3)
			spiral(feet,4,1.5,blue,.5,0)
			for i=1,3 do
				at(i*.087,function() ring(root.CFrame,1,5+i*.6,i==2 and ice or color,.27,.42) end)
			end
		elseif slot == 1 then
			local mark = frame*CFrame.new(0,0,-range)
			ring(mark*CFrame.new(0,-2.5,0)*CFrame.Angles(math.pi/2,0,0),3,4,color,.2,.5)
			for i=0,count-1 do
				at((i+.13)*beat,function() ring(root.CFrame,1.1,3.8,color,.2,beat*.85) end)
				at((i+.5)*beat,function()
					local slash = root.CFrame*CFrame.Angles(0,0,(i%2==0 and 1 or -1)*.7)
					spiral(slash,i == count-1 and 4.6 or 3,.45,ice,beat*.82,i)
					bolt(slash:PointToWorldSpace(Vector3.new(-4,0,0)),slash:PointToWorldSpace(Vector3.new(4,0,0)),color,1)
				end)
			end
		elseif slot == 3 then
			ring(root.CFrame,3.8,.6,warning,.14,window[1])
			for i=0,count-1 do
				at(window[1]+i*beat,function()
					local cf = frame*CFrame.new(0,0,i%2 == 0 and 0 or -54)
					if i%Paths.legs == 0 then
						shock(cf,color,.87)
					else
						ring(cf,1.2,4.6,ice,.21,.23)
					end
				end)
			end
		end
		local prior, lastArc, lastWind = root.Position, -1, -1
		task.spawn(function()
			while live[root] == state and root.Parent and not reduced() do
				local age = workspace:GetServerTimeNow()-started
				local pass, _, u = Paths.phase(slot,age,ultimate)
				local cf = root.CFrame
				if age-lastWind > (compact and .19 or .135) then
					lastWind = age
					if slot == 2 then
						local r = Paths.vortexRadius(u,range)
						spiral(eye,r,2+5*u,pass%2==0 and ice or color,.54,-u*count*2*math.pi)
						spiral(eye,r*.66,3+5*u,blue,.49,math.pi-u*count*2*math.pi)
						if pass ~= state.pass then
							state.pass = pass
							ring(eye*CFrame.Angles(math.pi/2,0,0),r-2,r+Paths.radius[2]+(ultimate and 1.5 or 0),color,.28,.82)
							bolt(eye.Position+Vector3.yAxis*7,cf.Position,ice,1.2)
						end
					elseif slot == 4 then
						spiral(cf*CFrame.new(0,-2.2,0),4.4,.8,pass%2==0 and blue or color,.35,pass*math.pi)
					elseif slot == 3 and age > window[1] then
						ring(cf,1.4,5,color,.18,.34)
					end
				end
				if slot ~= -1 and age-lastArc > (compact and .16 or .1) then
					local offset = cf.RightVector*rng:NextNumber(-1.1,1.1)
					bolt(cf.Position+offset,prior-Vector3.yAxis*1.4,color,1)
					prior,lastArc = cf.Position,age
				end
				task.wait(.045)
			end
		end)
	end
	task.delay(math.max(0,ends-workspace:GetServerTimeNow())+.1,clearCast,root,started)
end

-- Replace the prior readout on rapid repeat hits to keep the lane legible.
local readouts = {}
local function contact(root, position, damage, guard)
	local prior = readouts[root]
	if prior and prior.anchor.Parent then
		if not guard and not prior.guard and time()-prior.at < .34 then damage += prior.damage end
		prior.anchor:Destroy()
	end
	local color = guard and cyan or warning
	burst(position, color, guard and .74 or 1.1)
	local anchor = holder("HitReadout",CFrame.new(position),.69)
	readouts[root] = {anchor=anchor,guard=guard,damage=damage,at=time()}
	anchor.Destroying:Once(function()
		if readouts[root] and readouts[root].anchor == anchor then readouts[root] = nil end
	end)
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
	local state = boosts[player]
	if not state then return end
	stop(state.trails)
	if state.aura then state.aura:Destroy() end
	boosts[player] = nil
end
local function watch(player)
	local function sync()
		clearBoost(player)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local ultra = player:GetAttribute("XLR8UltraAt")
		local ultimate = player:GetAttribute("UltimateActive")
		if not root or player:GetAttribute("ActiveAlien") ~= "XLR8" or not (ultra or ultimate) then return end
		local state = {trails=ultra and wake(root,"Ultra") or {}}
		boosts[player] = state
		local color = ultimate and violet or cyan
		if ultimate then
			local aura = Instance.new("Highlight")
			aura.Name = "IonAura"
			aura.Adornee = character:FindFirstChild("AlienBody")
			aura.DepthMode = Enum.HighlightDepthMode.Occluded
			aura.FillColor, aura.OutlineColor = blue, color
			aura.FillTransparency, aura.OutlineTransparency = .87,.22
			aura.Parent = folder
			state.aura = aura
			if not reduced() then
				spiral(root.CFrame*CFrame.new(0,-2.5,0),4,6,ice,.62,0)
				shock(root.CFrame,color,1.25)
			end
		end
		local last, lastRing = root.Position, root.Position
		local side = 1
		task.spawn(function()
			while boosts[player] == state and root.Parent do
				local cf = root.CFrame
				local near = (workspace.CurrentCamera.CFrame.Position-cf.Position).Magnitude < 185
				if near and not reduced() then
					local delta = cf.Position-last
					if delta.Magnitude > 1 and delta.Magnitude < 110 then
						local wing = cf.RightVector*side*.92
						bolt(cf.Position+wing,cf.Position-delta.Unit*math.min(delta.Magnitude,24)+wing-Vector3.yAxis*1.2,color,ultimate and 1.45 or 1)
						if ultra and (cf.Position-lastRing).Magnitude >= (compact and 18 or 12) then
							local plane = CFrame.lookAt(cf.Position,cf.Position+delta)
							ring(plane,1.45,ultimate and 6 or 4.8,side==1 and ice or cyan,.19,.32)
							lastRing = cf.Position
						end
					elseif ultimate then
						bolt(cf.Position+cf.RightVector*side+Vector3.yAxis,cf.Position-cf.RightVector*side-Vector3.yAxis*2,color,.74)
					end
				end
				last,side = cf.Position,-side
				task.wait(near and (compact and .09 or .055) or .35)
			end
			if boosts[player] == state then clearBoost(player) end
		end)
	end
	for _, key in {"XLR8UltraAt","UltimateActive","ActiveAlien"} do
		player:GetAttributeChangedSignal(key):Connect(sync)
	end
	player.CharacterRemoving:Connect(function() clearBoost(player) end)
	sync()
end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(clearBoost)
for _, player in Players:GetPlayers() do watch(player) end
