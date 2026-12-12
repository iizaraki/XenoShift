-- A single server-owned recovery per target. Never unanchor a display rig.
local Run = game:GetService("RunService")
local duration = 0.5

-- The lane uses anchored shapes with no joints. Keep the query root at
-- the landing point and articulate the decoration relative to that root.
local function tumble(npc, root, away)
	local offsets = {}
	for _, part in npc:GetChildren() do
		if part:IsA("BasePart") and part ~= root then
			offsets[part] = root.CFrame:ToObjectSpace(part.CFrame)
		end
	end
	local axis = Vector3.yAxis:Cross(root.CFrame:VectorToObjectSpace(away))
	local elapsed = 0
	while elapsed < duration and npc.Parent and root.Parent == npc do
		elapsed += Run.Heartbeat:Wait()
		local u = math.clamp(elapsed / duration, 0, 1)
		local a = math.min(u / .43, (1-u) / .4, 1)
		local fall = a*a*(3-2*a)
		local body = root.CFrame * CFrame.new(0, -1.85*fall, 0) * CFrame.fromAxisAngle(axis, 1.38*fall)
		for part, offset in offsets do
			if part.Parent ~= npc then continue end
			local localPose = offset
			local sign = math.sign(offset.X)
			local arm = part.Name == "Arm" or part.Name == "Shoulder"
			if arm or part.Name == "Leg" or part.Name == "Boot" then
				local joint = arm and CFrame.new(sign*1.56,.68,0) or CFrame.new(sign*.61,-1,0)
				local spread = arm and .95 or .29
				local swing = CFrame.Angles(0,0,sign*spread*fall) * CFrame.fromAxisAngle(axis, -.32*fall)
				localPose = joint * swing * joint:Inverse() * offset
			end
			part.CFrame = body * localPose
		end
	end
end

local function collapse(npc, root, h)
	local rotate, stand, neck = h.AutoRotate, h.PlatformStand, h.RequiresNeck
	local temporary, joints = {}, {}
	local function make(class, parent)
		local obj = Instance.new(class)
		table.insert(temporary, obj)
		obj.Name = "FinisherJoint"
		obj.Parent = parent
		return obj
	end
	for _, joint in npc:GetDescendants() do
		if not joint:IsA("Motor6D") or not joint.Enabled then continue end
		local a, b = joint.Part0, joint.Part1
		if not a or not b or a == root or b == root or a.Anchored or b.Anchored
			or a.Parent ~= npc or b.Parent ~= npc then continue end
		local p0, p1 = make("Attachment", a), make("Attachment", b)
		p0.CFrame, p1.CFrame = joint.C0, joint.C1
		local socket = make("BallSocketConstraint", a)
		socket.LimitsEnabled, socket.TwistLimitsEnabled = true, true
		socket.UpperAngle = joint.Name == "Neck" and 30 or 60
		socket.TwistLowerAngle, socket.TwistUpperAngle = -35, 35
		socket.Attachment0, socket.Attachment1 = p0, p1
		local ignore = make("NoCollisionConstraint", a)
		ignore.Part0, ignore.Part1 = a, b
		table.insert(joints, joint)
	end
	h.RequiresNeck, h.AutoRotate, h.PlatformStand = false, false, true
	for _, joint in joints do joint.Enabled = false end
	task.wait(duration)
	for _, joint in joints do
		if joint.Parent then joint.Enabled = true end
	end
	for _, obj in temporary do obj:Destroy() end
	if h.Parent == npc then
		h.RequiresNeck, h.AutoRotate, h.PlatformStand = neck, rotate, stand
		if not stand and h.Health > 0 then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
	end
end

return function(npc, root, away)
	local h = npc:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 or npc:GetAttribute("Ragdolled") then return end
	if root.Anchored and not npc:GetAttribute("PracticeTarget") then return end
	npc:SetAttribute("Ragdolled", true)
	task.spawn(function()
		if root.Anchored then tumble(npc, root, away) else collapse(npc, root, h) end
		npc:SetAttribute("Ragdolled", nil)
	end)
end
