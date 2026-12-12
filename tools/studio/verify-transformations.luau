-- Studio Edit mode. Inspect cloned templates off-world. No Workspace changes.
local services = game:GetService("ServerScriptService")
local roster = assert(game.ServerStorage:FindFirstChild("ParkedAlienRoster"), "Missing ParkedAlienRoster")
local function fresh(module)
	local copy = module:Clone()
	local result = require(copy)
	copy:Destroy()
	return result
end
local Rig = fresh(services.RosterVisual)
local Rules = fresh(services.TransformationRules)
local kits = fresh(game.ReplicatedStorage.HudKits)
local seen = {}
local failures = {}
local passed = 0
for name, kit in kits do
	local carrier = Instance.new("Part")
	local ok, reason = pcall(function()
		assert(Rules.forms[name], "Unknown form")
		local info = assert(Rig.resolve(roster, name, kit.index), "No unique model")
		assert(not seen[info.model], "Duplicate template")
		seen[info.model] = true
		info = Rig.atHeight(info, Rules.forms[name].height)
		assert(info.size.Y > 0 and info.size.X > 0 and info.size.Z > 0, "Empty body")
		local body = Rig.prepare(info, carrier, info.offset)
		body.Parent = carrier
		local parts, bones, anchors = 0, 0, 0
		for _, part in body:GetDescendants() do
			if part:IsA("BasePart") then
				assert(part.Massless and not part.Anchored and not part.CanCollide, part.Name)
				if part:IsA("MeshPart") then parts += 1 end
			elseif part:IsA("Bone") then
				bones += 1
			elseif part:IsA("WeldConstraint") and part.Name == "CarrierMount" then
				assert(part.Part0 == carrier and part.Part1:IsDescendantOf(body), "Detached assembly")
				anchors += 1
			end
		end
		assert(parts > 0 and bones > 0 and anchors > 0, "Missing meshes, bones or mounts")
		print(string.format("%s %.2f studs, %d meshes, %d bones, %d mounts", name, info.size.Y, parts, bones, anchors))
	end)
	carrier:Destroy()
	if ok then passed += 1 else table.insert(failures, name .. " " .. tostring(reason)) end
end
-- Re-measure actual cloned meshes in a new resolver, avoiding cached display bounds.
for _, height in {300, 500} do
	local config = Rules.forms["Way Big"]
	assert(height == config.height or height == config.ultimateHeight)
	local scaled = Rig.atHeight(Rig.resolve(roster, "Way Big", 18), height)
	local test = Instance.new("Folder")
	local carrier = Instance.new("Part")
	local clone = Rig.prepare(scaled, carrier, scaled.offset)
	clone.Parent = test
	local bounds = fresh(services.RosterVisual).resolve(test, "Way Big", 18)
	assert(math.abs(bounds.size.Y - height) < 0.001)
	assert((bounds.offset.Position - scaled.offset.Position).Magnitude < 0.001)
	test:Destroy()
	carrier:Destroy()
end
assert(#failures == 0 and passed == 20, table.concat(failures, "\n"))
return "Verified 20 imported display templates"
