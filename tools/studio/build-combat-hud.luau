-- Run once in Studio Edit mode. Builds an editable StarterGui template from
-- the existing Framewisp artwork. Preserve the old import for rollback.
local gui = game:GetService("StarterGui")
local previous = gui:FindFirstChild("CombatHUD")
assert(not previous or previous:GetAttribute("XenoHudTemplate") == 1, "Unrelated CombatHUD exists")
local imported = gui:FindFirstChild("OmnitrixPCHUD", true)
local source = imported and imported:FindFirstChild("Watch Artwork", true)
-- Avoid an earlier cached module when rebuilding after an Edit-mode source change.
local catalog = game:GetService("ReplicatedStorage"):WaitForChild("HudKits", 5):Clone()
local kits = require(catalog)
catalog:Destroy()
local ink, edge, white, lime = "080F12", "4F6267", "F3FFF9", "A8F830"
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

local function surface(p, top, low)
	make("UIGradient", p, "Surface", {
		Rotation = 90, Color = ColorSequence.new(color(top), color(low)),
	})
end

local function glint(p, name)
	local beam = box(p, name, 0, 0, 1, 1, "FFFFFF", 2)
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
	local m = box(p, name, x, y, w, h, ink, 2, edge)
	m.Outline.Thickness = 1.4
	local track = box(m, "Track", 5, 4, w - 10, h - 8, "223135", 1)
	surface(track, "687C80", "EFFAFF")
	local fill = box(track, "Fill", 0, 0, 1, 1, hex, 1)
	fill.Size = UDim2.fromScale(value, 1)
	surface(fill, "FFFFFF", "D5E2E7")
	local shine = box(fill, "Shine", 2, 1, 1, 2, white, 1)
	shine.BackgroundTransparency = 0.58
	shine.Size = UDim2.new(1, -4, 0, 2)
	glint(fill, "Glint")
	fill.Visible = value > 0
	for i = 1, steps - 1 do
		slat(track, "Notch" .. i, (w - 10) * i / steps, (h - 8) / 2, 3, h - 5, 18, ink)
	end
	local tip = box(track, "Tip", 0, 0, 3, h - 6, white, 1)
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
make("BindableEvent", hud, "SelectionRequested")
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

local deck = box(hud, "CombatDeck", 0, 0, 480, 132)
deck.AnchorPoint = Vector2.new(0.5, 1)
deck.Position = UDim2.new(0.5, 0, 1, -12)
make("UIScale", deck, "Responsive", { Scale = 0.75 })
local ult = meter(deck, "Ultimate", 0, 8, 480, 25, base, 0, 1)
local burst = box(ult.Track.Tip, "Burst", 1.5, 9.5, 30, 30)
burst.AnchorPoint = mid
for j = 0, 3 do
	local ray = slat(burst, "Ray", 15, 15, j % 2 == 0 and 3 or 2, j % 2 == 0 and 30 or 17, j * 45 + 10, white)
	ray.BackgroundTransparency = 1
end
local aura = box(ult, "Aura", 0, 0, 480, 25, nil, 2)
border(aura, base, 3, 1)
-- Bare lettering over the active fill. The clear hit area has no plate.
local activate = box(deck, "Activate", 240, 20.5, 188, 32, nil, nil, nil, true)
activate.AnchorPoint = mid
activate.Visible = false
local prompt = label(activate, "State", "Press G to activate", 0, 0, 188, 32, 16, ink)
prompt.TextWrapped = false

-- A separate touch target, outside the meter and the movement controls.
local touch = box(hud, "ActivateTouch", 0, 0, 72, 72, ink, 3, base, true)
touch.AnchorPoint = mid
touch.Outline.Thickness = 2
touch.Position = UDim2.new(1, -62, 1, -186)
touch.Visible = false
make("UIScale", touch, "Pop")
local face = box(touch, "Face", 3, 3, 66, 66, "FFFFFF", 1)
surface(face, "32444A", "0E181C")
for j = 0, 1 do
	for _, side in {-1, 1} do
		slat(touch, "Chevron", 36 + side * 7, 19 + j * 11, 19, 5, side * 32, base)
	end
end
label(touch, "State", "ACTIVATE", 0, 38, 72, 24, 17, white)
glint(touch, "Glint")

