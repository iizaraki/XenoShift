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
local ink, edge, white, lime = "080E13", "10191C", "F4F8F7", "ADF84B"
local initialEnergy = kits.Heatblast.color:ToHex()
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

-- All of the hardware shares a palette. Color from a kit is reserved for Ultimate.
local function finish(part, rotation, stops)
	local keys = {}
	for _, stop in stops do
		table.insert(keys, ColorSequenceKeypoint.new(stop[1], color(stop[2])))
	end
	make("UIGradient", part, "Surface", { Rotation = rotation, Color = ColorSequence.new(keys) })
end

local function edgeLight(parent, name, x, y, w, hex, alpha)
	local line = box(parent, name, x, y, w, 1, hex)
	line.BackgroundTransparency = alpha
	return line
end

-- A satin rim catches the light along the top and falls off on the bottom.
local function housing(button, w, h)
	button.BackgroundColor3 = color("FFFFFF")
	button.Outline.Thickness = 1.25
	finish(button, 80, {
		{0, "C1CBCE"}, {0.045, "718187"}, {0.17, "455159"},
		{0.72, "1E282E"}, {0.94, "4A5960"}, {1, "152027"},
	})
	local seat = box(button, "Recess", 2, 2, w-4, h-4, "070C10", 2)
	local panel = box(seat, "Panel", 2, 2, w-8, h-9, "FFFFFF", 1)
	finish(panel, 90, {
		{0, "46545A"}, {0.045, "334048"}, {0.49, "202D34"},
		{0.52, "1B272D"}, {1, "10181E"},
	})
	edgeLight(button, "Crown", 6, 4, w - 12, "B9C9D1", 0.5)
	edgeLight(button, "LowerRim", 5, h-3, w - 10, "859098", 0.62)
end

local function indicator(p, x, y, w)
	box(p, "Socket", x-2, y-2, w+4, 7, "050B0B", 1)
	local strip = box(p, "Channel", x, y, w, 3, lime)
	surface(strip, "FFFFFF", "8FC778")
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

-- The gradient axis projects h * (slope + 1/slope) across the bar.
-- The central 96% stays solid. The two ramps make parallel, softened cuts.
local function slant(frame, width, height)
	local slope = 0.4
	make("UIGradient", frame, "Slant", {
		Rotation = math.deg(math.atan(slope)),
		Scale = (width / height - slope) / ((slope + 1 / slope) * 0.96),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.019, 1),
			NumberSequenceKeypoint.new(0.021, 0), NumberSequenceKeypoint.new(0.979, 0),
			NumberSequenceKeypoint.new(0.981, 1), NumberSequenceKeypoint.new(1, 1),
		}),
	})
end

