-- Shared basic inputs for XLR8 and Heatblast. Numbered moves continue through CombatHud and MoveCooldowns.
local p = game:GetService("Players").LocalPlayer
local Input = game:GetService("UserInputService")
local Tweens = game:GetService("TweenService")
local kits = require(game:GetService("ReplicatedStorage"):WaitForChild("HudKits"))
local remote = game:GetService("ReplicatedStorage"):WaitForChild("XLR8Input")
local hud = p:WaitForChild("PlayerGui"):WaitForChild("CombatHUD")
local menu = hud:WaitForChild("Selector")
local function enabled()
	local form = p:GetAttribute("ActiveAlien")
	return (form == "XLR8" or form == "Heatblast") and not menu.Visible
end

local held = {}
local function request(name, down)
	if down and not enabled() then return end
	if name == "Guard" or name == "Sprint" then
		if down == (held[name] == true) then return end
		held[name] = down
	elseif not down then
		return
	end
	remote:FireServer(name, down)
end
local function release()
	request("Guard", false)
	request("Sprint", false)
end
local keys = {
	[Enum.KeyCode.LeftShift] = "Sprint", [Enum.KeyCode.F] = "Guard",
	[Enum.KeyCode.R] = "Ultra",
}
Input.InputBegan:Connect(function(input, consumed)
	if consumed or not enabled() or Input:GetFocusedTextBox() then return end
	local name = keys[input.KeyCode]
	if input.UserInputType == Enum.UserInputType.MouseButton1 then name = "Punch" end
	if name then request(name, true) end
end)
Input.InputEnded:Connect(function(input)
	local name = keys[input.KeyCode]
	if name then request(name, false) end
end)
Input.WindowFocusReleased:Connect(release)
game:GetService("GuiService").MenuOpened:Connect(release)

local pad = Instance.new("Frame")
pad.Name = "XLR8Touch"
pad.BackgroundTransparency = 1
pad.AnchorPoint = Vector2.new(1, 0.5)
pad.Position = UDim2.new(1, -94, 0.45, 0)
pad.Size = UDim2.fromOffset(110, 98)
pad.Parent = hud
local active = {}
for i, name in {"Sprint", "Ultra", "Guard", "Punch"} do
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = name == "Ultra" and "ULTRA\nSPEED" or string.upper(name)
	button.TextSize = 15
	button.FontFace = Font.new("rbxasset://fonts/families/Bangers.json")
	button.TextColor3 = Color3.new(1, 1, 1)
	button.BackgroundColor3 = Color3.fromRGB(9, 24, 30)
	button.BackgroundTransparency = 0.12
	button.BorderSizePixel = 0
	button.Size = UDim2.fromOffset(52, 46)
	button.Position = UDim2.fromOffset((i-1)%2 * 58, math.floor((i-1)/2) * 52)
	local line = Instance.new("UIStroke")
	line.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	line.Color = Color3.fromRGB(139, 186, 142)
	line.Parent = button
	button.Parent = pad
	button.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.Touch then return end
		active[input] = name
		request(name, true)
	end)
end
Input.InputEnded:Connect(function(input)
	local name = active[input]
	if name then active[input] = nil request(name, false) end
end)

-- CombatHud positions the shared desktop indicator. Touch keeps its own pad.
local special = hud:WaitForChild("Special")
local desktopWidth = special.Channel.Size.X.Offset
special.Activated:Connect(function() request("Ultra", true) end)
local touch = pad.Ultra
local strip = special.Channel:Clone()
strip.Position = UDim2.fromOffset(8, 40)
strip.Parent = touch
hud.CombatDeck.Move1.Cooldown:Clone().Parent = touch
local lime = special.Channel.BackgroundColor3
local white = special.Key.TextColor3
local animation
local function showSpecial()
	if animation then animation:Cancel() animation = nil end
	if not enabled() then return end
	local button = pad.Visible and touch or special
	local key = pad.Visible and touch or special.Key
	local width = pad.Visible and 36 or desktopWidth
	local channel, shade = button.Channel, button.Cooldown
	local now = workspace:GetServerTimeNow()
	local fire = p:GetAttribute("ActiveAlien") == "Heatblast"
	local prefix = fire and "HeatblastSurf" or "XLR8Ultra"
	local length = fire and kits.Heatblast.surfDuration or kits.XLR8.ultraDuration
	local cooldown = fire and kits.Heatblast.surfRecharge or kits.XLR8.ultraRecharge
	local activeLeft = (p:GetAttribute(prefix .. "At") or 0) + length - now
	local rechargeLeft = (p:GetAttribute(prefix .. "Ready") or 0) - now
	key.TextColor3 = activeLeft > 0 and lime or white
	shade.Visible = activeLeft <= 0 and rechargeLeft > 0
	channel.Size = UDim2.fromOffset(width, 3)
	if activeLeft > 0 then
		-- Drain the green strip first. Only the subsequent recharge shades the tile.
		channel.Size = UDim2.fromOffset(width * math.min(activeLeft / length, 1), 3)
		animation = Tweens:Create(channel, TweenInfo.new(activeLeft, Enum.EasingStyle.Linear),
			{Size = UDim2.fromOffset(0, 3)})
	elseif rechargeLeft > 0 then
		local duration = math.min(rechargeLeft, cooldown)
		shade.Size = UDim2.fromScale(1, duration / cooldown)
		local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out,
			0, false, rechargeLeft - duration)
		animation = Tweens:Create(shade, info, {Size = UDim2.fromScale(1, 0)})
	else
		return
	end
	animation.Completed:Once(function(status)
		if status == Enum.PlaybackState.Completed then showSpecial() end
	end)
	animation:Play()
