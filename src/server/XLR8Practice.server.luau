-- A Studio-only test lane in the existing open plaza. No saved NPCs or rewards.
local Run = game:GetService("RunService")
if not Run:IsStudio() then return end

local folder = Instance.new("Folder")
folder.Name = "SpeedPractice"
folder.Parent = workspace
local steel = Color3.fromRGB(34,45,57)
local ceramic = Color3.fromRGB(180,202,211)
local function spawnTarget(name, x, z, guard)
	local model = Instance.new("Model")
	model.Name = name
	local tint = guard and Color3.fromRGB(71,200,255) or Color3.fromRGB(255,133,61)
	local pivot = CFrame.new(x, 4, z)
	local function part(id, size, offset, color, lit)
		local obj = Instance.new("Part")
		obj.Name = id
		obj.Size = size
		obj.CFrame = pivot * CFrame.new(offset)
		obj.Color = color
		obj.Material = lit and Enum.Material.Neon or Enum.Material.SmoothPlastic
		obj.Anchored = true
		obj.CanCollide, obj.CanTouch, obj.CanQuery = false, false, id == "HumanoidRootPart"
		obj.Parent = model
		return obj
	end
	local root = part("HumanoidRootPart", Vector3.new(2,5,1), Vector3.zero, steel)
	root.Transparency = 1
	model.PrimaryPart = root
	part("Chassis",Vector3.new(2.25,2.1,1.1),Vector3.zero,steel)
	part("Plate",Vector3.new(1.9,1.25,1.2),Vector3.new(0,0.15,0),ceramic)
	part("Core",Vector3.new(0.55,0.55,1.24),Vector3.new(0,0.15,0),tint,true)
	part("Head",Vector3.new(1.5,1.1,1.05),Vector3.new(0,1.75,0),steel)
	part("Visor",Vector3.new(1.25,0.24,1.09),Vector3.new(0,1.83,0),tint,true)
	for _, sign in {-1,1} do
		part("Arm",Vector3.new(.6,1.7,.8),Vector3.new(1.56*sign,-.1,0),steel)
		part("Shoulder",Vector3.new(.78,.75,.98),Vector3.new(1.56*sign,.68,0),ceramic)
		part("Leg",Vector3.new(.72,1.5,.8),Vector3.new(.61*sign,-1.8,0),steel)
		part("Boot",Vector3.new(.88,.5,1.3),Vector3.new(.61*sign,-2.75,0),ceramic)
	end
	local h = Instance.new("Humanoid")
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.MaxHealth, h.Health = 120, 120
	h.Parent = model
	model:SetAttribute("PracticeTarget",true)
	model:SetAttribute("Blocking",guard)
	model:AddTag("XenoEnemy")
	local board = Instance.new("BillboardGui")
	board.Name = "Readout"
	board.Size = UDim2.fromOffset(106,26)
	board.StudsOffset = Vector3.new(0,3.3,0)
	board.MaxDistance = 75
	board.Parent = root
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1,1)
	label.TextSize = 15
	label.TextColor3 = Color3.new(1,1,1)
	label.BackgroundColor3 = steel
	label.BackgroundTransparency = 0.16
	label.FontFace = Font.new("rbxasset://fonts/families/Bangers.json")
	label.Parent = board
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = tint
	bar.BorderSizePixel = 0
	bar.Position = UDim2.fromScale(0,1)
	bar.Parent = label
	local function update()
		local value = math.abs(h.Health - math.round(h.Health)) < .01 and tostring(math.round(h.Health))
			or string.format("%.1f", h.Health)
		label.Text = (guard and "GUARD    " or "TRAINING    ") .. value
		bar.Size = UDim2.new(h.Health/h.MaxHealth,0,0,3)
	end
	local revision = 0
	h.HealthChanged:Connect(function()
		update()
		revision += 1
		if h.Health <= 0 or h.Health >= h.MaxHealth then return end
		local ticket = revision
		task.delay(9, function()
			if revision == ticket and h.Health > 0 and model.Parent then
				model:PivotTo(pivot)
				h.Health = h.MaxHealth
			end
		end)
	end)
	h.Died:Once(function()
		task.delay(.18, function() model:Destroy() end)
		task.delay(3, spawnTarget, name, x, z, guard)
	end)
	model.Parent = folder
	update()
end

spawnTarget("Pacer", 0, -12, false)
spawnTarget("Guard", 8, -9, true)
spawnTarget("Runner", -8, -17, false)
spawnTarget("Anchor", 0, -34, false)