local function meter(p, name, x, y, w, h, hex, value, angled)
	local m, track
	if angled then
		m = box(p, name, x, y, w, h)
		for _, layer in {"Outline", "Aura"} do
			local rim = box(m, layer, -1, -1, w + 2, h + 2, ink)
			rim.Size = UDim2.new(1, 2, 1, 2)
			slant(rim, w + 2, h + 2)
		end
		m.Aura.BackgroundColor3 = color(hex)
		m.Aura.BackgroundTransparency = 1
		-- Only the fill changes size. The mask stays fixed for the whole charge.
		track = make("CanvasGroup", m, "Track", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2,
		})
		slant(track, w, h)
		local bed = box(track, "Bed", 0, 0, w, h, "223135")
		bed.Size = UDim2.fromScale(1, 1)
		surface(bed, "46555D", "DEE6EA")
	else
		m = box(p, name, x, y, w, h, ink, 1, ink)
		m.Outline.Thickness = 1
		track = box(m, "Track", 0, 0, w, h, "223135", 1)
		surface(track, "46555D", "DEE6EA")
	end
	local fill = box(track, "Fill", 0, 0, 1, 1, hex, 1)
	fill.Size = UDim2.fromScale(value, 1)
	finish(fill, 90, {{0, "AFB9BC"}, {0.18, "FFFFFF"}, {0.63, "F2F5F6"}, {1, "B2C1C8"}})
	local shine = box(fill, "Shine", 2, 1, 1, 2, white, 1)
	shine.BackgroundTransparency = 0.68
	shine.Size = UDim2.new(1, -4, 0, 2)
	glint(fill, "Glint")
	fill.Visible = value > 0
	local tip = box(track, "Tip", 0, 0, 2, h, white, 1)
	tip.AnchorPoint = mid
	tip.Position = UDim2.fromScale(value, 0.5)
	tip.Visible = value > 0
	for j = 1, 3 do
		local halo = box(tip, "Light" .. j, 1, h / 2, 4 + 5 * j, h + j * 3, hex, 6)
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
-- Author the Studio preview and the responsive Play layouts at the same proportion.
local uiScale = 0.70
hud:SetAttribute("InterfaceScale", uiScale)
make("BindableEvent", hud, "MoveRequested")
make("BindableEvent", hud, "WatchRequested")
make("BindableEvent", hud, "UltimateRequested")
make("BindableEvent", hud, "SelectionRequested")
-- The original single Framewisp image rotates about its own center.
-- The charge control stays level and has no label or countdown.
local watch = box(hud, "OpenWatch", 0, 0, 152, 136, nil, nil, nil, true)
watch.AnchorPoint = Vector2.new(0.5, 0)
watch.Position = UDim2.new(0.5, 0, 0, 7)
make("UIScale", watch, "Responsive", { Scale = uiScale * 0.65 })
local case = box(watch, "Case", 76, 56, 136, 112)
case.AnchorPoint = mid
make("UIScale", case, "Press")
local faceAsset = source and source.Image or "rbxassetid://115510047313922"
make("ImageLabel", case, "Shadow", {
	BackgroundTransparency = 1, Size = xy(113, 137), AnchorPoint = mid,
	Position = UDim2.new(0.5, 0, 0.5, 3), Rotation = 90, Image = faceAsset,
	ImageColor3 = color("000000"), ImageTransparency = 0.54,
})
make("ImageLabel", case, "Dial", {
	BackgroundTransparency = 1, Size = xy(112, 136), AnchorPoint = mid,
	Position = UDim2.fromScale(0.5, 0.5), Rotation = 90,
	Image = faceAsset,
})
meter(watch, "WatchCharge", 2, 117, 148, 11, lime, 1)

local deck = box(hud, "CombatDeck", 0, 0, 480, 132)
deck.AnchorPoint = Vector2.new(0.5, 1)
deck.Position = UDim2.new(0.5, 0, 1, -12)
make("UIScale", deck, "Responsive", { Scale = uiScale * 0.75 })
-- Center the narrower meter independently of the fixed-width move row.
local meterRatio = 0.70
local ult = meter(deck, "Ultimate", 0, 11, deck.Size.X.Offset * meterRatio, 18, initialEnergy, 0, true)
ult.AnchorPoint = Vector2.new(0.5, 0)
ult.Position = UDim2.new(0.5, 0, 0, 11)
ult.Size = UDim2.new(meterRatio, 0, 0, 18)
local burst = box(ult, "Burst", 0, 0, 30, 30)
burst.Position = UDim2.new(1, -4, 0.5, 0)
burst.ZIndex = 3
burst.AnchorPoint = mid
for j = 0, 3 do
	local ray = slat(burst, "Ray", 15, 15, j % 2 == 0 and 3 or 2, j % 2 == 0 and 30 or 17, j * 45 + 10, white)
	ray.BackgroundTransparency = 1
end
-- Bare lettering over the active fill. The clear hit area has no plate.
local activate = box(deck, "Activate", 240, 20, 188, 32, nil, nil, nil, true)
activate.AnchorPoint = mid
activate.ZIndex = 4
activate.Visible = false
local prompt = label(activate, "State", "Press G to activate", 0, 0, 188, 32, 16, ink)
prompt.TextWrapped = false

-- A dedicated, neutral touch control stays clear of the movement buttons.
local touch = box(hud, "ActivateTouch", 0, 0, 72, 72, ink, 3, edge, true)
touch.AnchorPoint = mid
touch.Position = UDim2.new(1, -62, 1, -186)
touch.Visible = false
make("UIScale", touch, "Pop", {Scale = uiScale})
housing(touch, 72, 72)
for j = 0, 1 do
	for _, side in {-1, 1} do
		slat(touch, "Chevron", 36 + side * 7, 18 + j * 10, 19, 5, side * 32, j == 0 and white or lime)
	end
end
label(touch, "State", "ACTIVATE", 0, 36, 72, 23, 17, white)
indicator(touch, 17, 61, 38)
glint(touch, "Glint")

