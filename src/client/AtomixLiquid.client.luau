-- LocalScript in StarterPlayerScripts. Tags on the six chambers survive cloning.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local TAG = "AtomixReactorLiquid"
local TILE = "rbxassetid://139048433205746"
local FRAME_TIME = 1 / 24
local VIEW_DISTANCE = 160

-- Phase and period differ slightly between chambers so the two arms circulate independently.
local chamberMotion = {
	["Atomix_ChestEnergy"] = { phase = 0.13, period = 6.5 },
	["Atomix_CrownCore"] = { phase = 0.62, period = 5.6 },
	["Atomix_ShoulderCell.L"] = { phase = 0.28, period = 6.2 },
	["Atomix_ShoulderCell.R"] = { phase = 0.76, period = 6.8 },
	["Atomix_ForearmCell.L"] = { phase = 0.05, period = 7.1 },
	["Atomix_ForearmCell.R"] = { phase = 0.47, period = 7.4 },
}

local active = {}

local function resize(part, textures)
	local diameter = math.max(part.Size.X, part.Size.Y, part.Size.Z)
	for _, texture in textures do
		texture.StudsPerTileU = diameter * 1.28
		texture.StudsPerTileV = diameter * 0.96
	end
end

local function bind(part)
	local motion = chamberMotion[part.Name]
	if active[part] or not part:IsA("MeshPart") or not motion then
		return
	end
	local textures = {}
	for _, face in Enum.NormalId:GetEnumItems() do
		local texture = Instance.new("Texture")
		texture.Name = "ReactorFlow_" .. face.Name
		texture.Archivable = false
		texture.Face = face
		texture.Texture = TILE
		table.insert(textures, texture)
	end
	resize(part, textures)
	for _, texture in textures do
		texture.Parent = part
	end
	active[part] = {
		motion = motion,
		textures = textures,
		resized = part:GetPropertyChangedSignal("Size"):Connect(function()
			resize(part, textures)
		end),
	}
end

local function unbind(part)
	local effect = active[part]
	if effect then
		active[part] = nil
		effect.resized:Disconnect()
		for _, texture in effect.textures do
			texture:Destroy()
		end
	end
end

CollectionService:GetInstanceAddedSignal(TAG):Connect(bind)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(unbind)
for _, part in CollectionService:GetTagged(TAG) do
	bind(part)
end

local accumulated = 0
RunService.Heartbeat:Connect(function(dt)
	accumulated += dt
	if accumulated < FRAME_TIME then
		return
	end
	accumulated %= FRAME_TIME
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local now = time()
	for part, effect in active do
		if part:IsDescendantOf(workspace) and (part.Position - camera.CFrame.Position).Magnitude < VIEW_DISTANCE then
			local phase = (now / effect.motion.period + effect.motion.phase) % 1
			local drift = 0.06 * math.sin(phase * math.pi * 2)
			for _, texture in effect.textures do
				texture.OffsetStudsU = drift * texture.StudsPerTileU
				texture.OffsetStudsV = -phase * texture.StudsPerTileV
			end
		end
	end
end)
