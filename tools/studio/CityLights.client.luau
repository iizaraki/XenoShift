-- StarterPlayerScripts.CityLights. Compute from shared server time, including for late joiners.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local lampTag = "XenoShiftCityLamp"
local spillTag = "XenoShiftSignLight"
local wallTag = "XenoShiftWindowWall"

local function daylight()
	local seconds = Lighting:GetAttribute("CityDaySeconds")
	local epoch = Lighting:GetAttribute("CityDayEpoch")
	if seconds and epoch then
		Lighting.ClockTime = ((workspace:GetServerTimeNow() - epoch) % seconds) * 24 / seconds
	end
	-- Fade from full brightness at about 7 degrees below the horizon to off at 14 above.
	local t = math.clamp((Lighting:GetSunDirection().Y + .12) / .36, 0, 1)
	return t*t*(3-2*t)
end

local alpha = 1-daylight()
local night = alpha > 0
local resting = Color3.fromRGB(212,220,214)
local dim = Color3.fromRGB(78,85,80)
local function updateLamp(lamp)
	local lens = lamp.Parent
	if not lens or not lens:IsA("BasePart") then return end
	lamp.Brightness = lamp:GetAttribute("NightBrightness") * alpha
	lamp.Enabled = night
	-- The billboard image stays readable during the day. Only its light spill fades.
	if lamp:HasTag(spillTag) then return end
	if alpha > .12 then
		lens.Material = Enum.Material.Neon
		lens.Color = dim:Lerp(lamp.Color, (alpha-.12)/.88)
	else
		lens.Material = Enum.Material.SmoothPlastic
		lens.Color = resting
	end
end

-- Window strips sit just outside the glass and behind the original masonry and mullions.
local warm = {Color3.fromRGB(255,184,99), Color3.fromRGB(255,214,156), Color3.fromRGB(212,163,113)}
local cool = {Color3.fromRGB(134,198,237), Color3.fromRGB(182,211,223), Color3.fromRGB(247,222,175)}
local windows = Instance.new("Folder")
windows.Name = "Local night windows"
windows.Parent = workspace
local panels = {}
local panes = {}

local function strip(folder,cf,size,color)
	local pane = Instance.new("Part")
	pane.Name = "Lit offices"
	pane.Anchored = true
	pane.CanCollide = false
	pane.CanTouch = false
	pane.CanQuery = false
	pane.CastShadow = false
	pane.Material = Enum.Material.Neon
	pane.Color = color
	pane.Size = size
	pane.CFrame = cf
	pane.Transparency = 1-alpha
	panes[pane] = true
	pane.Parent = folder
end