for i = 1, 5 do
	local b = box(deck, "Move" .. i, 44 + (i - 1) * 98, 88, 88, 88, ink, 3, edge, true)
	b.AnchorPoint = mid
	make("UIScale", b, "Press")
	housing(b, 88, 88)
	indicator(b, 16, 77, 56)
	label(b, "KeyShadow", tostring(i), 0, 9, 88, 32, 31, "04080A")
	label(b, "Key", tostring(i), 0, 7, 88, 32, 31, white)
	local title = label(b, "MoveName", string.upper(kits.Heatblast.moves[i]), 5, 40, 78, 31, 16, "E8EFF1")
	title.TextScaled = true
	make("UITextSizeConstraint", title, "Limit", {MinTextSize = 8, MaxTextSize = 16})
	for j = 0, 1 do
		local mark = slat(b, "Bypass" .. j, 66 + j * 6, 16, 3, 11, 22, lime)
		mark.Visible = i >= 4
	end
	glint(b, "Glint")
	local shade = box(b, "Cooldown", 0, 0, 1, 1, "020609", 3)
	shade.AnchorPoint = Vector2.new(0, 1)
	shade.Position = UDim2.fromScale(0, 1)
	shade.Size = UDim2.fromScale(1, 0)
	shade.BackgroundTransparency = 0.24
	shade.ZIndex = 5
	shade.Visible = false
end

-- Figma's two-page layout, with the dial and second set of glyphs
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
	-- Each drop keeps one pointed corner and three curved corners.
	local function drop(x, y, size, rotation, tint)
		local shape = line(x, y, size, size, rotation, tint)
		shape.Corner.CornerRadius = UDim.new(0.5, 0)
		shape.Corner.TopLeftRadius = UDim.new(0, 0)
		return shape
	end
	if index == 1 then
		circle(47, 54, 37)
		drop(46, 40, 27, 33)
		drop(59, 46, 17, 74)
		drop(35, 48, 16, 7)
		drop(47, 62, 16, 51, dark)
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
		local leaf = drop(48, 44, 37, 90)
		leaf.Corner.BottomRightRadius = UDim.new(0, 0)
		line(40, 53, 31, 5, -45, dark)
		line(28, 65, 11, 5, -45)
	elseif index == 9 then
		for j = 0, 2 do line(47, 47, 6, 48, 60 * j) end
		line(47, 47, 6, 43, 90)
	else
		for j = -2, 2 do line(47 + 10 * j, 47, 6, 44 - 15 * math.abs(j)) end
	end
end

