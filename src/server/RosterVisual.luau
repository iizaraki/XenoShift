-- Imported skinned rigs stay intact. Only clones are ever attached to players.
local Rig = {}
local cache = {}

local function key(value)
	return value:lower():gsub("[^%w]", "")
end

local function findModel(roster, name, index)
	local match
	local best = 0
	for _, candidate in roster:GetChildren() do
		if not candidate:IsA("Model") then continue end
		local id = key(candidate.Name)
		local score = 0
		if tonumber(candidate:GetAttribute("RosterIndex")) == index then score = 3
		elseif id == key(name) then score = 2
		elseif id:find(key(name), 1, true) and not id:find("ultimate") then score = 1 end
		if score > best then
			match, best = candidate, score
		elseif score > 0 and score == best then
			match = nil
		end
	end
	return match
end

-- Display pivots need not be centered or face the direction of player travel.
-- Paired left/right bones identify the imported rig's local horizontal axis.
local function axes(model)
	local limbs = {}
	for _, bone in model:GetDescendants() do
		if bone:IsA("Bone") then
			local base, side = bone.Name:match("^(.-)[%._%-]([LR])$")
			if base then
				limbs[base] = limbs[base] or {}
				limbs[base][side] = bone.WorldPosition
			end
		end
	end
	local right = Vector3.zero
	for _, pair in limbs do
		if pair.R and pair.L then
			local delta = (pair.R - pair.L) * Vector3.new(1, 0, 1)
			if delta.Magnitude > 0.01 then right += delta.Unit end
		end
	end
	local yaw = model:GetAttribute("FacingYaw")
	if typeof(yaw) == "number" then return CFrame.Angles(0, math.rad(yaw), 0) end
	if right.Magnitude < 0.5 then
		local forward = model:GetPivot().LookVector * Vector3.new(1, 0, 1)
		return forward.Magnitude > 0.5 and CFrame.lookAt(Vector3.zero, forward) or CFrame.identity
	end
	return CFrame.fromMatrix(Vector3.zero, right.Unit, Vector3.yAxis)
end

function Rig.resolve(roster, name, index)
	if not roster then return nil end
	local prior = cache[name]
	if prior and prior.model.Parent == roster then return prior end
	local model = findModel(roster, name, index)
	if not model or not model.Archivable then return nil end
	local pivot = model:GetPivot()
	local basis = CFrame.new(pivot.Position) * axes(model)
	local lo, hi
	for _, part in model:GetDescendants() do
		if part:IsA("MeshPart") and part.Transparency < 1 then
			local c = basis:ToObjectSpace(part.CFrame)
			local s = part.Size * 0.5
			local ext = c.XVector:Abs() * s.X + c.YVector:Abs() * s.Y + c.ZVector:Abs() * s.Z
			local a, b = c.Position - ext, c.Position + ext
			lo = lo and lo:Min(a) or a
			hi = hi and hi:Max(b) or b
		end
	end
	if not lo or not hi or hi.Y <= lo.Y then return nil end
	local base = basis * CFrame.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
	local result = { model = model, size = hi - lo, offset = base:ToObjectSpace(pivot) }
	cache[name] = result
	return result
end

-- Scale from the parked bind pose each time, including the pivot-to-feet offset.
function Rig.atHeight(info, height)
	if not height then return info end
	local ratio = height / info.size.Y
	return {
		model = info.model, size = info.size * ratio, scale = info.model:GetScale() * ratio,
		offset = CFrame.new(info.offset.Position * ratio) * info.offset.Rotation,
	}
end

local function footOffset(humanoid, root)
	local height = humanoid.HipHeight + root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		local leg = humanoid.Parent:FindFirstChild("Left Leg")
		height += leg and leg.Size.Y or 2
	end
	return height
end

