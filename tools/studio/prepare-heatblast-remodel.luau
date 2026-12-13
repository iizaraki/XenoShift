-- Studio Edit mode, Command Bar. Import Heatblast_Remodel.glb with skinning.
-- Select its outer Model, or clear selection and name it Workspace.Heatblast_Remodel.
-- Run with "check" to inspect the import without moving anything. Use "install"
-- to park it, then start a new Play session and select Heatblast.
-- To undo, stop Play and run this script with MODE = "restore". The original
-- returns to slot 1, the raw import to its former parent, and the retired
-- template stays in ServerStorage. No mesh or texture uploads are performed.
local MODE = "install"

local run = game:GetService("RunService")
assert(run:IsStudio() and run:IsEdit(), "Stop Play and use the Studio Command Bar in Edit mode")
assert(MODE == "install" or MODE == "check" or MODE == "restore", "Unknown mode")
local storage = game:GetService("ServerStorage")
local roster = assert(storage:FindFirstChild("ParkedAlienRoster"), "Missing ParkedAlienRoster")
local backupName = "HeatblastBeforeRemodel"
local backup = storage:FindFirstChild(backupName)

local function fresh(module)
	-- RosterVisual caches by species. Each independent measurement needs a fresh cache.
	local copy = module:Clone()
	local value = require(copy)
	copy:Destroy()
	return value
end

local visual = game:GetService("ServerScriptService").RosterVisual
local function measure(container)
	return assert(fresh(visual).resolve(container, "Heatblast", 1), "Cannot resolve one visible Heatblast")
end

local current = measure(roster)
local parked = current.model
assert(tonumber(parked:GetAttribute("RosterIndex")) == 1, "Heatblast is not registered in slot 1")

-- All validation and scaling take place before any of these moves. Roll back
-- earlier moves if Studio blocks a later change, e.g. a locked imported Model.
local function moveAll(moves)
	local previous = {}
	local ok, reason = pcall(function()
		for _, move in moves do
			local object, destination = move[1], move[2]
			local from = object.Parent
			object.Parent = destination
			table.insert(previous, {object, from})
		end
	end)
	if not ok then
		for i = #previous, 1, -1 do
			previous[i][1].Parent = previous[i][2]
		end
		error(reason)
	end
end

