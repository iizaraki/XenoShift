-- In Studio solo Play at X 278, Z 5. Wait 15 seconds for streaming before running
-- in the Client command bar. Results are in PlayerScripts.CityBench.Value.
-- In the Studio Play server first disable ServerScriptService.CityClock after it has
-- initialized. This prevents replicated sky changes from interrupting local samples.
-- Stop Play to discard all harness changes.
local stats = game:GetService("Stats")
local rs = game:GetService("RunService")
assert(rs:IsStudio() and rs:IsClient())
local root = game.Players.LocalPlayer.PlayerScripts
local camera = workspace.CurrentCamera
local lighting = game.Lighting
local oldEpoch = lighting:GetAttribute("CityDayEpoch")
local day = lighting:GetAttribute("CityDaySeconds")
local oldCamera = {camera.CameraType,camera.CFrame,camera.Focus}
local previous = root:FindFirstChild("CityBench")
if previous then previous:Destroy() end
local record = Instance.new("StringValue")
record.Name = "CityBench"
record.Parent = root
local v = Vector3.new
local scenes = {
	{"squareDusk",17.67,v(101,59,18),v(332,53,-5)},
	{"squareNight",20,v(101,59,18),v(332,53,-5)},
	{"gardenDay",12,v(61,7,53),v(-28,6,-60)},
	{"skylineDay",14,v(342,252,285),v(31,32,-135)},
}
local function round(value) return math.round(value*100)/100 end
local function run()
	local report = {}
	camera.CameraType = Enum.CameraType.Scriptable
	for _,scene in scenes do
		local name,hour,pos,target = table.unpack(scene)
		camera.CFrame = CFrame.lookAt(pos,target)
		camera.Focus = CFrame.new(target)
		lighting:SetAttribute("CityDayEpoch",workspace:GetServerTimeNow()-day*hour/24)
		task.wait(3)
		local tri = game:GetService("SceneAnalysisService"):GetTriangleCompositionAsync()
		local tris,draws = tri.Sizes.Triangles,tri.Sizes.Drawcalls
		for _,pass in tri.Children do
			if pass.Name=="Shadows" then
				tris-=pass.Sizes.Triangles
				draws-=pass.Sizes.Drawcalls
			end
		end
		local results = {tris=tris,draws=draws,hour=lighting.ClockTime,parts=0,windows=0,runs={}}
		for _,o in workspace.XenoShiftCity:GetDescendants() do
			if o:IsA("BasePart") then results.parts+=1 end
		end
		for _,o in workspace["Local night windows"]:GetDescendants() do
			if o:IsA("BasePart") then results.windows+=1 end
		end
		task.wait(.45)
		for trial=1,3 do
			local samples = {}
			local elapsed,cpu,gpu,heart = 0,0,0,0
			rs.PreRender:Wait()
			while elapsed < 3 do
				local dt = rs.PreRender:Wait()
				assert(math.abs(lighting.ClockTime-hour)<.5, "Run with the Play server clock paused")
				table.insert(samples,dt)
				elapsed += dt
				cpu += stats.RenderCPUFrameTime
				gpu += stats.RenderGPUFrameTime
				heart += stats.HeartbeatTime
			end
			table.sort(samples)
			local n=#samples
			table.insert(results.runs,{n,round(1000*elapsed/n),round(1000*samples[math.ceil(.95*n)]),round(1000*cpu/n),round(1000*gpu/n),round(1000*heart/n)})
		end
		report[name]=results
		record.Value=game.HttpService:JSONEncode(report)
	end
	record:SetAttribute("Done",true)
end
task.spawn(function()
	local ok,err=pcall(run)
	if not ok then record:SetAttribute("Error",tostring(err)) end
	lighting:SetAttribute("CityDayEpoch",oldEpoch)
	camera.CameraType,camera.CFrame,camera.Focus=table.unpack(oldCamera)
end)
return "Running"
