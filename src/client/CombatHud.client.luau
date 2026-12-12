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
-- Read once per client. Keep the screen bounds and Roblox controls at native size.
local uiScale = hud:GetAttribute("InterfaceScale") or 1
touchButton.Pop.Scale = uiScale
-- Text limits are in screen pixels. Scale their floor once on this PlayerGui clone.
for _, limit in hud:GetDescendants() do
	if limit:IsA("UITextSizeConstraint") then
		limit.MinTextSize = math.clamp(math.round(limit.MinTextSize * uiScale), 1, limit.MaxTextSize)
	end
end
local touch = false
local kit = kits.Heatblast
local moveNames = kit.moves
local ready = false
local selecting = false
local transform = game:GetService("ReplicatedStorage"):WaitForChild("TransformInput")
local function currentName()
	return player:GetAttribute("ActiveAlien") or "Heatblast"
end
local reduced = GuiService.ReducedMotionEnabled

-- One desktop readout beside the watch. Each supported form owns its R action
-- and drives Channel and Cooldown from its own replicated timestamps.
local supportedSpecials = { XLR8 = true, Heatblast = true }
local function makeSpecial()
	local tile = deck.Move1
	local button = Instance.new("TextButton")
	button.Name = "Special"
	button.Visible = false
	button.Text = ""
	button.AutoButtonColor = false
	button.Size = UDim2.fromOffset(150, 42)
	button.BorderSizePixel = 0
	button.BackgroundColor3 = Color3.new(1, 1, 1)
	tile.Recess.Panel.Surface:Clone().Parent = button
	tile.Outline:Clone().Parent = button
	tile.Corner:Clone().Parent = button
	local scale = Instance.new("UIScale")
	scale.Name = "Responsive"
	scale.Parent = button
	local key = tile.Key:Clone()
	key.Text = "R"
	key.TextSize = 26
	key.Position = UDim2.fromOffset(4, 4)
	key.Size = UDim2.fromOffset(32, 34)
	key.BackgroundTransparency = 0.24
	key.BackgroundColor3 = tile.Socket.BackgroundColor3
	key.Parent = button
	local label = tile.MoveName:Clone()
	label.Position = UDim2.fromOffset(43, 2)
	label.Size = UDim2.fromOffset(98, 28)
	label.TextWrapped = false
	label.Limit.MaxTextSize = 18
	label.Parent = button
	local socket = tile.Socket:Clone()
	socket.Position = UDim2.fromOffset(41, 29)
	socket.Size = UDim2.fromOffset(102, 7)
	socket.Parent = button
	local strip = tile.Channel:Clone()
	strip.Position = UDim2.fromOffset(43, 31)
	strip.Size = UDim2.fromOffset(98, 3)
	strip.Parent = button
	local shade = tile.Cooldown:Clone()
	shade.BackgroundTransparency = 0.4
	shade.Parent = button
	button.Parent = hud
	return button
end
local special = makeSpecial()

local function showControls()
	local inForm = player:GetAttribute("ActiveAlien") ~= nil
	deck.Visible = inForm and not selecting
	activate.Visible = ready and deck.Visible and not touch
	touchButton.Visible = ready and deck.Visible and touch
	special.Visible = deck.Visible and not touch and supportedSpecials[currentName()] == true
end

local function positionMoves()
	local count = #moveNames
	for i = 1, #moveNames do
		local button = deck["Move" .. i]
		button.Position = UDim2.fromOffset(240 + (i - (count + 1) / 2) * 98, button.Position.Y.Offset)
	end
end