if MODE == "restore" then
	assert(backup and parked:GetAttribute("HeatblastRemodel") == true, "No installed remodel to restore")
	local original = measure(backup.Original).model
	local source = backup.Import:GetChildren()
	local destination = backup.ImportParent.Value
	assert(#source == 1 and source[1]:IsA("Model"), "Expected one saved raw import")
	assert(destination and (destination == workspace or destination:IsDescendantOf(workspace)),
		"Original import parent no longer in Workspace")
	assert(original:GetAttribute("HeatblastRemodel") ~= true and tonumber(original:GetAttribute("RosterIndex")) == 1,
		"Unexpected original template")
	local archive = "HeatblastRetiredRemodel"
	local version = 1
	while storage:FindFirstChild(archive) do
		version += 1
		archive = "HeatblastRetiredRemodel" .. version
	end
	moveAll({{parked, backup}, {original, roster}, {source[1], destination}})
	backup.Name = archive
	return "Restored original Heatblast and raw import. Retired template in ServerStorage." .. archive
end

assert(not backup and parked:GetAttribute("HeatblastRemodel") ~= true,
	"Heatblast already replaced or backup exists. Inspect ServerStorage." .. backupName)
local selected = game:GetService("Selection"):Get()
if #selected == 0 then
	for _, object in workspace:GetChildren() do
		if object.Name == "Heatblast_Remodel" then table.insert(selected, object) end
	end
end
assert(#selected == 1 and selected[1]:IsA("Model") and selected[1]:IsDescendantOf(workspace),
	"Select exactly one imported Model in Workspace")
local source = selected[1]
local imported
for _, item in source:GetDescendants() do
	assert(not item:IsA("LuaSourceContainer"), "Expected a GLB without scripts")
	if item:IsA("MeshPart") then
		assert(not imported, "Expected a single skinned MeshPart. Select just the Heatblast import")
		imported = item
	elseif item:IsA("BasePart") then
		assert(item.Transparency == 1, "Unexpected extra geometry in import")
	end
end
assert(imported and imported.Archivable and imported.Transparency < 1, "No visible, cloneable MeshPart")

-- Rebuild only the container. This collapses nested importer wrappers, keeps
-- the new skin and material together and discards display pivots and old UV maps.
local staging = Instance.new("Folder")
local model = Instance.new("Model")
model.Name = "Heatblast"
model.Parent = staging
local part = imported:Clone()
part.Name = "Heatblast_Remodel"
part.PivotOffset = CFrame.identity
part.Anchored = true
part.CanCollide, part.CanQuery, part.CanTouch = false, false, false
part.Parent = model
model.PrimaryPart = part
model:SetAttribute("RosterIndex", 1)
model:SetAttribute("HeatblastRemodel", true)
local height = parked:GetAttribute("TargetHeightStuds") or current.size.Y
assert(type(height) == "number" and height > 0 and height < math.huge, "Invalid original height")
model:SetAttribute("TargetHeightStuds", height)
for _, attr in {"HoverStuds", "HoverClearance", "HoverClearanceStuds", "RevealSoundId"} do
	model:SetAttribute(attr, parked:GetAttribute(attr))
end

local names = fresh(game:GetService("ReplicatedStorage").HeatblastClips).names
assert(#names == 28, "Unexpected HeatblastClips version")
local bones = {}
for _, item in part:GetDescendants() do
	if item:IsA("Bone") then
		assert(not bones[item.Name], "Duplicate bone " .. item.Name)
		bones[item.Name] = item
		item.Transform = CFrame.identity
	end
end
local missing = {}
for _, name in names do
	if not bones[name] or model:FindFirstChild(name, true) ~= bones[name] then
		table.insert(missing, name)
	end
end
assert(#missing == 0, "Missing or shadowed bones. Preserve .L and .R in the importer. " .. table.concat(missing, ", "))
assert(bones.Pelvis:IsDescendantOf(bones.Root) and bones.Head:IsDescendantOf(bones.Chest),
	"Broken Heatblast bone hierarchy")

-- At identity player feet, RosterVisual's own offset aligns anatomical right
-- with +X and the face with -Z. Y stays upright even if the imported yaw differs.
local scaled = fresh(visual).atHeight(measure(staging), height)
model:ScaleTo(scaled.scale)
model:PivotTo(scaled.offset)
local result = measure(staging)
local up = bones.Pelvis.WorldPosition - bones.Root.WorldPosition
local right = bones["UpperArm.R"].WorldPosition - bones["UpperArm.L"].WorldPosition
local face = bones.Head.WorldPosition - bones.Neck.WorldPosition
assert(up.Unit.Y > .999 and right.Unit.X > .99 and face.Z < 0,
	"Check import axes. Expected upright Y and the face toward -Z after alignment")
assert(math.abs(result.size.Y - height) < .001, "Scaled height does not match slot 1")
local appearance = part:FindFirstChildOfClass("SurfaceAppearance")
-- The first Cloud package referenced a missing internal image (#3).
-- Only patch the known XenoShift mesh. Other UV layouts need their own maps.
if part.MeshId == "rbxassetid://118165540766732" then
	assert(bones.FX_Crown and bones.FX_Crown:IsDescendantOf(bones.Head), "Missing weighted flame joint")
	assert(appearance and appearance.ColorMap == "rbxassetid://111713701766133", "Unexpected Heatblast color map")
	appearance.EmissiveMaskContent = Content.fromUri("rbxassetid://130329584314413")
	-- The upper chest inlay faces inward on this import.
	part.DoubleSided = true
	appearance.EmissiveTint = Color3.fromRGB(255, 104, 66)
	appearance.EmissiveStrength = .91
end
assert((appearance and appearance.ColorMap ~= "") or part.TextureID ~= "", "Missing Heatblast color texture")
print(string.format("Heatblast 28/28 bones, FX_Crown %s, height %.3f, mesh %s, color %s",
	bones.FX_Crown and "present" or "optional / absent", result.size.Y, part.MeshId,
	appearance and appearance.ColorMap or part.TextureID))
if MODE == "check" then
	staging:Destroy()
	return "Import passed. No changes made."
end

backup = Instance.new("Folder")
backup.Name = backupName
local original, raw = Instance.new("Folder"), Instance.new("Folder")
original.Name, original.Parent = "Original", backup
raw.Name, raw.Parent = "Import", backup
local parent = Instance.new("ObjectValue")
parent.Name, parent.Value, parent.Parent = "ImportParent", source.Parent, backup
moveAll({{parked, original}, {source, raw}, {backup, storage}, {model, roster}})
staging:Destroy()
return "Installed Heatblast. Original and raw import in ServerStorage." .. backupName
