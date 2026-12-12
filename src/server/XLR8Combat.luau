-- Server only. MoveCooldowns and XLR8Actions admit casts. No client target,
-- damage, contact, origin or destination is accepted here.
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local Collection = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local Paths = require(Replicated.XLR8Paths)
local ragdoll = require(script.Parent:WaitForChild("FinisherRagdoll"))
local Meter = require(script.Parent.HudCharge)
local FX = Instance.new("RemoteEvent")
FX.Name = "XLR8Effects"
FX.Parent = Replicated

local Combat = {}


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
local heatContacts = {6/24, 8/24, 9/24}
local active = {}
local flat = Vector3.new(1, 0, 1)

local function valid(p, c, form)
	return p.Character == c and c:IsDescendantOf(workspace) and c:FindFirstChild("AlienBody")
		and p:GetAttribute("ActiveAlien") == (form or "XLR8") and c:FindFirstChild("HumanoidRootPart")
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
		local guard = npc:GetAttribute("Blocking") == true and s.slot < 3
		local raw = Paths.damage(s.damage, guard, s.slot)
		local lost = Meter.applyDamage(s.player, contact.h, raw, s.ultimate)
		if lost > 0 or guard then
			FX:FireAllClients("Hit", root, root.Position, lost, guard)
			if s.slot == 0 then
				s.finishedHit = true
				if lost > 0 and not guard then return npc, root end
				return
			end
		end
		if lost > 0 and s.slot == 2 and not guard and contact.h.Health > 0 then
			if npc:GetAttribute("ControlImmune") or npc:GetAttribute("Boss") then
				if not s.staggered[npc] then
					s.staggered[npc] = true
					npc:SetAttribute("Stagger", (npc:GetAttribute("Stagger") or 0) + 1)
				end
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

-- Resolve displacement only for the victim of the existing punch sweep.
-- No second query for targets and no extra damage or charge on a finisher.
local function knockback(character, npc, root, stillValid)
	local function movable()
		return stillValid() and root:IsDescendantOf(workspace) and target(root) == npc
			and not npc:GetAttribute("Boss") and not npc:GetAttribute("ControlImmune")
			and not npc:GetAttribute("Blocking") and not npc:GetAttribute("Ragdolled")
	end
	if not movable() or (root.Anchored and not npc:GetAttribute("PracticeTarget")) then return end
	local origin = root.Position
	local away = (origin - character.HumanoidRootPart.Position) * flat
	if away.Magnitude < .01 then return end
	local direction = away.Unit
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character, npc}
	params.RespectCanCollide = true
	params.IgnoreWater = true
	local size = root.Size:Max(Vector3.new(2, 3, 1.5))
	local function blocked(distance)
		return workspace:Blockcast(root.CFrame, size, direction * (distance + .12), params)
	end
	local distance = 2
	if blocked(distance) then return end
	-- A shove may neither carry the target over an edge nor climb a step.
	local floorY
	local humanoid = npc:FindFirstChildOfClass("Humanoid")
	local depth = humanoid.HipHeight + size.Y/2 + 1
	if humanoid.RigType == Enum.HumanoidRigType.R6 then depth += 2 end
	for i = 0, distance do
		local floor = workspace:Raycast(origin + direction*i, -Vector3.yAxis*depth, params)
		if not floor or floor.Normal.Y < .7 then return end
		floorY = floorY or floor.Position.Y
		if math.abs(floor.Position.Y - floorY) > .4 then return end
	end
	if not root.Anchored then
		local speed = math.clamp(11 - root.AssemblyLinearVelocity:Dot(direction), 0, 11)
		if root.AssemblyMass < math.huge then
			root:ApplyImpulse(direction * speed * root.AssemblyMass)
			ragdoll(npc, root, direction)
		end
		return
	end

	-- Practice rigs are anchored. Ease out over 0.2 s and yield to any
	-- competing displacement, target reset, guard or form change.
	local elapsed, last = 0, origin
	while elapsed < .2 do
		elapsed = math.min(.2, elapsed + Run.Heartbeat:Wait())
		if not movable() or not root.Anchored or (root.Position - last).Magnitude > .05 then return end
		local point = origin + direction * distance * (1 - (1 - elapsed/.2)^2)
		local delta = point - root.Position
		if blocked(delta.Magnitude) then return end
		npc:PivotTo(npc:GetPivot() + delta)
		last = point
	end
	ragdoll(npc, root, direction)
end

