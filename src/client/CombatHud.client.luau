-- Replicated attributes drive the meters. Input only raises local requests.
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local Tweens = game:GetService("TweenService")
local kits = require(game:GetService("ReplicatedStorage"):WaitForChild("HudKits"))
local player = Players.LocalPlayer
local hud = player:WaitForChild("PlayerGui"):WaitForChild("CombatHUD", 60)
if not hud then
	warn("CombatHUD missing from PlayerGui")
	return
end
local watch = hud:WaitForChild("OpenWatch")
local deck = hud:WaitForChild("CombatDeck")
local ult = deck.Ultimate
local activate = deck.Activate
local touchButton = hud:WaitForChild("ActivateTouch")
local touch = false
local kit = kits.Heatblast
local ready = false
local selecting = false
local preview
local function currentName()
	return player:GetAttribute("ActiveAlien") or preview or "Heatblast"
end
local reduced = GuiService.ReducedMotionEnabled

local function showControls()
	activate.Visible = ready and not selecting and not touch
	touchButton.Visible = ready and not selecting and touch
end

local function layout()
	local size = hud.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then return end
	local portrait = size.Y > size.X
	touch = Input.PreferredInput == Enum.PreferredInput.Touch
	local scale = math.clamp(size.Y / 850, 0.62, 1.1)
	watch.Responsive.Scale = math.min(portrait and 0.69 or scale, 0.93)
	-- Clear the Roblox top-left controls on narrow displays.
	local top = size.X < 580 and 60 or math.clamp(size.Y * 0.017, 6, 18)
	watch.Position = UDim2.new(0.5, 0, 0, top)
	local width = math.max(1, size.X - (touch and not portrait and 228 or 32))
	deck.Responsive.Scale = math.min(width / 480, math.clamp(size.Y / 790, 0.7, 1.1))
	local bottom = touch and portrait and 140 or math.clamp(size.Y * 0.026, 10, 22)
	deck.Position = UDim2.new(0.5, 0, 1, -bottom)
	-- Sit above Jump on landscape, above the deck on portrait.
	local y = portrait and bottom + deck.Size.Y.Offset * deck.Responsive.Scale + 54 or math.min(186, size.Y - 60)
	touchButton.Position = UDim2.new(1, -62, 1, -y)
	showControls()
end

-- A new tween for the same property supersedes the previous one. No frame loop.
local function ease(obj, seconds, goal, style)
	if reduced then
		for prop, value in pairs(goal) do obj[prop] = value end
	else
		Tweens:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
end

local function sweep(beam, duration, delayTime)
	if reduced then return end
	beam.BackgroundTransparency = 0.48
	beam.Sweep.Offset = Vector2.new(-1, 0)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, delayTime or 0)
	Tweens:Create(beam.Sweep, info, {Offset = Vector2.new(1, 0)}):Play()
end

local function pop(scale, start)
	if reduced then return end
	scale.Scale = start
	ease(scale, 0.32, {Scale = 1}, Enum.EasingStyle.Back)
end

local pulse
local function setReady(active)
	local wasReady = ready
	if pulse then pulse:Cancel() pulse = nil end
	ready = active
	showControls()
	local glow = ult.Aura.Outline
	glow.Transparency = active and 0.55 or 1
	if active and not reduced then
		if not wasReady and touch then
			pop(touchButton.Pop, 0.9)
			sweep(touchButton.Glint, 0.4)
		end
		pulse = Tweens:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut, -1, true), {Transparency = 0.88})
		pulse:Play()
	end
end

local function paint(meter, value, animate)
	local track = meter.Track
	local fill, tip = track.Fill, track.Tip
	local gained = value > fill.Size.X.Scale
	fill.Visible, tip.Visible = value > 0, value > 0
	fill.Shine.Visible = value > 0.03
	ease(fill, animate and 0.21 or 0, {Size = UDim2.fromScale(value, 1)})
	ease(tip, animate and 0.21 or 0, {Position = UDim2.fromScale(value, 0.5)})
	if animate and gained and not reduced then
		sweep(fill.Glint, 0.36)
		if meter == ult and value >= 1 then
			tip.Burst.Rotation = -22
			ease(tip.Burst, 0.31, {Rotation = 16})
			for _, ray in tip.Burst:GetChildren() do
				ray.BackgroundTransparency = 0
				ease(ray, 0.36, {BackgroundTransparency = 1})
			end
		end
		for j = 1, 3 do
			local light = tip["Light" .. j]
			light.BackgroundTransparency = 0.3 + 0.16 * j
			ease(light, 0.26 + 0.08 * j, {BackgroundTransparency = 1})
		end
	end