for i = 1, 5 do
	local b = box(deck, "Move" .. i, 44 + (i - 1) * 98, 88, 88, 88, ink, 3, edge, true)
	b.AnchorPoint = mid
	make("UIScale", b, "Press")
	local panel = box(b, "Panel", 3, 3, 82, 79, "FFFFFF", 1)
	surface(panel, "293B41", "0C161A")
	local crown = box(b, "Crown", 4, 3, 80, 1, "819B9F")
	crown.BackgroundTransparency = 0.42
	box(b, "Channel", 5, 81, 78, 3, base)
	label(b, "Key", tostring(i), 0, 7, 88, 36, 33, white)
	local title = label(b, "MoveName", string.upper(kits.Heatblast.moves[i]), 4, 43, 80, 31, 16, white)
	title.TextScaled = true
	make("UITextSizeConstraint", title, "Limit", {MinTextSize = 8, MaxTextSize = 16})
	for j = 0, 1 do
		local mark = slat(b, "Bypass" .. j, 68 + j * 6, 15, 3, 11, 22, base)
		mark.Visible = i >= 4
	end
	glint(b, "Glint")
end

-- Figma's two-page layout, with the dial, plate and second set of glyphs
-- from the retained Framewisp portrait import. No dependency on plugin scripts.
local function image(parent, name, asset, x, y, width, height)
	return make("ImageLabel", parent, name, {
		BackgroundTransparency = 1, Image = "rbxassetid://" .. asset,
		Size = xy(width, height), Position = xy(x, y),
	})
end

local function readoutText(parent, name, value, x, y, w, h, size, hex, display)
	local t = label(parent, name, value, x, y, w, h, size, hex)
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextScaled = true
	t.TextWrapped = false
	make("UITextSizeConstraint", t, "Limit", {MinTextSize = 10, MaxTextSize = size})
	if not display then
		t.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold)
	end
	return t
end

-- The page one power symbols are editable lines and silhouettes.
local function symbol(p, index)
	local dark = "14282A"
	local function line(x, y, w, h, angle, fill)
		return slat(p, "Stroke", x, y, w, h, angle or 0, fill or white)
	end
	local function circle(x, y, size, fill)
		return box(p, "Disc", x - size/2, y - size/2, size, size, fill or white, size)
	end
	if index == 1 then
		circle(47, 53, 37)
		line(45, 39, 20, 28, -22)
		line(45, 30, 10, 15, -27)
		line(59, 44, 9, 18, 18)
		circle(46, 62, 14, dark)
		line(46, 56, 8, 12, -20, dark)
	elseif index == 2 then
		for _, side in {-1, 1} do
			for row = 0, 1 do
				line(47 + side * 13, 36 + row * 20, 19, 12, -side * 25)
				line(47 + side * 19, 32 + row * 20, 9, 11, -side * 25)
			end
		end
	elseif index == 3 then
		for j = 0, 1 do
			for _, side in {-1, 1} do
				line(36 + 20 * j, 47 + side * 7, 22, 9, -side * 47)
			end
		end
	elseif index == 4 then
		line(47, 30, 25, 6)
		line(47, 43, 42, 6)
		for _, side in {-1, 1} do
			line(47 + 16 * side, 36, 18, 6, 53 * side)
			line(47 + 10 * side, 54, 32, 7, -50 * side)
		end
	elseif index == 5 then
		circle(47, 47, 45)
		circle(47, 47, 23, dark)
		line(60, 42, 24, 9, 0, dark)
		line(42, 50, 24, 8, -46)
	elseif index == 6 then
		for j = -1, 1 do line(47 + j * 13, 47, 7, 46 - 8 * math.abs(j), 18) end
	elseif index == 7 then
		for _, side in {-1, 1} do
			line(47 + 13 * side, 49, 10, 39, 27 * side)
			line(47 + 17 * side, 37, 15, 13, 35 * side)
		end
		line(47, 38, 10, 20, 0)
		line(47, 63, 17, 7)
	elseif index == 8 then
		circle(48, 45, 34)
		line(56, 36, 22, 21, 0)
		line(38, 56, 35, 6, -45, dark)
		line(31, 63, 20, 5, -45)
	elseif index == 9 then
		for j = 0, 2 do line(47, 47, 6, 48, 60 * j) end
		line(47, 47, 6, 43, 90)
	else
		for j = -2, 2 do line(47 + 10 * j, 47, 6, 44 - 15 * math.abs(j)) end
	end
end

