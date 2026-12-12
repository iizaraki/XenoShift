-- Per-client presentation. Rig replacement and the charge clock belong to the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Tweens = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("TransformInput")
local hud = player:WaitForChild("PlayerGui"):WaitForChild("CombatHUD")
local watch = hud:WaitForChild("OpenWatch")

local status = Instance.new("TextLabel")
status.Name = "FormStatus"
status.BackgroundTransparency = 1
status.Size = UDim2.fromOffset(300, 28)
status.AnchorPoint = Vector2.new(0.5, 0)
status.FontFace = Font.new("rbxasset://fonts/families/Bangers.json")
status.TextSize = 17
status.TextColor3 = Color3.fromRGB(210, 255, 145)
status.TextStrokeTransparency = 0.2
status.Visible = false
status.Parent = hud
local function align()
	status.Position = UDim2.new(0.5, 0, 0, watch.AbsolutePosition.Y - hud.AbsolutePosition.Y + watch.AbsoluteSize.Y)
end
watch:GetPropertyChangedSignal("AbsolutePosition"):Connect(align)
watch:GetPropertyChangedSignal("AbsoluteSize"):Connect(align)
local notice = 0
local function notify(text)
	notice += 1
	local token = notice
	align()
	status.Text = string.upper(text)
	status.Visible = true
	task.delay(2.2, function()
		if token == notice then status.Visible = false end
	end)
end

local function flash(root)
	if GuiService.ReducedMotionEnabled or not root or not root.Parent then return end
	local light = Instance.new("PointLight")
	light.Name = "WatchPulse"
	light.Color = Color3.fromRGB(141, 255, 48)
	light.Brightness = 8
	light.Range = 28
	light.Parent = root
	Tweens:Create(light, TweenInfo.new(0.48), {Brightness = 0, Range = 12}):Play()
	game:GetService("Debris"):AddItem(light, 0.55)
	if root.Parent == player.Character then
		local veil = Instance.new("ColorCorrectionEffect")
		veil.Name = "WatchFlash"
		veil.Brightness = 0.22
		veil.TintColor = Color3.fromRGB(180, 255, 124)
		veil.Parent = workspace.CurrentCamera
		Tweens:Create(veil, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
			Brightness = 0, TintColor = Color3.new(1, 1, 1),
		}):Play()
		game:GetService("Debris"):AddItem(veil, 0.4)
	end
	local glow = Instance.new("Highlight")
	glow.Name = "WatchReveal"
	glow.Adornee = root.Parent
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.FillColor = Color3.fromRGB(165, 255, 55)
	glow.OutlineColor = Color3.fromRGB(232, 255, 210)
	glow.FillTransparency = 0.12
	glow.Parent = root.Parent
	local fade = Tweens:Create(glow, TweenInfo.new(0.42, Enum.EasingStyle.Quad), {
		FillTransparency = 1, OutlineTransparency = 1,
	})
	fade.Completed:Once(function() glow:Destroy() end)
	fade:Play()
end

remote.OnClientEvent:Connect(function(kind, value)
	if kind == "Status" then
		notify(value)
	elseif kind == "Reveal" then
		flash(value)
	end
end)

-- Keep Roblox camera collision, look input, and the current camera subject.
local previous
local soundConnection
local muted = {}
local function muteSteps(item)
	if (item:IsA("Sound") or item:IsA("AudioPlayer")) and item.Name == "Running" then
		muted[item] = item.Volume
		item.Volume = 0
	end
end

local function restore()
	if soundConnection then soundConnection:Disconnect() soundConnection = nil end
	for item, volume in muted do
		if item.Parent then item.Volume = volume end
	end
	table.clear(muted)
	if not previous then return end
	if previous.humanoid.Parent then previous.humanoid.CameraOffset = previous.offset end
	previous = nil
end

-- Raise the maximum first on growth, lower the minimum first on shrink.
-- Keep orbit and wall avoidance in the default camera controller.
local function lockZoom(distance)
	player.CameraMaxZoomDistance = math.max(distance, player.CameraMaxZoomDistance)
	player.CameraMinZoomDistance = distance
	player.CameraMaxZoomDistance = distance
end

-- Resize an anchored, local presentation copy. Scaling a live welded assembly
-- would move the character's physics root. Keep one unparented copy for exit.
local humanHeight = 5.3
local shownHeight = humanHeight
local presentation
local transition
local function finish()
	if not transition then return end
	for part, value in transition.hidden do
		if part.Parent then part.LocalTransparencyModifier = value end
	end
	transition.copy.Parent = nil
	if transition.exiting then transition.copy:Destroy() end
	transition = nil
end

local function discard()
	finish()
	if presentation then presentation.copy:Destroy() presentation = nil end
	shownHeight = humanHeight
	lockZoom(12)
end

local function prepare(body, height)
	local copy = body:Clone()
	copy.Name = "WatchGrowth"
	for _, item in copy:GetDescendants() do
		if item:IsA("WeldConstraint") and item.Name == "CarrierMount" then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = true
			item.LocalTransparencyModifier = 0
		end
	end
	return {
		copy = copy, height = height, scale = copy:GetScale(),
		offset = body:GetAttribute("FootPivot"), floor = body:GetAttribute("FloorOffset"),
	}
end

