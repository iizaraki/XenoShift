-- Server only. MoveCooldowns and XLR8Actions admit casts. No client target,
-- damage, contact, origin or destination is accepted here.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Collection = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local Paths = require(Replicated.XLR8Paths)
local Meter = require(script.Parent.HudCharge)
local FX = Instance.new("RemoteEvent")
FX.Name = "XLR8Effects"
FX.Parent = Replicated

local Combat = {}
local damage = {0, 18, 12, 32, 24}

-- Both the admission handler and the movement controller use this check.
function Combat.canStart(c)
	local root = c:FindFirstChild("HumanoidRootPart")
	local humanoid = c:FindFirstChildOfClass("Humanoid")
	if not root or root.Anchored or not root:CanSetNetworkOwnership()
		or not humanoid or humanoid.Sit or humanoid.Health <= 0 or not c:FindFirstChild("AlienBody") then return false end
	local floor = RaycastParams.new()
	floor.FilterType = Enum.RaycastFilterType.Exclude
	floor.FilterDescendantsInstances = {c}
	floor.RespectCanCollide = true
	local reach = humanoid.HipHeight + root.Size.Y / 2 + 1.3
	if humanoid.RigType == Enum.HumanoidRigType.R6 then reach += 2 end
	local ground = workspace:Raycast(root.Position, Vector3.new(0,-reach,0), floor)
	return ground ~= nil and ground.Normal.Y >= 0.5
end
local punches = {7, 8, 10}
local contacts = {7/60, 9/60, 11/60}
local active = {}
local flat = Vector3.new(1, 0, 1)

local function valid(p, c)
	return p.Character == c and c:IsDescendantOf(workspace) and c:FindFirstChild("AlienBody")
		and p:GetAttribute("ActiveAlien") == "XLR8" and c:FindFirstChild("HumanoidRootPart")
		and c:FindFirstChildOfClass("Humanoid") and c.Humanoid.Health > 0 and not c.Humanoid.Sit
end

local function filters(c)
	local enemies = Collection:GetTagged("XenoEnemy")
	local overlap = OverlapParams.new()
	overlap.FilterType = Enum.RaycastFilterType.Include
	overlap.FilterDescendantsInstances = enemies
	overlap.MaxParts = 128
	local ray = RaycastParams.new()
	ray.FilterType = Enum.RaycastFilterType.Exclude
	table.insert(enemies, c)
	ray.FilterDescendantsInstances = enemies
	ray.RespectCanCollide = true
	ray.IgnoreWater = true
	return overlap, ray
end

local function target(part)
	local npc = part:FindFirstAncestorOfClass("Model")
	if not npc or not npc:HasTag("XenoEnemy") or Players:GetPlayerFromCharacter(npc)
		or npc:GetAttribute("Friendly") or npc:GetAttribute("Invulnerable")
		or npc:GetAttribute("Shielded") or npc:FindFirstChildOfClass("ForceField") then return end
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	local root = npc:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return npc, humanoid, root
	end
end

local function clear(from, to, ray)
	return not workspace:Raycast(from, to - from, ray)
end

