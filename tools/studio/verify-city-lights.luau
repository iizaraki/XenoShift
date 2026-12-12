-- Sample from the Client command bar in Play while standing still in Times Square.
-- Run at midday, twilight and night after nearby objects finish streaming.
local lighting = game:GetService("Lighting")
local tags = game:GetService("CollectionService")
local windows = assert(workspace:FindFirstChild("Local night windows"))
local t = math.clamp((lighting:GetSunDirection().Y + .12)/.36,0,1)
local expected = 1-t*t*(3-2*t)
local lights,panes = 0,0
for _,tag in {"XenoShiftCityLamp","XenoShiftSignLight"} do
	for _,light in tags:GetTagged(tag) do
		local strength = light.Brightness / light:GetAttribute("NightBrightness")
		assert(math.abs(strength-expected)<.002,"Brightness on "..light:GetFullName())
		assert(light.Enabled == (expected>0),"Switch on "..light:GetFullName())
		lights += 1
	end
end
local walls = #tags:GetTagged("XenoShiftWindowWall")
for _,pane in windows:GetDescendants() do
	if pane:IsA("BasePart") then
		assert(pane.Anchored and not pane.CanCollide and not pane.CanTouch and not pane.CanQuery)
		assert(math.abs(1-pane.Transparency-expected)<.002,"Window fade")
		panes += 1
	end
end
assert(lights>0 and walls>0,"Wait for the city to stream in")
assert(#windows:GetChildren()==(expected>0 and walls or 0),"Wait for the window queue to settle")
assert((expected>0)==(panes>0),"Unexpected pane count")
return {Hour=lighting.ClockTime,Strength=expected,Lights=lights,Walls=walls,Panes=panes}