end

local function updateWatch(animate)
	local value = math.clamp(player:GetAttribute("WatchCharge") or 1, 0, 1)
	paint(watch.WatchCharge, value, animate)
end

local function updateCharge(animate)
	local value = math.clamp(player:GetAttribute("UltimateCharge") or 0, 0, 1)
	paint(ult, value, animate)
	setReady(value == 1)
end

local function updateForm()
	-- Heatblast provides the design preview while a form has yet to be assigned.
	kit = kits[currentName()] or kits.Heatblast
	local c = kit.color
	ult.Track.Fill.BackgroundColor3 = c
	ult.Aura.Outline.Color = c
	touchButton.Outline.Color = c
	for _, item in touchButton:GetChildren() do
		if item.Name == "Chevron" then item.BackgroundColor3 = c end
	end
	for _, light in ult.Track.Tip:GetChildren() do
		if light:IsA("Frame") then light.BackgroundColor3 = c end
	end
	for i = 1, 5 do
		local b = deck["Move" .. i]
		local name = kit.moves[i]
		b.Visible = name ~= nil
		if name then
			b.Position = UDim2.fromOffset(240 + (i - (#kit.moves + 1) / 2) * 98, b.Position.Y.Offset)
			b.MoveName.Text = string.upper(name)
			b.Channel.BackgroundColor3 = c
			for j = 0, 1 do
				local mark = b["Bypass" .. j]
				mark.Visible = i > #kit.moves - 2
				mark.BackgroundColor3 = c
			end
			sweep(b.Glint, 0.34, (i - 1) * 0.055)
		end
	end
	updateCharge(false)
end

local context = Instance.new("InputContext")
context.Name = "CombatInput"
context.Enabled = true
context.Parent = hud
local function connectButton(button, key, callback)
	button.Activated:Connect(callback)
	local action = Instance.new("InputAction")
	action.Name = button.Name
	action.Type = Enum.InputActionType.Bool
	local binding = Instance.new("InputBinding")
	binding.KeyCode = key
	binding.Parent = action
	action.Pressed:Connect(function()
		if hud.Enabled and button.Visible and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox() then
			callback()
		end
	end)
	action.Parent = context
end

local keys = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five}
for i, key in keys do
	local b = deck["Move" .. i]
	b.MouseEnter:Connect(function()
		ease(b.Outline, 0.1, {Color = kit.color})
	end)
	b.MouseLeave:Connect(function()
		ease(b.Outline, 0.14, {Color = Color3.fromHex("4F6267")})
	end)
	connectButton(b, key, function()
		if selecting or not kit.moves[i] then return end
		pop(b.Press, 0.89)
		sweep(b.Glint, 0.29)
		b.Crown.BackgroundColor3 = kit.color
		ease(b.Crown, 0.5, {BackgroundColor3 = Color3.fromHex("819B9F")})
		hud.MoveRequested:Fire(i, kit.moves[i])
	end)
end

watch.Activated:Connect(function()
	pop(watch.Case.Press, 0.86)
	sweep(watch.WatchCharge.Track.Fill.Glint, 0.38)
	hud.WatchRequested:Fire()
end)

local function requestActivation()
	if selecting or not ready or (player:GetAttribute("UltimateCharge") or 0) < 1 then return end
	if touch then pop(touchButton.Pop, 0.88) end
	sweep(ult.Track.Fill.Glint, 0.35)
	hud.UltimateRequested:Fire()
end
connectButton(activate, Enum.KeyCode.G, requestActivation)
touchButton.Activated:Connect(requestActivation)

hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
Input:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
	reduced = GuiService.ReducedMotionEnabled
	setReady(ready)
end)
player:GetAttributeChangedSignal("WatchCharge"):Connect(function() updateWatch(true) end)
player:GetAttributeChangedSignal("UltimateCharge"):Connect(function() updateCharge(true) end)
-- The selector can preview in Studio. Only the server may set a live form.
local attachSelector = require(game:GetService("ReplicatedStorage"):WaitForChild("SelectorController"))
local closeSelector = attachSelector(hud, kits, currentName, function(open)
	selecting = open
	context.Enabled = not open
	watch.Visible = not open
	deck.Visible = not open
	showControls()
end)
hud.SelectionRequested.Event:Connect(function(name)
	if game:GetService("RunService"):IsStudio() and not player:GetAttribute("ActiveAlien") and kits[name] then
		preview = name
		updateForm()
	end
end)
player:GetAttributeChangedSignal("ActiveAlien"):Connect(function()
	preview = nil
	closeSelector()
	updateForm()
end)
layout()
updateWatch(false)
updateForm()