local menu = box(hud, "Selector", 0, 0, 1, 1, "04131A")
menu.Size = UDim2.fromScale(1, 1)
menu.BackgroundTransparency = 0.22
menu.Active = true
menu.Visible = false
menu.ZIndex = 8
local layout = box(menu, "Layout", 0, 0, 1220, 700)
layout.AnchorPoint = mid
layout.Position = UDim2.fromScale(0.5, 0.5)
make("UIScale", layout, "Responsive", {Scale = 0.5})
local wheel = box(layout, "Wheel", 0, 10, 680, 680)
local dial = image(wheel, "Dial", "138855322157573", 0, 0, 680, 680)
dial.AnchorPoint = mid
dial.Position = xy(340, 340)
local center = box(wheel, "ConfirmWatch", 340, 335, 245, 296, nil, nil, nil, true)
center.AnchorPoint = mid
make("UIScale", center, "Press")
image(center, "Artwork", "115510047313922", 0, 0, 245, 296)
local glyphs = {
	"74171062715265", "130751425535833", "138252825211956", "117955163747161", "91776881935094",
	"119346575145340", "138496221467159", "109999163742794", "102647411289979", "73214560543168",
}
local names = {}
for name, kit in kits do names[kit.index] = name end
for i, name in names do
	local angle = (i - 1) * math.pi / 5
	local x, y = 340 + 263.5 * math.sin(angle), 328 - 263.5 * math.cos(angle)
	local slot = box(wheel, "Slot" .. i, x, y, 94, 94, "14282A", 4, "597975", true)
	slot.AnchorPoint = mid
	slot.Outline.Thickness = 3
	slot.Visible = i <= 10
	make("UIScale", slot, "Pop")
	local rim = box(slot, "Inset", 4, 4, 86, 86, nil, 2, "314D4D")
	rim.Outline.Thickness = 2
	if i <= 10 then
		symbol(slot, i)
	else
		-- Clip the baked circular rim of the old Framewisp art, keeping the symbol.
		local icon = box(slot, "Icon", 25, 25, 44, 44)
		icon.ClipsDescendants = true
		image(icon, "Glyph", glyphs[i - 10], -25, -25, 94, 94)
	end
	local width = math.clamp(13 * #name + 14, 52, 170)
	local caption = box(slot, "Caption", 47 - width/2, 96, width, 28, "061316", 1)
	local t = label(caption, "NameLabel", string.upper(name), 1, 0, width-2, 28, 21, white)
	t.TextScaled = true
	t.TextWrapped = false
	make("UITextSizeConstraint", t, "Limit", {MinTextSize = 10, MaxTextSize = 21})
end

local panel = box(layout, "Readout", 764, 118, 426, 470)
image(panel, "Signal", "71374190203867", 0, 7, 44, 21)
readoutText(panel, "Channel", "DNA    01 / 20", 62, 0, 166, 34, 21, lime)
box(panel, "Rule", 240, 16, 186, 2, "3A5759")
readoutText(panel, "AlienName", "HEATBLAST", 0, 42, 426, 94, 74, white, true)
image(panel, "Slash", "75656745900872", 0, 140, 426, 14)
readoutText(panel, "SpecialLabel", "SPECIAL", 0, 174, 98, 39, 19, "B8CECA")
readoutText(panel, "Special", "Fire Surf", 112, 174, 314, 39, 27, white)
local pick = box(panel, "Select", 213, 292, 426, 88, nil, nil, nil, true)
pick.AnchorPoint = mid
make("UIScale", pick, "Press")
image(pick, "Plate", "77253084475994", 0, 0, 426, 88)
readoutText(pick, "Action", "SELECT", 33, 5, 230, 70, 48, ink, true)
local page = label(panel, "Page", "PAGE   1 / 2", 104, 382, 218, 54, 31, white)
for i, key in {"Previous", "Next"} do
	local arrow = box(panel, key, i == 1 and 44 or 382, 420, 88, 88, "122C2B", 3, "567E76", true)
	arrow.AnchorPoint = mid
	make("UIScale", arrow, "Press")
	image(arrow, "Arrow", i == 1 and "125089208520438" or "71607823678173", 27, 27, 34, 34)
	box(panel, "Page" .. i, 116 + 53 * i, 442, 42, 6, i == 1 and lime or "3A5759", 1)
end
local close = box(menu, "Close", 0, 0, 48, 48, "122C2B", 3, "547872", true)
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, -12, 0, 12)
image(close, "Cross", "113473804961484", 13, 13, 22, 22)

gui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
if imported and imported.Parent:IsA("ScreenGui") then imported.Parent.Enabled = false end
if previous then previous:Destroy() end
hud.Parent = gui
return hud:GetFullName()