local function layout()
	local size = hud.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then return end
	local portrait = size.Y > size.X
	touch = Input.PreferredInput == Enum.PreferredInput.Touch
	local scale = math.clamp(size.Y / 850, 0.62, 1.1)
	watch.Responsive.Scale = uiScale * math.min(portrait and 0.69 or scale, 0.93)
	-- Clear the Roblox top-left controls on narrow displays.
	local top = size.X < 580 and 60 or math.clamp(size.Y * 0.017, 6, 18)
	watch.Position = UDim2.new(0.5, 0, 0, top)
	local gap = watch.Size.X.Offset * watch.Responsive.Scale / 2 + 8
	local room = size.X / 2 - gap - 8
	local widthNeeded = special.Size.X.Offset
	local specialScale = uiScale * math.clamp(size.Y / 790, 0.94, 1.1)
	if room >= widthNeeded * 0.6 then
		specialScale = math.min(specialScale, room / widthNeeded)
		local y = top + 56 * watch.Responsive.Scale - special.Size.Y.Offset * specialScale / 2
		-- Keep the right edge clear of the Roblox toolbar on compact windows.
		if room - widthNeeded * specialScale < 116 then y = math.max(y, 60) end
		special.Position = UDim2.new(0.5, gap, 0, y)
	else
		-- Ultra-narrow Studio viewports have no space beside the dial.
		special.Position = UDim2.new(0.5, -widthNeeded * specialScale / 2, 0, top + watch.Size.Y.Offset * watch.Responsive.Scale + 4)
	end
	special.Responsive.Scale = specialScale
	local width = math.max(1, size.X - (touch and not portrait and 228 or 32))
	deck.Responsive.Scale = uiScale * math.min(width / 480, math.clamp(size.Y / 790, 0.7, 1.1))
	local bottom = touch and portrait and 140 or math.clamp(size.Y * 0.026, 10, 22)
	deck.Position = UDim2.new(0.5, 0, 1, -bottom)
	-- Sit above Jump on landscape, above the deck on portrait.
	local y = portrait and bottom + deck.Size.Y.Offset * deck.Responsive.Scale + 54 or math.min(186, size.Y - 60)
	touchButton.Position = UDim2.new(1, -62, 1, -y)
	positionMoves()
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

local function pop(scale, start, restingScale)
	if reduced then return end
	local target = restingScale or 1
	scale.Scale = start * target
	ease(scale, 0.32, {Scale = target}, Enum.EasingStyle.Back)
end

local pulse
local function setReady(active)
	local wasReady = ready
	if pulse then pulse:Cancel() pulse = nil end
	ready = active
	showControls()
	local glow = ult.Aura
	glow.BackgroundTransparency = active and 0.55 or 1
	if active and not reduced then
		if not wasReady and touch then
			pop(touchButton.Pop, 0.9, uiScale)
			sweep(touchButton.Glint, 0.4)
		end
		pulse = Tweens:Create(glow, TweenInfo.new(1.2, Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.88})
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
			ult.Burst.Rotation = -22
			ease(ult.Burst, 0.31, {Rotation = 16})
			for _, ray in ult.Burst:GetChildren() do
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

local drainFill, drainTip
local function updateCharge(animate)
	if drainFill then
		drainFill:Cancel()
		drainTip:Cancel()
		drainFill, drainTip = nil, nil
	end
	if kit == kits.XLR8 and player:GetAttribute("UltimateActive") then
		setReady(false)
		local left = (player:GetAttribute("XLR8UltimateEndsAt") or 0) - workspace:GetServerTimeNow()
		if left <= 0 then paint(ult, 0, false) return end
		-- The meter counts down from the server deadline, even after a late join.
		local fill, tip = ult.Track.Fill, ult.Track.Tip
		local value = math.min(left / kit.ultimateDuration, 1)
		fill.Visible, fill.Shine.Visible, tip.Visible = true, true, true
		fill.Size = UDim2.fromScale(value, 1)
		tip.Position = UDim2.fromScale(value, 0.5)
		local info = TweenInfo.new(left, Enum.EasingStyle.Linear)
		drainFill = Tweens:Create(fill, info, {Size = UDim2.fromScale(0, 1)})
		drainTip = Tweens:Create(tip, info, {Position = UDim2.fromScale(0, 0.5)})
		drainFill:Play()
		drainTip:Play()
		return
	end
	local value = math.clamp(player:GetAttribute("UltimateCharge") or 0, 0, 1)
	paint(ult, value, animate)
	setReady(value == 1 and (kit == kits.XLR8 or kit == kits["Way Big"]) and not player:GetAttribute("UltimateActive"))
end

-- Only the server starts timers. The masks keep counting down behind the
-- selector and are restored from their deadlines when switching forms.
local moveInput = game:GetService("ReplicatedStorage"):WaitForChild("MoveInput")
local deadlines = {}
local masks = {}

local function drawCooldown(slot)
	local button = deck["Move" .. slot]
	local shade = button.Cooldown
	if masks[slot] then
		masks[slot]:Cancel()
		masks[slot] = nil
	end
	shade.Visible = false
	local timers = deadlines[currentName()]
	local expires = timers and timers[slot]
	if not expires or not kit.moves[slot] then return end
	local left = expires - workspace:GetServerTimeNow()
	if left <= 0 then return end
	local duration = kit.cooldowns[slot]
	local fraction = math.min(left / duration, 1)
	shade.Size = UDim2.fromScale(1, fraction)
	shade.Visible = true
	-- A bottom anchor reveals the top first.
	local info = TweenInfo.new(math.min(left, duration), Enum.EasingStyle.Linear,
		Enum.EasingDirection.Out, 0, false, math.max(0, left - duration))
	local tween = Tweens:Create(shade, info, {Size = UDim2.fromScale(1, 0)})
	masks[slot] = tween
	tween.Completed:Once(function(status)
		if status == Enum.PlaybackState.Completed and masks[slot] == tween then
			masks[slot] = nil
			shade.Visible = false
			if not selecting then sweep(button.Glint, 0.2) end
		end
	end)
	tween:Play()