function Combat.punch(player, variant, onHit)
	local c = player.Character
	local form = player:GetAttribute("ActiveAlien")
	if form ~= "Heatblast" and form ~= "XLR8" then return end
	if not c or not valid(player, c, form) then return end
	local body = c.AlienBody
	local function stillValid()
		return valid(player, c, form) and c.AlienBody == body
	end
	local ultimate = player:GetAttribute("UltimateActive") == true
	if form == "XLR8" then FX:FireAllClients("Punch", c.HumanoidRootPart, variant) end
	local timing = form == "Heatblast" and heatContacts or contacts
	task.delay(timing[variant], function()
		if not stillValid() then return end
		local cf = c.HumanoidRootPart.CFrame
		local overlap, ray = filters(c)
		local s = {player=player, slot=0, ultimate=ultimate, damage=punches[variant] * (ultimate and 1.5 or 1), frame=cf,
			hit={}, count=0, overlap=overlap, ray=ray}
		local npc, root = sweep(s, cf.Position, cf.Position + cf.LookVector * 3.5, 2.4, cf.Position)
		if npc and onHit() then knockback(c, npc, root, stillValid) end
	end)
end

local function finish(s)
	if active[s.player] ~= s then return end
	active[s.player] = nil
	-- A blocked route ends the movement and animation together. Leave the
	-- spent slot cooling down, but release the other actions after braking.
	if s.slot > 0 and s.player:GetAttribute("ActionEndsAt") == s.ends
		and workspace:GetServerTimeNow() < s.ends-.15 then
		s.player:SetAttribute("ActionEndsAt", workspace:GetServerTimeNow()+.15)
		s.player:SetAttribute("XLR8Action", nil)
	end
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

-- Aim assist only sets the route. Targets still have to intersect the sweep.
local function acquire(frame, overlap, ray, range)
	local best, score
	for _, part in workspace:GetPartBoundsInRadius(frame.Position, range, overlap) do
		local _, _, root = target(part)
		if not root then continue end
		local delta = root.Position - frame.Position
		local offset = delta * flat
		local distance = offset.Magnitude
		if distance < .1 or distance > range or math.abs(delta.Y) > 4.5 then continue end
		local alignment = frame.LookVector:Dot(offset.Unit)
		if alignment < .65 then continue end
		local weight = distance + (1-alignment)*20
		if (not score or weight < score) and clear(frame.Position, root.Position, ray) then
			best, score = root, weight
		end
	end
	return best
end

local function resolveContacts(s, dt, age)
	local pos = s.root.Position
	-- Compare against the last commanded travel, including low-FPS launches.
	if (pos - s.last).Magnitude > math.max(18, (s.travel or 0)+6)
		or math.abs(pos.Y - s.frame.Y) > 5 then return false end
	local slot = s.slot
	if slot == -1 then s.last = pos return true end
	local pass, phase, u = Paths.phase(slot, age, s.ultimate)
	if pass ~= s.pass then
		s.pass, s.count = pass, 0
		table.clear(s.hit)
	end
	-- Snapshot the form. Expiry mid-cast must not rewind the lap number.
	s.damage = Paths.hitDamage(slot, pass, s.ultimate)
	local radius = Paths.radius[slot] + (s.ultimate and 1.5 or 0)
	if slot == 2 then
		local center = s.frame:PointToWorldSpace(Vector3.new(0,0,-6))
		if age > .09 and clear(pos, center, s.ray) then
			sweep(s, center, center, Paths.vortexRadius(u, s.range) + radius, center)
			pull(s, center, dt)
		end
	elseif age >= Paths.windows[slot][1] and (slot ~= 1 or phase > .16 and phase < .86) then
		sweep(s, s.last, pos, radius)
	end
	s.last = pos
	return true
end

-- Turn back to the target between passes, but never teleport or chase a
-- target around a corner. Limit tracking to a small shift of the original mark.
local function track(s, dt)
	if not s.mark or not s.mark.Parent or not target(s.mark) then return end
	local desired = (s.mark.Position - s.center) * flat
	if desired.Magnitude > 10 or not clear(s.root.Position, s.mark.Position, s.ray) then return end
	local delta = desired - s.shift
	if delta.Magnitude > .01 then s.shift += delta.Unit * math.min(dt * 14, delta.Magnitude) end
end

