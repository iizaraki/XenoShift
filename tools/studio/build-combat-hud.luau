-- Run once in Studio Edit mode. Builds an editable StarterGui template from
-- the existing Framewisp artwork. Preserve the old import for rollback.
local gui = game:GetService("StarterGui")
local previous = gui:FindFirstChild("CombatHUD")
assert(not previous or previous:GetAttribute("XenoHudTemplate") == 1, "Unrelated CombatHUD exists")
local imported = gui:FindFirstChild("OmnitrixPCHUD", true)
local source = imported and imported:FindFirstChild("Watch Artwork", true)
local kits = require(game:GetService("ReplicatedStorage"):WaitForChild("HudKits", 5))
local ink, edge, white, lime = "060914", "050711", "FFFFEC", "A3FF16"
local base = kits.Heatblast.color:ToHex()
local color = Color3.fromHex
local xy = UDim2.fromOffset
local mid = Vector2.new(0.5, 0.5)

local function make(kind, parent, name, props)
	local obj = Instance.new(kind)
	obj.Name = name
	for key, value in pairs(props or {}) do obj[key] = value end
	obj.Parent = parent
	return obj
end

local function border(obj, hex, width, alpha)
	return make("UIStroke", obj, "Outline", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color(hex), Thickness = width, Transparency = alpha or 0,
	})
end

local function box(p, n, x, y, w, h, hex, radius, stroke, button)
	local a = make(button and "TextButton" or "Frame", p, n, {
		Position = xy(x, y), Size = xy(w, h), BorderSizePixel = 0,
		BackgroundColor3 = color(hex or ink), BackgroundTransparency = hex and 0 or 1,
	})
	if button then a.Text = "" a.AutoButtonColor = false end
	if radius then make("UICorner", a, "Corner", { CornerRadius = UDim.new(0, radius) }) end
	if stroke then border(a, stroke, 1.5) end
	return a
end

local function slat(p, n, x, y, w, h, angle, hex)
	local a = box(p, n, x, y, w, h, hex, 1)
	a.AnchorPoint = mid
	a.Rotation = angle
	return a
end

local function label(p, n, text, x, y, w, h, z, hex)
	return make("TextLabel", p, n, {
		Position = xy(x, y), Size = xy(w, h), BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/Bangers.json"),
		TextSize = z, Text = text, TextColor3 = color(hex), TextWrapped = true,
	})
end

local function glint(p, name)
	local beam = box(p, name, 0, 0, 1, 1, "FFFFFF", 5)
	beam.Size = UDim2.fromScale(1, 1)
	beam.BackgroundTransparency = 1
	make("UIGradient", beam, "Sweep", {
		Offset = Vector2.new(-1, 0), Rotation = 12,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.36, 1),
			NumberSequenceKeypoint.new(0.49, 0.12), NumberSequenceKeypoint.new(0.55, 0.6),
			NumberSequenceKeypoint.new(0.67, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	})
	return beam
end

local function meter(p, name, x, y, w, h, hex, value, steps)
	local m = box(p, name, x, y, w, h, ink, 7, edge)
	m.Outline.Thickness = 2
	local track = box(m, "Track", 5, 4, w - 10, h - 8, "293044", 4)
	local fill = box(track, "Fill", 0, 0, 1, 1, hex, 5)
	fill.Size = UDim2.fromScale(value, 1)
	local shine = box(fill, "Shine", 2, 1, 1, 2, white, 1)
	shine.BackgroundTransparency = 0.32
	shine.Size = UDim2.new(1, -4, 0, 2)
	glint(fill, "Glint")
	fill.Visible = value > 0
	for i = 1, steps - 1 do
		slat(track, "Notch" .. i, (w - 10) * i / steps, (h - 8) / 2, 3, h - 5, 18, ink)
	end
	local tip = box(track, "Tip", 0, 0, 3, h - 6, white, 2)
	tip.AnchorPoint = mid
	tip.Position = UDim2.fromScale(value, 0.5)
	tip.Visible = value > 0
	for j = 1, 3 do
		local halo = box(tip, "Light" .. j, 1.5, (h - 6) / 2, 4 + 5 * j, h - 5 + j * 3, hex, 6)
		halo.AnchorPoint = mid
		halo.BackgroundTransparency = 1
	end
	return m
end