local function begin(character, humanoid, body, height)
	finish()
	if body then
		if presentation then presentation.copy:Destroy() end
		presentation = prepare(body, height)
	end
	local view = presentation
	if not view or not view.offset or GuiService.ReducedMotionEnabled then
		if not body and view then view.copy:Destroy() presentation = nil end
		shownHeight = height
		lockZoom(math.max(12, height * 1.6))
		humanoid.CameraOffset = (previous and previous.offset or humanoid.CameraOffset)
			+ Vector3.new(0, (height - humanHeight) * 0.46, 0)
		return
	end
	local hidden = {}
	for _, part in (body or character):GetDescendants() do
		if part:IsA("BasePart") then
			hidden[part] = part.LocalTransparencyModifier
			part.LocalTransparencyModifier = 1
		end
	end
	local largest = math.max(shownHeight, height)
	transition = {
		copy = view.copy, view = view, humanoid = humanoid, hidden = hidden,
		exiting = not body, from = shownHeight, target = height, elapsed = 0,
		duration = largest >= 100 and 1.35 or 0.42,
		offset = previous and previous.offset or humanoid.CameraOffset,
	}
	if not body then presentation = nil end
end

RunService:BindToRenderStep("WatchGrowth", Enum.RenderPriority.Camera.Value - 1, function(dt)
	local t = transition
	if not t then return end
	local root = t.humanoid.RootPart
	if not root or t.humanoid.Health <= 0 then discard() return end
	t.elapsed += math.min(dt, 0.1)
	local f = math.min(t.elapsed / t.duration, 1)
	local alpha = f * f * (3 - 2 * f)
	-- A constant perceived rate keeps the first few studs of giant growth readable.
	shownHeight = t.from * (t.target / t.from) ^ alpha
	local v = t.view
	local ratio = shownHeight / v.height
	local position = v.offset.Position * ratio + Vector3.new(0, v.floor, 0)
	t.copy:ScaleTo(v.scale * ratio)
	t.copy:PivotTo(root.CFrame * CFrame.new(position) * v.offset.Rotation)
	t.copy.Parent = workspace
	lockZoom(math.max(12, shownHeight * 1.6))
	t.humanoid.CameraOffset = t.offset + Vector3.new(0, (shownHeight - humanHeight) * 0.46, 0)
	if f >= 1 then finish() end
end)

local function frame()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	local body = character:FindFirstChild("AlienBody")
	local name = player:GetAttribute("ActiveAlien")
	local height = player:GetAttribute("FormHeight")
	if name and (not height or not body or math.abs((body:GetAttribute("ViewHeight") or 0) - height) > 0.01) then return end
	if body and not name then return end
	if not previous and not body then return end
	if previous and previous.body == body then return end
	restore()
	if body then
		previous = {humanoid = humanoid, offset = humanoid.CameraOffset, body = body}
		if name == "Alien X" or name == "Big Chill" or name == "Jetray" or name == "Ghostfreak" then
			for _, item in character:GetDescendants() do muteSteps(item) end
			soundConnection = character.DescendantAdded:Connect(muteSteps)
		end
	end
	begin(character, humanoid, body, body and height or humanHeight)
end

local function attach(character)
	local function changed(item)
		if item.Name == "AlienBody" or item:IsA("Humanoid") then task.defer(frame) end
	end
	character.ChildAdded:Connect(changed)
	character.ChildRemoved:Connect(changed)
	task.defer(frame)
end
player:GetAttributeChangedSignal("ActiveAlien"):Connect(frame)
player:GetAttributeChangedSignal("FormHeight"):Connect(frame)
player.CharacterRemoving:Connect(function()
	restore()
	discard()
end)
player.CharacterAdded:Connect(attach)
lockZoom(12)
if player.Character then attach(player.Character) end

-- Physical horizontal speed drives the lens. Jumping or running into a wall
-- must not fake a burst of speed. Leave scripted cutscenes alone.
local speedKit = require(ReplicatedStorage:WaitForChild("HudKits")).XLR8
local boost = 0
RunService.PreRender:Connect(function(dt)
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom then return end
	local target = 0
	local ultra = player:GetAttribute("XLR8UltraAt") ~= nil
	local fastCast = player:GetAttribute("ActiveAlien") == "XLR8"
		and workspace:GetServerTimeNow() < (player:GetAttribute("ActionEndsAt") or 0)
	if previous and previous.humanoid.Health > 0 and not GuiService.ReducedMotionEnabled then
		local root = previous.humanoid.RootPart
		if root then
			local velocity = root.AssemblyLinearVelocity
			local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
			target = math.clamp((speed - 8) * 0.25, 0, 16)
			if ultra then
				-- Preserve run/sprint framing, then open from 86 to 98 degrees
				-- at full boost. Ultimate has a second range up to 106.
				local normal = speedKit.ultraSpeed
				target += 12 * math.clamp((speed-72)/(normal-72),0,1)
				if player:GetAttribute("UltimateActive") then
					target += 8 * math.clamp((speed-normal)/(speedKit.ultimateUltraSpeed-normal),0,1)
				end
			end
		end
	end
	-- Fast onset, slower recovery during repeated direction changes.
	local rate = target > boost and (ultra and 16 or 9) or (fastCast and 3 or 6)
	boost += (target - boost) * (1 - math.exp(-rate * dt))
	if math.abs(target - boost) < 0.01 then boost = target end
	if camera.FieldOfView ~= 70 + boost then camera.FieldOfView = 70 + boost end
end)