end
local function update()
	release()
	table.clear(active)
	touch.Text = p:GetAttribute("ActiveAlien") == "Heatblast" and "FIRE\nSURF" or "ULTRA\nSPEED"
	pad.Visible = enabled() and Input.PreferredInput == Enum.PreferredInput.Touch
	showSpecial()
end
p:GetAttributeChangedSignal("HeatblastSurfAt"):Connect(showSpecial)
p:GetAttributeChangedSignal("HeatblastSurfReady"):Connect(showSpecial)
p:GetAttributeChangedSignal("XLR8UltraAt"):Connect(showSpecial)
p:GetAttributeChangedSignal("XLR8UltraReady"):Connect(showSpecial)
p:GetAttributeChangedSignal("ActiveAlien"):Connect(update)
menu:GetPropertyChangedSignal("Visible"):Connect(update)
Input:GetPropertyChangedSignal("PreferredInput"):Connect(update)
update()

-- Steering resumes after the server-owned blast. At 600 studs/s a single
-- frame can cross a whole sidewalk. Brake against a swept body-sized box
-- before contact so the character cannot ricochet off a thin wall.
local Run = game:GetService("RunService")
local flat = Vector3.new(1,0,1)
local clearance = Vector3.new(2.7,3.7,2.7)
local ray = RaycastParams.new()
ray.RespectCanCollide = true
ray.IgnoreWater = true
local lastRoot
local steering = false
Run.PreSimulation:Connect(function(dt)
	local started = p:GetAttribute("XLR8UltraAt")
	if dt <= 0 or (not started and not steering) then return end
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local root = h and h.RootPart
	if not root or h.Health <= 0 or h.Sit or root.Anchored or root:FindFirstChild("XLR8Drive")
		or p:GetAttribute("ActiveAlien") ~= "XLR8" then
		steering = false
		return
	end
	if started and workspace:GetServerTimeNow() < started+.42 then return end
	if root ~= lastRoot then
		ray.FilterDescendantsInstances = {c}
		lastRoot = root
	end
	local v = root.AssemblyLinearVelocity
	local horizontal = v*flat
	local target = h.MoveDirection*flat*h.WalkSpeed
	if not started or p:GetAttribute("Blocking") then
		steering = false
		if horizontal.Magnitude > h.WalkSpeed then
			root.AssemblyLinearVelocity = target + Vector3.yAxis*v.Y
		end
		return
	end
	steering = true
	local moving = target.Magnitude > .01
	local intended = horizontal:Lerp(target,1-math.exp(-dt*(moving and 22 or 39)))
	if intended.Magnitude > 1 then
		local step = intended*dt
		local cushion = math.max(.065,dt*1.5)
		local sweep = step.Unit*(intended.Magnitude*cushion + 3)
		local hit = workspace:Blockcast(CFrame.new(root.Position),clearance,sweep,ray)
		if hit and hit.Normal.Y < .55 then
			local free = math.max(0,hit.Distance-2)
			intended = step.Unit*math.min(intended.Magnitude,free/cushion)
			-- Suppress the Humanoid's own push into the wall for this frame.
			-- The next input sample can immediately turn away.
			if free < 1 then h:Move(Vector3.zero,false) end
		end
	else
		intended = Vector3.zero
	end
	root.AssemblyLinearVelocity = intended + Vector3.yAxis*v.Y
end)