local hud = make("ScreenGui", nil, "CombatHUD", {
	ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 3,
})
hud:SetAttribute("XenoHudTemplate", 1)
make("BindableEvent", hud, "MoveRequested")
make("BindableEvent", hud, "WatchRequested")
make("BindableEvent", hud, "UltimateRequested")
-- The original single Framewisp image rotates about its own center.
-- The charge control stays level and has no label or countdown.
local watch = box(hud, "OpenWatch", 0, 0, 152, 136, nil, nil, nil, true)
watch.AnchorPoint = Vector2.new(0.5, 0)
watch.Position = UDim2.new(0.5, 0, 0, 7)
make("UIScale", watch, "Responsive", { Scale = 0.65 })
local case = box(watch, "Case", 76, 56, 136, 112)
case.AnchorPoint = mid
make("UIScale", case, "Press")
make("ImageLabel", case, "Dial", {
	BackgroundTransparency = 1, Size = xy(112, 136), AnchorPoint = mid,
	Position = UDim2.fromScale(0.5, 0.5), Rotation = 90,
	Image = source and source.Image or "rbxassetid://115510047313922",
})
meter(watch, "WatchCharge", 0, 116, 152, 18, lime, 1, 12)

local deck = box(hud, "CombatDeck", 0, 0, 480, 122)
deck.AnchorPoint = Vector2.new(0.5, 1)
deck.Position = UDim2.new(0.5, 0, 1, -12)
make("UIScale", deck, "Responsive", { Scale = 0.75 })
local ult = meter(deck, "Ultimate", 0, 9, 480, 23, base, 0, 8)
-- Reuse the same four ink strokes on every hit.
local burst = box(ult.Track.Tip, "Burst", 1.5, 8.5, 40, 40)
burst.AnchorPoint = mid
for j = 0, 3 do
	local ray = slat(burst, "Ray", 20, 20, j % 2 == 0 and 5 or 3, j % 2 == 0 and 42 or 28, j * 45 + 10, white)
	ray.BackgroundTransparency = 1
end
local aura = box(ult, "Aura", 0, 0, 480, 23, nil, 10)
border(aura, base, 4, 1)
local activate = box(deck, "Activate", 240, 20, 208, 36, nil, nil, nil, true)
activate.AnchorPoint = mid
activate.Visible = false
local badge = box(activate, "Prompt", 104, 18, 208, 36, ink, 5, base)
badge.Outline.Thickness = 3
badge.AnchorPoint = mid
make("UIScale", badge, "Pop")
label(badge, "State", "Press G to activate", 0, 0, 208, 36, 23, white)
for _, side in {-1, 1} do
	for j = 0, 1 do
		slat(badge, "Accent", 104 + side * (84+j*6), 18, 3, 13, side * 20, base)
	end
end
glint(badge, "Glint")

-- A separate touch target, outside the meter and the movement controls.
local touch = box(hud, "ActivateTouch", 0, 0, 76, 72, ink, 10, edge, true)
touch.AnchorPoint = mid
touch.Outline.Thickness = 3
touch.Position = UDim2.new(1, -62, 1, -186)
touch.Visible = false
make("UIScale", touch, "Pop")
box(touch, "Face", 2, 2, 72, 68, base, 8)
for j = 0, 1 do
	for _, side in {-1, 1} do
		slat(touch, "Chevron", 38 + side * 8, 18 + j * 13, 24, 8, side * 31, ink)
	end
end
box(touch, "Caption", 0, 44, 76, 23, ink, 2)
label(touch, "State", "ACTIVATE", 0, 42, 76, 25, 19, white)
glint(touch, "Glint")

-- Flat ink panels, halftone dots and contrasting key numbers.
for i = 1, 5 do
	local b = box(deck, "Move" .. i, 44 + (i - 1) * 98, 84, 88, 76, ink, 7, edge, true)
	b.AnchorPoint = mid
	b.Outline.Thickness = 2.5
	make("UIScale", b, "Press")
	box(b, "Panel", 2, 2, 84, 40, "1D263A", 5)
	for row = 1, 3 do
		for col = 1, 4 - row do
			local r = 6 - row
			box(b, "Dot", 2 + col * 8, row * 8 - 1, r, r, "37425A", 4)
		end
	end
	slat(b, "Crown", 20, 35, 22, 3, -10, "556885")
	box(b, "Channel", 2, 44, 84, 30, base, 4)
	local key = label(b, "Key", tostring(i), 0, 0, 88, 43, 38, white)
	make("UIStroke", key, "Ink", {Color = color(ink), Thickness = 2})
	local title = label(b, "MoveName", string.upper(kits.Heatblast.moves[i]), 4, 44, 80, 29, 17, ink)
	title.TextScaled = true
	make("UITextSizeConstraint", title, "Limit", {MinTextSize = 8, MaxTextSize = 17})
	for j = 0, 1 do
		local mark = slat(b, "Bypass" .. j, 67 + j * 8, 14, 5, 17, 23, base)
		mark.Visible = i >= 4
	end
	glint(b, "Glint")
end
gui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
if imported and imported.Parent:IsA("ScreenGui") then imported.Parent.Enabled = false end
if previous then previous:Destroy() end
hud.Parent = gui
return hud:GetFullName()