function Rig.placement(info, root, humanoid, hover)
	local feet = root.CFrame * CFrame.new(0, hover - footOffset(humanoid, root), 0)
	local height = info.size.Y
	local inset = math.min(0.8, height * 0.12)
	local center = feet * CFrame.new(0, (height + inset) / 2, 0)
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { root.Parent }
	params.RespectCanCollide = true
	params.MaxParts = 1
	local space = Vector3.new(info.size.X, height - inset, info.size.Z)
	if height >= 300 then
		-- Check the outdoor vertical lane and full upper body. Lower-body
		-- scenery between widely planted feet should not veto the whole city.
		local lane = Vector3.new(8, height - inset, 8)
		if #workspace:GetPartBoundsInBox(center, lane, params) > 0 then return nil end
		center = feet * CFrame.new(0, height * 0.75, 0)
		space = Vector3.new(info.size.X, height * 0.5, info.size.Z)
	end
	if #workspace:GetPartBoundsInBox(center, space, params) > 0 then return nil end
	return feet * info.offset
end

-- Join one part per rigid assembly. Welding every vertex carrier directly to
-- the player would create cycles through the imported Motor6Ds.
function Rig.prepare(info, root, pivot)
	local clone = info.model:Clone()
	if info.scale then
		clone:ScaleTo(info.scale)
		clone:SetAttribute("TargetHeightStuds", info.size.Y)
	end
	clone.Name = "AlienBody"
	local floor = root.CFrame:ToObjectSpace(pivot * info.offset:Inverse()).Y
	local humanoid = root.Parent and root.Parent:FindFirstChildOfClass("Humanoid")
	local hover = humanoid and floor + footOffset(humanoid, root) or 0
	clone:SetAttribute("FootPivot", info.offset)
	clone:SetAttribute("FloorOffset", floor)
	clone:SetAttribute("ViewHeight", info.size.Y + math.round(hover * 100) / 100)
	local parents = {}
	local function head(part)
		while parents[part] ~= part do part = parents[part] end
		return part
	end
	for _, item in clone:GetDescendants() do
		if item:IsA("LuaSourceContainer") or item:IsA("Humanoid") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Anchored = false
			item.CanCollide, item.CanQuery, item.CanTouch = false, false, false
			item.Massless = true
			item.RootPriority = -127
			parents[item] = item
		end
	end
	clone:PivotTo(pivot)
	for _, joint in clone:GetDescendants() do
		if (joint:IsA("JointInstance") or joint:IsA("WeldConstraint")) and joint.Enabled then
			local a, b = joint.Part0, joint.Part1
			if parents[a] and parents[b] then
				parents[head(b)] = head(a)
			else
				joint:Destroy()
			end
		end
	end
	for part, parent in parents do
		if part == parent then
			local weld = Instance.new("WeldConstraint")
			weld.Name = "CarrierMount"
			weld.Part0, weld.Part1 = root, part
			weld.Parent = part
		end
	end
	return clone
end

-- Remember the exact original appearance, including the invisible movement
-- root and accessories that finish loading after a fast first selection.
function Rig.show(character, clone)
	local saved = {}
	local function hide(item)
		if item == clone or item:IsDescendantOf(clone) or saved[item] then return end
		local property, value
		if item:IsA("BasePart") or item:IsA("Decal") then
			property, value = "Transparency", 1
		elseif item:IsA("Trail") or item:IsA("Beam") or item:IsA("ParticleEmitter")
			or item:IsA("BillboardGui") or item:IsA("Light") or item:IsA("Highlight") then
			property, value = "Enabled", false
		end
		if property and item[property] ~= value then
			saved[item] = {property, item[property]}
			item[property] = value
		end
	end
	clone.Parent = character
	for _, item in character:GetDescendants() do hide(item) end
	local added = character.DescendantAdded:Connect(hide)
	return function()
		added:Disconnect()
		clone:Destroy()
		for item, original in saved do
			if item.Parent then item[original[1]] = original[2] end
		end
	end
end

return Rig
