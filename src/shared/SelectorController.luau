-- Figma selector navigation. A highlighted slot is only a candidate.
local GuiService = game:GetService("GuiService")
local player = game:GetService("Players").LocalPlayer
local Input = game:GetService("UserInputService")
local Tweens = game:GetService("TweenService")

local function animate(object, seconds, goal)
	if GuiService.ReducedMotionEnabled then
		for property, value in goal do object[property] = value end
	else
		Tweens:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
	end
end

local function press(scale)
	if GuiService.ReducedMotionEnabled then return end
	scale.Scale = 0.9
	animate(scale, 0.18, {Scale = 1})
end

return function(hud, kits, currentName, onVisibility)
	local menu = hud:WaitForChild("Selector")
	local layout = menu.Layout
	local uiScale = hud:GetAttribute("InterfaceScale") or 1
	local closeScale = menu.Close:FindFirstChild("Responsive")
	if closeScale then closeScale.Scale = uiScale end
	local wheel, panel = layout.Wheel, layout.Readout
	local selected = 1
	local names = {}
	local last = {1, 11}
	for name, kit in kits do names[kit.index] = name end
	local touchWasEnabled
	local green = Color3.fromHex("ADF84B")
	local white = Color3.fromHex("F3FFF9")
	local dim = Color3.fromHex("405059")
	local context = Instance.new("InputContext")
	context.Name = "SelectorInput"
	context.Enabled = false
	context.Parent = menu

	local function resize()
		local size = hud.AbsoluteSize
		layout.Responsive.Scale = uiScale * math.max(0.1, math.min((size.X - 36) / 1220, (size.Y - 12) / 700))
	end

	-- Slots remain selectable for preview while locked. Draw the padlock
	-- in UI geometry so it works with Bangers and on devices without emoji.
	local function box(parent, size, position, color)
		local part = Instance.new("Frame")
		part.Size = size
		part.Position = position
		part.BackgroundColor3 = color
		part.BorderSizePixel = 0
		part.Parent = parent
		return part
	end
	local function makeLock(slot)
		local shade = box(slot, UDim2.fromScale(1, 1), UDim2.new(), Color3.fromRGB(4, 12, 18))
		shade.Name = "Locked"
		shade.BackgroundTransparency = 0.25
		shade.ZIndex = 3
		slot.Corner:Clone().Parent = shade
		local arch = box(shade, UDim2.fromOffset(23, 24), UDim2.fromOffset(35, 24), white)
		arch.BackgroundTransparency = 1
		Instance.new("UICorner", arch).CornerRadius = UDim.new(0.5, 0)
		local stroke = Instance.new("UIStroke", arch)
		stroke.Color, stroke.Thickness = white, 5
		local latch = box(shade, UDim2.fromOffset(40, 30), UDim2.fromOffset(27, 41), white)
		Instance.new("UICorner", latch).CornerRadius = UDim.new(0, 4)
		box(latch, UDim2.fromOffset(6, 14), UDim2.fromOffset(17, 8), dim)
		return shade
	end
	local function unlocked(index)
		local name = names[index]
		if player:GetAttribute("ActiveAlien") == name or player:GetAttribute("QueuedAlien") == name then return true end
		return (player:GetAttribute("RosterLevel") or 1) >= kits[name].level
			or player:GetAttribute("UnlockedAlien" .. index) == true
	end

	local function focus(index)
		local delta = index - selected
		if delta ~= 0 and math.ceil(index / 10) == math.ceil(selected / 10) then
			if delta > 5 then delta -= 10 elseif delta < -5 then delta += 10 end
			-- Clockwise for the next slot, counterclockwise for the previous.
			-- The artwork settles upright even with rapid direction changes.
			if not GuiService.ReducedMotionEnabled then
				wheel.Dial.Rotation = -math.sign(delta) * (16 + math.abs(delta) * 6)
				animate(wheel.Dial, 0.26, {Rotation = 0})
			end
		end
		selected = index
		local page = math.ceil(selected / 10)
		last[page] = selected
		local name = names[index]
		for i = 1, 20 do
			local slot = wheel["Slot" .. i]
			local chosen = i == selected
			slot.Visible = math.ceil(i / 10) == page
			local locked = slot:FindFirstChild("Locked") or makeLock(slot)
			locked.Visible = not unlocked(i)
			slot.Focus.Visible = chosen and not locked.Visible
			animate(slot.Outline, 0.1, {Color = chosen and green or dim, Thickness = chosen and 4 or 1.25})
			slot.Caption.NameLabel.TextColor3 = chosen and green or white
			animate(slot.Pop, 0.15, {Scale = chosen and 1.035 or 1})
		end
		panel.Channel.Text = string.format("DNA    %02d / 20", index)
		panel.AlienName.Text = string.upper(name)
		panel.Special.Text = kits[name].special
		if not unlocked(index) then
			panel.Select.Action.Text = "LEVEL " .. kits[name].level
		elseif player:GetAttribute("ActiveAlien") == name then
			panel.Select.Action.Text = "REVERT"
		elseif player:GetAttribute("QueuedAlien") == name then
			panel.Select.Action.Text = "CANCEL"
		else
			panel.Select.Action.Text = "SELECT"
		end
		panel.Page.Text = string.format("PAGE   %d / 2", page)
		for i = 1, 2 do
			panel["Page" .. i].BackgroundColor3 = i == page and green or dim
		end
		if not GuiService.ReducedMotionEnabled then
			panel.AlienName.TextTransparency = 0.45
			animate(panel.AlienName, 0.16, {TextTransparency = 0})
		end
	end

	local function restoreTouch()
		if touchWasEnabled ~= nil then
			GuiService.TouchControlsEnabled = touchWasEnabled
			touchWasEnabled = nil
		end
	end

	local function close()
		if not menu.Visible then return end
		context.Enabled = false
		menu.Visible = false
		restoreTouch()
		onVisibility(false)
	end

	local function open()
		if menu.Visible or not hud.Enabled then return end
		local active = kits[currentName()] or kits.Heatblast
		last = {1, 11}
		resize()
		focus(active.index)
		onVisibility(true)
		touchWasEnabled = GuiService.TouchControlsEnabled
		GuiService.TouchControlsEnabled = false
		context.Enabled = true
		menu.Visible = true
		if not GuiService.ReducedMotionEnabled then
			menu.BackgroundTransparency = 0.54
			animate(menu, 0.19, {BackgroundTransparency = 0.22})
			wheel.Dial.Rotation = -9
			animate(wheel.Dial, 0.32, {Rotation = 0})
			local beam = panel.Select.Glint
			beam.BackgroundTransparency = 0.56
			beam.Sweep.Offset = Vector2.new(-1, 0)
			animate(beam.Sweep, 0.73, {Offset = Vector2.new(1, 0)})
		end
	end

	local function changePage(button, direction)
		press(button.Press)
		focus(last[selected > 10 and 1 or 2])
		if not GuiService.ReducedMotionEnabled then
			wheel.Dial.Rotation = direction * 13
			animate(wheel.Dial, 0.25, {Rotation = 0})
		end
	end

	local function confirm()
		if not menu.Visible then return end
		if not unlocked(selected) then press(wheel["Slot" .. selected].Pop) return end
		local name = names[selected]
		close()
		hud.SelectionRequested:Fire(name)
	end

	local function bind(button, key, callback)
		local normal = button.Outline.Color
		button.MouseEnter:Connect(function()
			animate(button.Outline, 0.1, {Color = green})
		end)
		button.MouseLeave:Connect(function()
			animate(button.Outline, 0.12, {Color = normal})
		end)
		button.Activated:Connect(callback)
		local action = Instance.new("InputAction")
		action.Name = button.Name
		action.Type = Enum.InputActionType.Bool
		local binding = Instance.new("InputBinding")
		binding.KeyCode = key
		binding.Parent = action
		action.Pressed:Connect(function()
			if menu.Visible and not GuiService.MenuIsOpen and not Input:GetFocusedTextBox() then
				callback()
			end
		end)
		action.Parent = context
	end

	for i = 1, 20 do
		local slot = wheel["Slot" .. i]
		slot.Activated:Connect(function()
			if slot.Visible then focus(i) end
		end)
		slot.MouseEnter:Connect(function()
			if selected ~= i then animate(slot.Outline, 0.1, {Color = white}) end
		end)
		slot.MouseLeave:Connect(function()
			if selected ~= i then animate(slot.Outline, 0.1, {Color = dim}) end
		end)
	end
	bind(panel.Next, Enum.KeyCode.Right, function() changePage(panel.Next, 1) end)
	bind(panel.Previous, Enum.KeyCode.Left, function() changePage(panel.Previous, -1) end)
	bind(panel.Select, Enum.KeyCode.Return, confirm)
	bind(menu.Close, Enum.KeyCode.Backspace, close)
	wheel.ConfirmWatch.Activated:Connect(confirm)
	hud.WatchRequested.Event:Connect(open)
	player.AttributeChanged:Connect(function(key)
		if menu.Visible and (key == "RosterLevel" or key:match("^UnlockedAlien%d+$")) then focus(selected) end
	end)
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then close() end
	end)
	hud.Destroying:Connect(restoreTouch)
	return close
end
