-- Paste in the Studio Edit command bar after building. A failed check names the affected feature.
local city=assert(workspace:FindFirstChild("XenoShiftCity"))
local streets=city["Streets and crossings"]
local wall=city["Perimeter wall"]
local seed=workspace:FindFirstChildOfClass("SpawnLocation")
local origin=Vector3.new(seed.Position.X,workspace.Baseplate.Position.Y+workspace.Baseplate.Size.Y/2,seed.Position.Z)
local graph,nodes={},{}
local roads,junctions,segments,crossings,bridges,stripes=0,0,0,0,0,0
local function key(x,z) return math.round(x)..","..math.round(z) end
local function join(a,b)
	assert(nodes[a] and nodes[b],"Disconnected segment at "..a.." / "..b)
	table.insert(graph[a],b);table.insert(graph[b],a)
end
local function include(model)
	local p=RaycastParams.new()
	p.FilterType=Enum.RaycastFilterType.Include;p.FilterDescendantsInstances={model}
	return p
end
local streetFilter=include(streets)
local function surface(p)
	local r=workspace:Raycast(p.Position+Vector3.yAxis*5,-Vector3.yAxis*10,streetFilter)
	assert(r and r.Instance==p,"Road surface at "..tostring(p.Position))
end
for _,m in streets:GetChildren() do
	local p=m:FindFirstChild("Intersection")
	if p then
		local v=p.Position-origin;local k=key(v.X,v.Z)
		assert(not nodes[k],"Duplicate intersection "..k);nodes[k]=true;graph[k]={};junctions+=1;surface(p)
	end
end
for _,m in streets:GetChildren() do
	local first=m:FindFirstChild("Carriageway")
	if not first then continue end
	roads+=1;local vertical=first.Size.Z>first.Size.X;local approaches={}
	for _,p in m:GetChildren() do
		local v=p.Position-origin
		if p.Name=="Carriageway" then
			segments+=1;surface(p)
			local t=vertical and v.Z or v.X;local across=vertical and v.X or v.Z
			local half=(vertical and p.Size.Z or p.Size.X)/2
			local function endpoint(edge,dir)
				for d=12,32 do
					local k=vertical and key(across,edge+dir*d) or key(edge+dir*d,across)
					if nodes[k] then return k end
				end
				error("Missing road endpoint at "..tostring(p.Position))
			end
			join(endpoint(t-half,-1),endpoint(t+half,1))
		elseif p.Name=="Zebra stripe" then
			assert(not p.CanCollide and not p.CanQuery,"Collision on road paint")
			approaches[vertical and v.Z or v.X]=true;stripes+=1
		end
	end
	for _ in approaches do crossings+=1 end
end
for _,m in city["Waterfront and foundations"]:GetChildren() do
	local z=m:GetAttribute("JunctionZ")
	if z then
		join(key(m:GetAttribute("JunctionA_X"),z),key(m:GetAttribute("JunctionB_X"),z));bridges+=1
	end
end
local first=next(nodes);local todo={first};local seen={[first]=true}
local head=1
while head<=#todo do
	for _,n in graph[todo[head]] do if not seen[n] then seen[n]=true;table.insert(todo,n) end end
	head+=1
