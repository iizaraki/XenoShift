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

	local function focus(index)
		selected = index
		local page = math.ceil(selected / 10)
		last[page] = selected
		local name = names[index]
		for i = 1, 20 do
			local slot = wheel["Slot" .. i]
			local chosen = i == selected
			slot.Visible = math.ceil(i / 10) == page
			slot.Focus.Visible = chosen
			animate(slot.Outline, 0.1, {Color = chosen and green or dim, Thickness = chosen and 4 or 1.25})
			slot.Caption.NameLabel.TextColor3 = chosen and green or white
			animate(slot.Pop, 0.15, {Scale = chosen and 1.035 or 1})
		end
		panel.Channel.Text = string.format("DNA    %02d / 20", index)
		panel.AlienName.Text = string.upper(name)
		panel.Special.Text = kits[name].special
		if player:GetAttribute("ActiveAlien") == name then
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
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	hud:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not hud.Enabled then close() end
	end)
	hud.Destroying:Connect(restoreTouch)
	return close
end
