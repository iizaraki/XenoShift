-- XLR8 action intent. Numbered moves continue through CombatHud and MoveCooldowns.
local p = game:GetService("Players").LocalPlayer
local Input = game:GetService("UserInputService")
local remote = game:GetService("ReplicatedStorage"):WaitForChild("XLR8Input")
local hud = p:WaitForChild("PlayerGui"):WaitForChild("CombatHUD")
local menu = hud:WaitForChild("Selector")
local function enabled()
	return p:GetAttribute("ActiveAlien") == "XLR8" and not menu.Visible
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
local function update()
	if not enabled() then release() table.clear(active) end
	pad.Visible = enabled() and Input.PreferredInput == Enum.PreferredInput.Touch
end
p:GetAttributeChangedSignal("ActiveAlien"):Connect(update)
menu:GetPropertyChangedSignal("Visible"):Connect(update)
Input:GetPropertyChangedSignal("PreferredInput"):Connect(update)
update()
