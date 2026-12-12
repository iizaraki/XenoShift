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

local function frame()
	restore()
	local name = player:GetAttribute("ActiveAlien")
	local height = player:GetAttribute("FormHeight")
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not name or not height or not humanoid then
		lockZoom(12)
		return
	end
	previous = {
		humanoid = humanoid, offset = humanoid.CameraOffset,
	}
	lockZoom(math.max(12, height * 1.6))
	humanoid.CameraOffset = previous.offset + Vector3.new(0, (height - 5.3) * 0.46, 0)
	if name == "Alien X" or name == "Big Chill" or name == "Jetray" or name == "Ghostfreak" then
		for _, item in character:GetDescendants() do muteSteps(item) end
		soundConnection = character.DescendantAdded:Connect(muteSteps)
	end
end
player:GetAttributeChangedSignal("ActiveAlien"):Connect(frame)
player:GetAttributeChangedSignal("FormHeight"):Connect(frame)
player.CharacterRemoving:Connect(function()
	restore()
	lockZoom(12)
end)
player.CharacterAdded:Connect(frame)
frame()

-- Physical horizontal speed drives the lens. Jumping or running into a wall
-- must not fake a burst of speed. Leave scripted cutscenes alone.
local boost = 0
RunService.PreRender:Connect(function(dt)
	local camera = workspace.CurrentCamera
	if not camera or camera.CameraType ~= Enum.CameraType.Custom then return end
	local target = 0
	if previous and previous.humanoid.Health > 0 and not GuiService.ReducedMotionEnabled then
		local root = previous.humanoid.RootPart
		if root then
			local velocity = root.AssemblyLinearVelocity
			local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
			target = math.clamp((speed - 8) * 0.25, 0, 16)
		end
	end
	local rate = target > boost and 9 or 6
	boost += (target - boost) * (1 - math.exp(-rate * dt))
	if math.abs(target - boost) < 0.01 then boost = target end
	if camera.FieldOfView ~= 70 + boost then camera.FieldOfView = 70 + boost end
end)
