-- Run from the Server command bar in Play after the city loads.
local city = assert(workspace:FindFirstChild("XenoShiftCity"))
local paths = game:GetService("PathfindingService")
local lengths = {}
local count = 0
local v = Vector3.new

local function walk(name, a, b)
	local path = paths:CreatePath({
		AgentRadius = 2,
		AgentHeight = 5,
		AgentCanJump = false,
		WaypointSpacing = 8,
	})
	path:ComputeAsync(a,b)
	assert(path.Status == Enum.PathStatus.Success, name .. " failed: " .. path.Status.Name)
	local points = path:GetWaypoints()
	local length = 0
	for i=2,#points do
		length += (points[i].Position - points[i-1].Position).Magnitude
	end
	lengths[name] = math.round(length)
	count += 1
	path:Destroy()
end

local spawn = v(0,4,0)
local lobby = city:FindFirstChild("Lobby floor",true).Position
walk("Bank", spawn, lobby+v(0,3,-4))
walk("Civic crossing", v(114,3,113), v(188,3,113))
walk("Commons gate", spawn, v(0,4,114))
walk("North Park", v(-280,4,-1531.5), v(280,4,-1531.5))
walk("Times Square", spawn, v(278,4,0))
walk("Theater promenade", v(278,4,0), v(522,4,0))
walk("Red steps", v(277,4,-49), v(277,15,-91))
walk("North to south", v(310,4,-113), v(310,4,113))
for _,model in city["Waterfront and foundations"]:GetChildren() do
	local z = model:GetAttribute("JunctionZ")
	if z then
		walk(model.Name, v(model:GetAttribute("JunctionA_X"),4,z), v(model:GetAttribute("JunctionB_X"),4,z))
	end
end
for _,block in city["City blocks"]:GetChildren() do
	local bridge = block:FindFirstChild("Footbridge",true)
	if bridge then
		local p = bridge.Position
		walk(block.Name, p+v(-44,2,0), p+v(44,2,0))
	end
end
assert(count == 14,"Missing bridge or walking route")
return lengths