-- Test the full segment between simulation samples to avoid skipping a
-- narrow target on a fast pass. Sort contacts by progress down the lane.
local function sweep(s, from, to, radius, hitCenter)
	if s.finishedHit then return end
	local segment = to - from
	local center = (from + to) * 0.5
	local found, hits = {}, {}
	for _, part in workspace:GetPartBoundsInRadius(center, radius + segment.Magnitude/2, s.overlap) do
		local npc, humanoid, root = target(part)
		if not npc or found[npc] or s.hit[npc] then continue end
		found[npc] = true
		local u = math.clamp((root.Position - from):Dot(segment) / math.max(0.001, segment:Dot(segment)), 0, 1)
		local closest = from + segment * u
		local delta = root.Position - closest
		if math.abs(delta.Y) > 4.5 or (delta * flat).Magnitude > radius then continue end
		if s.slot == 0 and (root.Position - from):Dot(s.frame.LookVector) < 0 then continue end
		if not clear(hitCenter or closest, root.Position, s.ray) then continue end
		table.insert(hits, {npc = npc, h = humanoid, root = root, order = u + delta.Magnitude * 0.001})
	end
	table.sort(hits, function(a, b) return a.order < b.order end)
	for _, contact in hits do
		if s.count >= 8 then break end
		local npc, root = contact.npc, contact.root
		s.hit[npc] = true
		s.count += 1
		local guard = npc:GetAttribute("Blocking") == true and s.slot < 4
		local raw = Paths.damage(s.damage, guard, s.slot)
		local lost = Meter.applyDamage(s.player, contact.h, raw)
		if lost > 0 or guard then
			FX:FireAllClients("Hit", root, root.Position, lost, guard)
			if s.slot == 0 or s.slot == 2 then s.finishedHit = true return end
		end
		if lost > 0 and s.slot == 3 and not guard and contact.h.Health > 0 then
			if npc:GetAttribute("ControlImmune") or npc:GetAttribute("Boss") then
				npc:SetAttribute("Stagger", (npc:GetAttribute("Stagger") or 0) + 1)
			else
				s.pull[root] = npc
			end
		end
	end
end

local function pull(s, center, dt)
	for root, npc in s.pull do
		if not root.Parent or not target(root) or npc:GetAttribute("Blocking")
			or not clear(root.Position, center, s.ray) then
			s.pull[root] = nil
			continue
		end
		local d = (center - root.Position) * flat
		if d.Magnitude < 0.8 then continue end
		local v = d.Unit * math.min(23, (d.Magnitude - 0.6) * 6)
		if root.Anchored and npc:GetAttribute("PracticeTarget") then
			npc:PivotTo(npc:GetPivot() + v * dt)
		elseif not root.Anchored then
			local correction = v - root.AssemblyLinearVelocity * flat
			root:ApplyImpulse(correction * root.AssemblyMass * math.min(1, 10 * dt))
		end
	end
end

function Combat.punch(player, variant)
	local c = player.Character
	if not c or not valid(player, c) then return end
	local body = c.AlienBody
	FX:FireAllClients("Punch", c.HumanoidRootPart, variant)
	task.delay(contacts[variant], function()
		if not valid(player, c) or c.AlienBody ~= body then return end
		local cf = c.HumanoidRootPart.CFrame
		local overlap, ray = filters(c)
		local s = {player=player, slot=0, damage=punches[variant], frame=cf,
			hit={}, count=0, overlap=overlap, ray=ray}
		sweep(s, cf.Position, cf.Position + cf.LookVector * 3.5, 2.4, cf.Position)
	end)
end

local function finish(s)
	if active[s.player] ~= s then return end
	active[s.player] = nil
	s.velocity:Destroy()
	s.turn:Destroy()
	s.attachment:Destroy()
	if s.humanoid.Parent then s.humanoid.AutoRotate = s.rotate end
	local root = s.root
	if root:IsDescendantOf(workspace) and not root.Anchored then
		root.AssemblyLinearVelocity = Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
		root.AssemblyAngularVelocity = Vector3.zero
		-- Let the final zero-velocity frame replicate before handing control back.
		task.delay(.055, function()
			if not active[s.player] and root:IsDescendantOf(workspace) and root:CanSetNetworkOwnership() then
				root:SetNetworkOwnershipAuto()
			end
		end)
	end
	FX:FireAllClients("End", root, s.started)
end

local function resolveContacts(s, dt, age)
	local pos = s.root.Position
	if (pos - s.last).Magnitude > 18 or math.abs(pos.Y - s.frame.Y) > 5 then return false end
	if s.slot == 3 then
		local center = s.frame:PointToWorldSpace(Vector3.new(0,0,-7))
		if age > 0.09 and clear(pos, center, s.ray) then
			sweep(s, center, center, Paths.radius[3], center)
			pull(s, center, dt)
		end
	elseif s.slot ~= 1 and age >= Paths.windows[s.slot][1] then
		sweep(s, s.last, pos, Paths.radius[s.slot])
	end
	s.last = pos
	return true