local menu = box(hud, "Selector", 0, 0, 1, 1, "FFFFFF")
finish(menu, 13, {{0, "050D12"}, {0.36, "12292D"}, {0.70, "091318"}, {1, "04090D"}})
menu.Size = UDim2.fromScale(1, 1)
menu.BackgroundTransparency = 0.22
menu.Active = true
menu.Visible = false
menu.ZIndex = 8
local layout = box(menu, "Layout", 0, 0, 1220, 700)
layout.AnchorPoint = mid
layout.Position = UDim2.fromScale(0.5, 0.5)
make("UIScale", layout, "Responsive", {Scale = uiScale * 0.5})
local wheel = box(layout, "Wheel", 0, 10, 680, 680)
local dial = image(wheel, "Dial", "138855322157573", 0, 0, 680, 680)
dial.AnchorPoint = mid
dial.Position = xy(340, 340)
local center = box(wheel, "ConfirmWatch", 340, 335, 245, 296, nil, nil, nil, true)
center.AnchorPoint = mid
make("UIScale", center, "Press")
local shadow = image(center, "Shadow", "115510047313922", 0, 7, 245, 296)
shadow.ImageColor3 = color("000000")
shadow.ImageTransparency = 0.42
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
	housing(slot, 94, 94)
	-- Match the dark inset behind the symbol to the cropped Framewisp artwork.
	local screen = box(slot, "Inset", 6, 6, 82, 81, "FFFFFF", 2)
	finish(screen, 90, {
		{0, "2E4044"}, {0.19, "14282A"}, {0.82, "14282A"}, {1, "0B181C"},
	})
	box(slot, "Focus", 28, 83, 38, 3, lime).Visible = false
	if i <= 10 then
		symbol(slot, i)
	else
		-- Clip the baked circular rim of the old Framewisp art, keeping the symbol.
		local icon = box(slot, "Icon", 25, 25, 44, 44)
		icon.ClipsDescendants = true
		image(icon, "Glyph", glyphs[i - 10], -25, -25, 94, 94)
	end
	local width = math.clamp(13 * #name + 14, 52, 170)
	local caption = box(slot, "Caption", 47 - width/2, 96, width, 28, "080E12", 2)
	local t = label(caption, "NameLabel", string.upper(name), 1, 0, width-2, 28, 21, white)
	t.TextScaled = true
	t.TextWrapped = false
	make("UITextSizeConstraint", t, "Limit", {MinTextSize = 10, MaxTextSize = 21})
end

local panel = box(layout, "Readout", 756, 118, 426, 470)
-- A recessed display keeps text readable over a bright street or a dark skyline.
local console = box(panel, "Console", -30, -30, 486, 530, "FFFFFF", 5, "0A1014")
finish(console, 71, {
	{0, "6C7A80"}, {0.08, "37454D"}, {0.54, "172027"}, {0.9, "455258"}, {1, "222D34"},
})
local glass = box(console, "Glass", 4, 4, 478, 522, "FFFFFF", 3, "080C0F")
finish(glass, 96, {{0, "1B2B31"}, {0.23, "0D1B20"}, {0.72, "0B1519"}, {1, "101B20"}})
edgeLight(console, "Edge", 10, 4, 466, "A8B9C0", 0.55)
for _, x in {14, 472} do
	for _, y in {15, 515} do
		box(console, "Pin", x-3, y-3, 6, 6, "52646A", 3, ink)
	end
end
image(panel, "Signal", "71374190203867", 1, 6, 43, 21)
readoutText(panel, "Channel", "DNA    01 / 20", 62, 0, 166, 34, 22, lime)
edgeLight(panel, "Rule", 234, 16, 192, "739296", 0.36)
readoutText(panel, "AlienName", "HEATBLAST", 0, 39, 426, 90, 71, white, true)
edgeLight(panel, "Divider", 0, 139, 426, "779098", 0.6)
box(panel, "Accent", 0, 138, 65, 3, lime)
readoutText(panel, "SpecialLabel", "SPECIAL", 0, 165, 94, 40, 18, "A3B5B9")
readoutText(panel, "Special", "Fire Surf", 110, 165, 316, 40, 27, white)
local pick = box(panel, "Select", 213, 285, 426, 88, ink, 3, edge, true)
pick.AnchorPoint = mid
make("UIScale", pick, "Press")
housing(pick, 426, 88)
local plate = box(pick, "Plate", 4, 4, 418, 79, "FFFFFF", 1)
finish(plate, 90, {
	{0, "E0FFA3"}, {0.05, "BFFD63"}, {0.48, "A9EE49"},
	{0.55, "9BE436"}, {0.93, "85CB2D"}, {1, "598825"},
})
edgeLight(pick, "Polish", 10, 6, 406, "FFFFFF", 0.42)
readoutText(pick, "Action", "SELECT", 29, 7, 239, 70, 45, ink, true)
for i = 0, 1 do
	for _, side in {-1, 1} do
		slat(pick, "Arrow", 357 + i*20, 43 + side*8, 24, 7, -side*48, ink)
	end
end
glint(pick, "Glint")
edgeLight(panel, "LowerRule", 0, 353, 426, "778E95", 0.62)
label(panel, "Page", "PAGE   1 / 2", 104, 382, 218, 54, 29, white)
for i, key in {"Previous", "Next"} do
	local arrow = box(panel, key, i == 1 and 44 or 382, 420, 88, 88, ink, 3, edge, true)
	arrow.AnchorPoint = mid
	make("UIScale", arrow, "Press")
	housing(arrow, 88, 88)
	image(arrow, "Arrow", i == 1 and "125089208520438" or "71607823678173", 28, 27, 32, 32)
	box(panel, "Page" .. i, 166 + 50*(i-1), 440, 43, 5, i == 1 and lime or "405059", 1)
end
local close = box(menu, "Close", 0, 0, 48, 48, ink, 3, edge, true)
close.AnchorPoint = Vector2.new(1, 0)
close.Position = UDim2.new(1, -12, 0, 12)
make("UIScale", close, "Responsive", {Scale = uiScale})
housing(close, 48, 48)
image(close, "Cross", "113473804961484", 14, 14, 20, 20)

gui.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
if imported and imported.Parent:IsA("ScreenGui") then imported.Parent.Enabled = false end
if previous then previous:Destroy() end
hud.Parent = gui
return hud:GetFullName()