end
assert(#todo==junctions,"Disconnected street network")
assert(crossings==segments*2,"Missing approach crossing")
local boundsLow,boundsHigh=Vector3.one*math.huge,-Vector3.one*math.huge
local parts,solid,buildings,parks,complexes=0,0,0,0,0
local towers,distinct,bands={}, {}, {0,0,0,0,0}
local maxTop,tallest=-math.huge,""
local widths,depths,clearance={}, {},math.huge
local function bounds(p)
	local s=p.Size*.5;local f=p.CFrame
	local v=f.RightVector:Abs()*s.X+f.UpVector:Abs()*s.Y+f.LookVector:Abs()*s.Z
	return p.Position-v,p.Position+v
end
for _,p in city:GetDescendants() do
	if p:IsA("BasePart") then
		parts+=1;if p.CanCollide then solid+=1 end;assert(p.Anchored,p:GetFullName())
		local lo,hi=bounds(p);boundsLow=boundsLow:Min(lo);boundsHigh=boundsHigh:Max(hi)
		assert(p.Name~="Flat roof","Overlapping roof lid")
	elseif p:IsA("Model") and p:GetAttribute("Use") then
		buildings+=1;local h=p:GetAttribute("BuildingHeight");distinct[math.round(h)]=true
		local bin=if h<50 then 1 elseif h<100 then 2 elseif h<200 then 3 elseif h<400 then 4 else 5
		bands[bin]+=1
		if p:GetAttribute("Skyscraper") then
			local base=p:FindFirstChild("Street plinth") or p["Building shell"]
			table.insert(towers,Vector2.new(base.Position.X,base.Position.Z))
			assert(p.LevelOfDetail==Enum.ModelLevelOfDetail.SLIM)
			local top=-math.huge
			for _,v in p:GetDescendants() do if v:IsA("BasePart") then local _,hi=bounds(v);top=math.max(top,hi.Y-origin.Y) end end
			if top>maxTop then maxTop=top;tallest=p.Name end
		end
		if p:GetAttribute("ComplexType") then
			complexes+=1;table.insert(widths,p:GetAttribute("FootprintWidth"));table.insert(depths,p:GetAttribute("FootprintDepth"))
			local slab=p.Parent["Sidewalk and curbs"];local a,b=bounds(slab)
			for _,v in p:GetDescendants() do if v:IsA("BasePart") then
				local mn,mx=bounds(v);clearance=math.min(clearance,mn.X-a.X,mn.Z-a.Z,b.X-mx.X,b.Z-mx.Z)
			end end
		end
	elseif p:IsA("Model") and p:GetAttribute("ParkName") then parks+=1 end
end
local separation,sum=math.huge,0
for i,v in towers do local shortest=math.huge;for j,w in towers do if j~=i then shortest=math.min(shortest,(w-v).Magnitude) end end;separation=math.min(separation,shortest);sum+=shortest end
local distinctCount=0;for _ in distinct do distinctCount+=1 end
table.sort(widths);table.sort(depths)
local ext=boundsHigh-boundsLow
assert(math.abs(ext.X-10000)<.05 and math.abs(ext.Z-10000)<.05,"Unexpected footprint")
assert(clearance>=3,"Large complex overlaps sidewalk")
assert(buildings==city:GetAttribute("BuildingCount") and complexes==city:GetAttribute("LargeComplexCount") and #towers==city:GetAttribute("SkyscraperCount"),"Model counts disagree")
local filter=include(wall);local probes=0
for _,spec in {{"North",true,-1},{"South",true,1},{"West",false,-1},{"East",false,1}} do
	local side=wall[spec[1]];local half=spec[2] and 5000 or 4992
	for j=0,80 do
		local along=math.clamp(-half+j*half/40,-half+.1,half-.1)
		local v=spec[2] and Vector3.new(0,0,spec[3]) or Vector3.new(spec[3],0,0)
		local cross=spec[2] and Vector3.new(along,0,0) or Vector3.new(0,0,along)
		for _,y in {-8,5,20,39.95,40.5} do
			local r=workspace:Raycast(origin+cross+v*4985+Vector3.yAxis*y,v*22,filter)
			assert((y>40.12 and not r) or (y<=40.12 and r and r.Instance:IsDescendantOf(side) and r.Instance.CanCollide),"Wall gap or excess at "..spec[1].." "..along.." / "..y)
			probes+=1
		end
	end
end
local details=assert(city:FindFirstChild("Streetscape"),"Apply the streetscape pass first")
local inventory={}
local lamps=0
for _,item in details:GetDescendants() do
	assert(not item:IsA("LuaSourceContainer"),"Unexpected script in street furniture")
	if item:IsA("Model") then inventory[item.Name]=(inventory[item.Name] or 0)+1 end
	if item:IsA("Light") then
		assert(item:HasTag("XenoShiftCityLamp") and not item.Shadows,"Lamp setup")
		assert(item.Parent:IsA("BasePart") and item.Range>0,"Missing lamp lens")
		lamps+=1
	end
	if item:IsA("MeshPart") then assert(not item.CanCollide and not item.CanTouch,"Foliage collision") end
end
assert(inventory["Garden hose reel"]==18 and inventory.Hydrant==295,"Missing water fixtures")
assert(inventory["Water garden"]==2 and inventory["Promenade bench"]==86,"Park fixtures")
assert(inventory.Oak+inventory.Maple==2493 and inventory.Grass+inventory.Sedge==4069,"Vegetation")
assert(lamps==1110 and inventory["Avenue light"]==960 and inventory["Garden lantern"]==150,"Lighting inventory")
assert(game.StarterPlayer.StarterPlayerScripts:FindFirstChild("CityLights"),"Missing streamed lighting controller")
assert(parts==city:GetAttribute("PartCount"),"Stale part count")

assert(city:GetAttribute("BuildRevision")==7)
local square=assert(city:FindFirstChild("Times Square"))
local boards=assert(city:FindFirstChild("City billboards"))
local function checkBoard(b)
	local w=b["Video wall"]
	local r=RaycastParams.new()
	r.FilterType=Enum.RaycastFilterType.Exclude
	r.FilterDescendantsInstances={city["City billboards"]}
	for _,y in {-.45,0,.45} do
		for _,x in {-.42,.42} do
			local ray=workspace:Raycast(w.CFrame:PointToWorldSpace(Vector3.new(x*w.Size.X,y*w.Size.Y,0)),-w.CFrame.LookVector*6,r)
			if not ray or ray.Instance.Parent:GetFullName()~=b:GetAttribute("Address") then return false end
		end
	end
	return true
end

local boardCount,displayCount=0,0
local blocksWithSigns={}
for _,m in boards:GetChildren() do
	assert(m:FindFirstChild("Video wall") and checkBoard(m),"Check wall and brackets on "..m.Name)
	local address=m:GetAttribute("Address")
	blocksWithSigns[address:match("(.+)%.[^%.]+$")]=true
	boardCount+=1
end
local signed=0
for _ in blocksWithSigns do signed+=1 end
assert(boardCount==122 and boardCount==boards:GetAttribute("BillboardCount") and signed==121,"Street sign coverage")
local extraLights=0
for _,obj in square:GetDescendants() do
	if obj:IsA("SurfaceGui") then displayCount+=1 end
	if obj:HasTag("XenoShiftCityLamp") then extraLights+=1 end
end
assert(displayCount==16 and displayCount==square:GetAttribute("BillboardCount") and extraLights==26)
for _,item in {{"Broadway pedestrian plaza",192},{"Theater promenade",122}} do
	local slab=square[item[1]]["Granite promenade"]
	assert(slab.Size.X==item[2] and slab.Size.Z==212 and slab.CanCollide,"Plaza dimensions")
end
local clock=assert(game.ServerScriptService:FindFirstChild("CityClock"),"Missing shared clock")
assert(clock.Enabled and game.StarterPlayer.StarterPlayerScripts.CityLights.Enabled,"Disabled lighting scripts")
for _,tag in {"XenoShiftSignLight","XenoShiftCityLamp"} do
	local count=0
	for _,light in game:GetService("CollectionService"):GetTagged(tag) do
		if light:IsDescendantOf(city) then
			assert(light:GetAttribute("NightBrightness")>0 and not light.Shadows,"Night light settings")
			count+=1
		end
	end
	assert(count==(tag=="XenoShiftSignLight" and 10 or 1136),"Lighting group "..tag)
end
local owners={}
local windows=0
for _,obj in game:GetService("CollectionService"):GetTagged("XenoShiftWindowWall") do
	if obj:IsDescendantOf(city) then
		owners[obj.Parent]=true
		windows+=1
	end
end
local covered=0
for owner in owners do assert(owner:GetAttribute("Use"));covered+=1 end
assert(covered==buildings and windows==7820,"Night coverage")
return {CityBillboards=boardCount,BlocksWithBillboards=signed,SquarePanels=displayCount,NightFacades=windows,Lights=lamps+extraLights,ParkTreesAndStreetTrees=inventory.Oak+inventory.Maple,Hydrants=inventory.Hydrant,HoseReels=inventory["Garden hose reel"],Extent=tostring(ext),Blocks=city:GetAttribute("BlockCount"),Parks=parks,Buildings=buildings,Towers=#towers,Highest=tallest,HighestTop=maxTop,Parts=parts,Solids=solid,HeightBands=bands,DistinctHeights=distinctCount,MinimumTowerSpacing=math.round(separation),AverageTowerSpacing=math.round(sum/#towers),LargeComplexes=complexes,ComplexWidths={math.round(widths[1]),math.round(widths[#widths])},ComplexDepths={math.round(depths[1]),math.round(depths[#depths])},MinimumSidewalkClearance=clearance,Roads=roads,ConnectedJunctions=#todo,Segments=segments,Bridges=bridges,Crossings=crossings,StripeCount=stripes,WallProbes=probes}