end

local function step(s, dt, now)
	local root, c = s.root, s.character
	if not valid(s.player,c) or c.AlienBody ~= s.body or root.Anchored
		or not root.Parent or not s.velocity.Parent then return finish(s) end
	local age = now - s.started
	if not resolveContacts(s, dt, age) or now >= s.ends then return finish(s) end
	local a, b = Paths.offset(s.slot, age + dt)
	local point = s.frame:PointToWorldSpace(Vector3.new(a,0,b))
	local displacement = (point - root.Position) * flat
	local distance = displacement.Magnitude
	if distance < 0.05 then
		s.velocity.PlaneVelocity = Vector2.zero
		return
	end
	local heading = displacement.Unit
	local travel = math.min(distance, 120 * dt)
	local barrier = workspace:Blockcast(CFrame.new(root.Position), Vector3.new(2.4,3.8,2.4),
		heading * (travel + 0.35), s.ray)
	local nextPos = root.Position + heading * travel
	local ground = workspace:Raycast(nextPos, Vector3.new(0,-7,0), s.ray)
	if barrier or not ground or ground.Normal.Y < 0.5 then
		return finish(s)
	end
	local v = heading * travel / dt
	s.velocity.PlaneVelocity = Vector2.new(v.X, v.Z)
	if distance > 0.2 then s.turn.CFrame = CFrame.lookAt(Vector3.zero, heading) end
end

Run.PreSimulation:Connect(function(dt)
	if not next(active) or dt <= 0 then return end
	local now = workspace:GetServerTimeNow()
	for _, s in active do
		local ok, reason = pcall(step, s, math.min(dt, 0.05), now)
		if not ok then finish(s) warn("XLR8 movement stopped", reason) end
	end
end)
Players.PlayerRemoving:Connect(function(p) if active[p] then finish(active[p]) end end)

function Combat.start(p, slot, started, ends, direction)
	local c = p.Character
	if not c or not valid(p, c) then return end
	if active[p] then finish(active[p]) end
	local root = c.HumanoidRootPart
	if not Combat.canStart(c) then return end
	local overlap, ray = filters(c)
	local forward = root.CFrame.LookVector * flat
	if slot == 1 and typeof(direction) == "Vector3" then
		local input = direction * flat
		if input.Magnitude >= 0.1 and input.Magnitude <= 1.01 then forward = input end
	end
	if forward.Magnitude < 0.01 then return end
	local frame = CFrame.lookAt(root.Position, root.Position + forward.Unit)
	root:SetNetworkOwner(nil)
	local att = Instance.new("Attachment")
	att.Name = "XLR8Drive"
	att.Parent = root
	local drive = Instance.new("LinearVelocity")
	drive.Attachment0 = att
	drive.RelativeTo = Enum.ActuatorRelativeTo.World
	drive.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	drive.PrimaryTangentAxis = Vector3.xAxis
	drive.SecondaryTangentAxis = Vector3.zAxis
	drive.PlaneVelocity = Vector2.zero
	drive.ForceLimitsEnabled = true
	drive.MaxForce = root.AssemblyMass * 7500
	drive.Parent = root
	local turn = Instance.new("AlignOrientation")
	turn.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turn.Attachment0 = att
	turn.CFrame = frame.Rotation
	turn.Responsiveness = 70
	turn.MaxTorque, turn.MaxAngularVelocity = 1e6, 32
	turn.Parent = root
	active[p] = {player=p, character=c, body=c.AlienBody, humanoid=c.Humanoid, root=root,
		rotate=c.Humanoid.AutoRotate, frame=frame, velocity=drive, attachment=att, turn=turn,
		last=root.Position, slot=slot, damage=damage[slot], started=started, ends=ends,
		overlap=overlap, ray=ray, count=0, hit={}, pull={}}
	c.Humanoid.AutoRotate = false
	FX:FireAllClients("Cast", root, slot, frame, started, ends)
end

return Combat