local function fillWall(wall)
	if panels[wall] or not wall:IsDescendantOf(workspace) then return end
	local owner = wall.Parent
	local kind = owner:GetAttribute("Use")
	local p = wall.Position
	local seed = math.floor(37*p.X + 103*p.Y + 71*p.Z)
	local rng = Random.new(seed)
	local folder = Instance.new("Folder")
	folder.Name = owner.Name
	panels[wall] = folder
	local palette = (kind == "Brownstone" or kind == "Masonry" or rng:NextNumber() < .48) and warm or cool
	local size = wall.Size
	local shared = wall.Name == "Glazed facade" or wall.Name == "Curtain wall" or wall.Name == "Clerestory"
	local side = wall.Name == "Side window bays"
	local front = wall.Name == "Window bays"
	local facing = 1
	local floorPitch, floorY, floors
	if front or side then
		local shell = owner:FindFirstChild("Building shell")
		if not shell then panels[wall] = nil; folder:Destroy(); return end
		facing = math.sign(side and p.X-shell.Position.X or p.Z-shell.Position.Z)
		floors = math.max(2, math.floor((shell.Size.Y-.5)/10+.5))
		floorPitch = (shell.Size.Y-.5)/floors
		floorY = shell.Position.Y-shell.Size.Y/2+floorPitch*.61
	elseif wall.Name == "Curtain wall" then
		floors = math.max(1, math.floor(size.Y/10))
		floorPitch = 10
		floorY = p.Y-size.Y/2+5.35
	elseif wall.Name == "Glazed facade" then
		floors = math.max(1, math.floor(size.Y/(kind == "Warehouse" and 12 or 9.2)+.5))
		floorPitch = size.Y/floors
		floorY = p.Y-size.Y/2+floorPitch*.64
	else
		floors = 1
		floorPitch = size.Y
		floorY = p.Y
	end

	local faces = if shared then {0,1,2,3} elseif side then {facing>0 and 1 or 3} else {facing>0 and 0 or 2}
	for _,face in faces do
		local width = face%2==0 and size.X or size.Z
		local depth = face%2==0 and size.Z or size.X
		local frame = CFrame.new(p)*CFrame.Angles(0,face*math.pi/2,0)
		local bays = if wall.Name=="Curtain wall" then 5 elseif side then 4
			elseif front then math.max(3,math.floor((width+3)/(kind=="Brownstone" and 10 or 16)))
			else math.max(1,math.ceil(width/(kind=="Deco" and 13 or kind=="Warehouse" and 21 or 16)))
		local step = (width-1.8)/bays
		local forced = rng:NextInteger(1,floors)
		for row=1,floors do
			if row~=forced and rng:NextNumber()>.56 then continue end
			local start = rng:NextInteger(1,bays)
			local run = rng:NextInteger(1,math.min(bays-start+1,3))
			local x = (start-1+run/2-bays/2)*step
			local y = floorY+(row-1)*floorPitch-p.Y
			local height = math.min(5.6, floorPitch*.52, size.Y-2*math.abs(y)-.3)
			if height>.4 then
				local tint = palette[rng:NextInteger(1,#palette)]
				strip(folder,frame*CFrame.new(x,y,depth/2+.066),Vector3.new(math.max(1,step*run-1.82),height,.09),tint)
			end
		end
	end
	folder.Parent = windows
end

local function forget(wall)
	local folder = panels[wall]
	if folder then
		for _,pane in folder:GetChildren() do panes[pane] = nil end
		folder:Destroy()
		panels[wall] = nil
	end
end

-- Spread dusk and large stream-in bursts over frames. A dawn change invalidates pending work.
local pending = {}
local draining = false
local function enqueue(wall)
	if not night then return end
	table.insert(pending,wall)
	if draining then return end
	draining = true
	task.defer(function()
		while #pending>0 do
			for _=1,12 do
				local nextWall = table.remove(pending)
				if not nextWall then break end
				if nextWall:HasTag(wallTag) then fillWall(nextWall) end
			end
			if #pending>0 then task.wait() end
		end
		draining = false
	end)
end

local function refresh(changed)
	for _,tag in {lampTag,spillTag} do
		for _,lamp in CollectionService:GetTagged(tag) do updateLamp(lamp) end
	end
	if changed and night then
		for _,wall in CollectionService:GetTagged(wallTag) do enqueue(wall) end
	elseif changed then
		table.clear(pending)
		for wall in panels do forget(wall) end
	elseif night then
		-- Update just the streamed windows, only while the sun crosses the horizon.
		for pane in panes do pane.Transparency = 1-alpha end
	end
end
for _,tag in {lampTag,spillTag} do
	CollectionService:GetInstanceAddedSignal(tag):Connect(updateLamp)
end
CollectionService:GetInstanceAddedSignal(wallTag):Connect(enqueue)
CollectionService:GetInstanceRemovedSignal(wallTag):Connect(forget)
refresh(true)

while task.wait(.1) do
	local brightness = 1-daylight()
	if brightness ~= alpha then
		local changed = night ~= (brightness > 0)
		night = brightness > 0
		alpha = brightness
		refresh(changed)
	end
end