end

local function updateForm()
	-- The hidden deck uses the starter kit until a form is assigned.
	kit = kits[currentName()] or kits.Heatblast
	special.MoveName.Text = string.upper(kit.special)
	moveNames = player:GetAttribute("UltimateActive") and kit.ultimateMoves or kit.moves
	positionMoves()
	local c = kit.color
	ult.Track.Fill.BackgroundColor3 = c
	ult.Aura.BackgroundColor3 = c
	for _, light in ult.Track.Tip:GetChildren() do
		if light:IsA("Frame") then light.BackgroundColor3 = c end
	end
	for i = 1, 5 do
		local b = deck["Move" .. i]
		local name = moveNames[i]
		b.Visible = name ~= nil
		drawCooldown(i)
		if name then
			b.MoveName.Text = string.upper(name)
			for j = 0, 1 do
				local mark = b["Bypass" .. j]
				mark.Visible = i > #moveNames - 2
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
local crownColors = {}
for i, key in keys do
	local b = deck["Move" .. i]
	local restingEdge = b.Outline.Color
	crownColors[i] = b.Crown.BackgroundColor3
	local accent = b.Channel.BackgroundColor3
	b.MouseEnter:Connect(function()
		ease(b.Outline, 0.1, {Color = accent})
	end)
	b.MouseLeave:Connect(function()
		ease(b.Outline, 0.14, {Color = restingEdge})
	end)
	connectButton(b, key, function()
		if not deck.Visible or not kit.moves[i] then return end
		local now = workspace:GetServerTimeNow()
		local form = currentName()
		local timers = deadlines[form]
		if now < (player:GetAttribute("ActionEndsAt") or 0) or (timers and now < (timers[i] or 0)) then return end
		moveInput:FireServer(form, i)
	end)
end

moveInput.OnClientEvent:Connect(function(form, slot, _, expires)
	local timers = deadlines[form] or {}
	deadlines[form] = timers
	timers[slot] = expires
	if currentName() ~= form then return end
	local button = deck["Move" .. slot]
	drawCooldown(slot)
	pop(button.Press, 0.89)
	local crown = button.Crown
	local resting = crownColors[slot]
	crown.BackgroundColor3 = button.Channel.BackgroundColor3
	ease(crown, 0.5, {BackgroundColor3 = resting})
	hud.MoveRequested:Fire(slot, moveNames[slot])
end)

watch.Activated:Connect(function()
	pop(watch.Case.Press, 0.86)
	sweep(watch.WatchCharge.Track.Fill.Glint, 0.38)
	hud.WatchRequested:Fire()
end)

local function requestActivation()
	if selecting or not ready or player:GetAttribute("UltimateActive")
		or (player:GetAttribute("UltimateCharge") or 0) < 1 then return end
	if touch then pop(touchButton.Pop, 0.88, uiScale) end
	sweep(ult.Track.Fill.Glint, 0.35)
	hud.UltimateRequested:Fire()
	local form = player:GetAttribute("ActiveAlien")
	if form == "Way Big" or form == "XLR8" then transform:FireServer(form, form, "Ultimate") end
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
player:GetAttributeChangedSignal("UltimateActive"):Connect(updateForm)
player:GetAttributeChangedSignal("XLR8UltimateEndsAt"):Connect(function() updateCharge(false) end)
-- Selection is intent. Only a committed server transformation changes the kit.
local attachSelector = require(game:GetService("ReplicatedStorage"):WaitForChild("SelectorController"))
local closeSelector = attachSelector(hud, kits, currentName, function(open)
	selecting = open
	context.Enabled = not open
	watch.Visible = not open
	showControls()
end)
hud.SelectionRequested.Event:Connect(function(name)
	if kits[name] then
		transform:FireServer(name, player:GetAttribute("ActiveAlien") or "")
	end
end)
player:GetAttributeChangedSignal("ActiveAlien"):Connect(function()
	closeSelector()
	updateForm()
end)
layout()
updateWatch(false)
updateForm()
