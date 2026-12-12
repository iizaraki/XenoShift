-- Run at night on the Play client after the initial stream settles.
local cam = workspace.CurrentCamera
local function signature()
	local visible = {}
	local total = 0
	for _,pane in workspace["Local night windows"]:GetDescendants() do
		if not pane:IsA("BasePart") then continue end
		total+=1
		if (cam.CFrame.Position-pane.Position):Dot(-pane.CFrame.LookVector) >= 0 then
			local pos=pane.Position
			local size=pane.Size
			table.insert(visible,string.format("%.3f,%.3f,%.3f,%.3f,%.3f,%s",pos.X,pos.Y,pos.Z,size.X,size.Y,pane.Color:ToHex()))
		end
	end
	table.sort(visible)
	local hash=0
	for _,line in visible do
		for k=1,#line do hash=(hash*131+string.byte(line,k))%2147483647 end
	end
	return {#visible,hash,total}
end
local original=cam.CFrame
local focus=cam.Focus
local originalType=cam.CameraType
cam.CameraType=Enum.CameraType.Scriptable
local res={}
for _,p in {Vector3.new(101,59,18), Vector3.new(342,252,285), Vector3.new(61,7,53),Vector3.new(318,30,-58),Vector3.new(284,22,0),Vector3.new(101,59,18)} do
	cam.CFrame=CFrame.lookAt(p,Vector3.new(332,53,-5))
	task.wait(.18)
	table.insert(res,signature())
end
cam.CFrame,cam.Focus,cam.CameraType=original,focus,originalType
return res