local function step(s, dt, now)
	local root, c = s.root, s.character
	if not valid(s.player,c) or c.AlienBody ~= s.body or root.Anchored
		or not root.Parent or not s.velocity.Parent then return finish(s) end
	local age = now - s.started
	local horizon = math.min(dt, .05)
	if not resolveContacts(s, horizon, age) or now >= s.ends then return finish(s) end
	track(s, horizon)
	local a, b = Paths.offset(s.slot, age + horizon, s.range, s.ultimate)
	local point = s.frame:PointToWorldSpace(Vector3.new(a,0,b)) + s.shift
	local straighten = s.ends - now < (s.slot == 1 and .09 or .135)
	if straighten then s.turn.CFrame = s.frame.Rotation end
	local displacement = (point - root.Position) * flat
	local distance = displacement.Magnitude
	if distance < 0.05 then
		s.travel = 0
		s.velocity.PlaneVelocity = Vector2.zero
		return
	end
	local heading = displacement.Unit
	local travel = math.min(distance, (s.slot == -1 and 720 or Paths.driveLimit) * horizon)
	s.travel = travel
	local barrier = workspace:Blockcast(CFrame.new(root.Position), Vector3.new(2.4,3.8,2.4),
		heading * (travel + 0.35), s.ray)
	local nextPos = root.Position + heading * travel
	local ground = workspace:Raycast(nextPos, Vector3.new(0,-7,0), s.ray)
	if barrier or not ground or ground.Normal.Y < 0.5 then
		return finish(s)
	end
	local v = heading * travel / dt
	s.velocity.PlaneVelocity = Vector2.new(v.X, v.Z)
	if not straighten and distance > 0.2 then s.turn.CFrame = CFrame.lookAt(Vector3.zero, heading) end
end

Run.PreSimulation:Connect(function(dt)
	if not next(active) or dt <= 0 then return end
	local now = workspace:GetServerTimeNow()
	for _, s in active do
		local ok, reason = pcall(step, s, dt, now)
		if not ok then finish(s) warn("XLR8 movement stopped", reason) end
	end
end)
Players.PlayerRemoving:Connect(function(p) if active[p] then finish(active[p]) end end)

-- Sample the space around the eye once, rather than stopping at the
-- outermost lap beside a lantern. Per-step checks still guard the route.
local function orbitLimit(frame, ray)
	local eye = CFrame.new(frame.Position + frame.LookVector * 6)
	local limit = 20
	for i=0,23 do
		local a = i * math.pi/12
		local direction = Vector3.new(math.cos(a),0,math.sin(a))
		local hit = workspace:Blockcast(eye,Vector3.new(3.3,3.8,3.3),direction*(limit+1),ray)
		if hit then limit = math.max(7, math.min(limit, hit.Distance-.7)) end
	end
	return limit
end

function Combat.start(p, slot, started, ends)
	local c = p.Character
	if not c or not valid(p, c) then return end
	if active[p] then finish(active[p]) end
	local root = c.HumanoidRootPart
	if not Combat.canStart(c) then return end
	local overlap, ray = filters(c)
	local forward = root.CFrame.LookVector * flat
	if forward.Magnitude < 0.01 then return end
	local frame = CFrame.lookAt(root.Position, root.Position + forward.Unit)
	local ultimate = p:GetAttribute("UltimateActive") == true
	local range, mark = slot == 2 and orbitLimit(frame, ray) or 17, nil
	if slot == 1 then
		mark = acquire(frame, overlap, ray, ultimate and 38 or 28)
		if mark then
			local aim = (mark.Position-root.Position) * flat
			frame = CFrame.lookAt(root.Position, root.Position+aim)
			range = aim.Magnitude
		end
	end
	root:SetNetworkOwner(nil)
	root.AssemblyLinearVelocity = Vector3.yAxis * root.AssemblyLinearVelocity.Y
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
	drive.MaxForce = root.AssemblyMass * 26000
	drive.Parent = root
	local turn = Instance.new("AlignOrientation")
	turn.Mode = Enum.OrientationAlignmentMode.OneAttachment
	turn.Attachment0 = att
	turn.CFrame = frame.Rotation
	turn.Responsiveness = 145
	turn.MaxTorque, turn.MaxAngularVelocity = 1e6, 72
	turn.Parent = root
	active[p] = {player=p, character=c, body=c.AlienBody, humanoid=c.Humanoid, root=root,
		rotate=c.Humanoid.AutoRotate, frame=frame, velocity=drive, attachment=att, turn=turn,
		last=root.Position, slot=slot, ultimate=ultimate, started=started, ends=ends,
		overlap=overlap, ray=ray, count=0, hit={}, pull={}, staggered={},
		mark=mark, center=frame.Position+frame.LookVector*range, shift=Vector3.zero, range=range}
	c.Humanoid.AutoRotate = false
	FX:FireAllClients("Cast", root, slot, frame, started, ends, ultimate, range)
end

return Combat
