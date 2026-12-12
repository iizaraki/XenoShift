-- Client Play, at the main plaza with the night preview active.
local c=workspace.CurrentCamera
local rs=game:GetService("RunService")
local city=workspace["Local night windows"]
local original,focus,mode=c.CFrame,c.Focus,c.CameraType
c.CameraType=Enum.CameraType.Scriptable
local frames={}
local t=0
local start=Vector3.new(274,37,0)
c.Focus=CFrame.new(start)
local function sweep(t)
	local a=t*math.pi*.25
	local v=start+Vector3.new(170*math.cos(a),18*math.sin(2*a),183*math.sin(a))
	c.CFrame=CFrame.lookAt(v,start)
end
sweep(0)
task.wait(1)
rs.PreRender:Wait()
while t<8 do
	local dt=rs.PreRender:Wait()
	t+=dt
	table.insert(frames,dt*1000)
	sweep(t)
end
table.sort(frames)
c.CFrame,c.Focus,c.CameraType=original,focus,mode
return {average=t*1000/#frames,p95=frames[math.ceil(#frames*.95)],max=frames[#frames],n=#frames}
