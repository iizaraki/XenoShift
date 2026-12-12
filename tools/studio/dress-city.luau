-- Run in the Studio Edit command bar after build-city.luau.
-- Only allowlisted mesh geometry and its surface maps enter the place.
assert(not game:GetService("RunService"):IsRunning(),"Use Edit mode")
local city=assert(workspace:FindFirstChild("XenoShiftCity"))
assert(city:GetAttribute("BuildRevision")==4 and not city:FindFirstChild("Streetscape"),"Requires the original checkpoint 23 city")
local recipes={
	{"128707014921507",{Oak={"110572429103146","121388282310890","87307939547294"}}},
	{"14036141628",{
		Maple={"10066618472","10066618419","10066618421","10066618436"},
	}},
	{"14634111615",{Grass={"14633969143"},Sedge={"14633917543"}}},
	{"15556305244",{
		Salvia={"10055260311"},Hydrangea={"9423672630"},Bluebells={"9423672689"},
		Shrub={"5547038308","11504219291"},
	}},
	{"11452670349",{Hydrant={"10638454132","10638452309","10638453667","10638453331"}}},
}
local templates={}
local function meshTemplate(asset,recipe)
	local raw=game:GetObjects("rbxassetid://"..asset)
	local meshes={}
	for _,item in raw do
		local children=item:GetDescendants()
		table.insert(children,item)
		for _,p in children do
			if p:IsA("MeshPart") then meshes[p.MeshId:match("%d+")]=p end
		end
	end
	for name,ids in recipe do
		local m=Instance.new("Model")
		m.Name=name
		m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
		m:SetAttribute("SourceAsset",asset)
		for _,id in ids do
			local source=assert(meshes[id],"Missing mesh "..id.." from "..asset)
			local part=source:Clone()
			part:ClearAllChildren()
			local surface=source:FindFirstChildOfClass("SurfaceAppearance")
			if surface then
				local copy=surface:Clone()
				copy:ClearAllChildren()
				copy.Parent=part
			end
			for _,tag in part:GetTags() do part:RemoveTag(tag) end
			for attribute in part:GetAttributes() do part:SetAttribute(attribute,nil) end
			part.CanCollide=false
			part.CanQuery=false
			part.CanTouch=false
			part.Anchored=true
			part.CastShadow=name~="Grass" and name~="Sedge" and name~="Salvia"
			part.RenderFidelity=Enum.RenderFidelity.Automatic
			part.Parent=m
		end
		m.WorldPivot=CFrame.identity
		local cf,size=m:GetBoundingBox()
		m.WorldPivot=CFrame.new(cf.Position-Vector3.yAxis*size.Y/2)
		m:PivotTo(CFrame.identity)
		templates[name]={model=m,height=size.Y}
	end
	for _,item in raw do item:Destroy() end
end
for _,recipe in recipes do meshTemplate(recipe[1],recipe[2]) end
local function plant(parent,name,x,y,z,height,yaw)
	local data=templates[name]
	local m=data.model:Clone()
	m:ScaleTo(height/data.height)
	m:PivotTo(CFrame.new(x,y,z)*CFrame.Angles(0,yaw,0))
	m.Parent=parent
	return m
end


local root=Instance.new("Model")
root.Name="Streetscape"
local function model(parent,name,atomic)
	local m=Instance.new("Model")
	m.Name=name
	if atomic then m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic end
	m.Parent=parent
	return m
end
local trees=model(root,"Street and park trees")
local furniture=model(root,"Benches and bins")
local lighting=model(root,"Street and garden lights")
local gardens=model(root,"Park planting")
local services=model(root,"Hydrants and irrigation")
local steel=Enum.Material.Metal
local wood=Enum.Material.Wood
local concrete=Enum.Material.Concrete
local iron=Color3.fromHex("2D393B")
local zinc=Color3.fromHex("667477")
local bronze=Color3.fromHex("AE8147")
local limestone=Color3.fromHex("C5B79D")
local soil=Color3.fromHex("5A4330")
local warm=Color3.fromHex("FFDE9E")
local v=Vector3.new
local function part(m,name,cf,size,color,material,solid)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.CanTouch=false
	p.CanCollide=solid==true
	p.CanQuery=p.CanCollide
	p.CastShadow=solid==true or size.Magnitude>3
	p.Material=material or steel
	p.Color=color
	p.Size=size
	p.CFrame=cf
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=m
	return p
end
local function bar(m,name,a,b,r,color,material,solid)
	local vector=b-a
	local p=part(m,name,CFrame.lookAt((a+b)/2,b)*CFrame.Angles(0,math.pi/2,0),v(vector.Magnitude,2*r,2*r),color,material,solid)
	p.Shape=Enum.PartType.Cylinder
	return p
end
local function column(m,name,x,z,y0,y1,r,c,material,solid)
	return bar(m,name,v(x,y0,z),v(x,y1,z),r,c,material,solid)
end
local function box(m,name,x,y,z,w,h,d,color,material,solid)
	return part(m,name,CFrame.new(x,y,z),v(w,h,d),color,material,solid)
end
local function downlight(p,brightness,range,angle)
	local light=Instance.new("SpotLight")
	light.Name="Warm downlight"
	light.Face=Enum.NormalId.Bottom
	light.Color=warm
	light.Range=range
	light.Angle=angle
	light.Brightness=brightness
	light.Shadows=false
	light.Parent=p
end
local function streetLamp(x,z,dx,dz)
	local m=model(lighting,"Avenue light",true)
	local y=.76
	local function at(u,h) return v(x+dx*u,y+h,z+dz*u) end
	bar(m,"Cast foot",at(0,0),at(0,.39),.83,iron,steel,true)
	bar(m,"Pedestal",at(0,.39),at(0,2.72),.53,iron,steel,true)
	bar(m,"Collar",at(0,2.63),at(0,2.95),.64,zinc)
	bar(m,"Mast",at(0,2.95),at(0,18.26),.225,iron,steel,true)
	bar(m,"Tenon",at(0,17.12),at(0,18.49),.305,zinc)
	bar(m,"Rising arm",at(0,17.9),at(3.6,20.27),.18,iron)
	bar(m,"Mast arm",at(3.5,20.22),at(7.86,20.48),.17,iron)
	bar(m,"Strut",at(0,15.4),at(5.5,20.34),.092,zinc)
	bar(m,"Top cap",at(0,18.49),at(0,18.64),.315,bronze)
	local cf=CFrame.lookAt(at(8.3,20.38),at(9.3,20.38))
	local hood=part(m,"Cobra head",cf,v(1.86,.83,3.86),zinc)
	hood.Shape=Enum.PartType.Ball
	part(m,"Dark bezel",cf*CFrame.new(0,-.24,-.27),v(1.53,.23,2.63),iron)
	local lens=part(m,"Road lens",cf*CFrame.new(0,-.39,-.34),v(1.29,.13,2.23),warm,Enum.Material.Neon)
	downlight(lens,2.2,38,98)
end
local function lantern(x,y,z)
	local m=model(lighting,"Garden lantern",true)
	column(m,"Base",x,z,y,y+.42,.69,iron,steel,true)
	column(m,"Fluted foot",x,z,y+.42,y+2.1,.42,iron,steel,true)
	column(m,"Post",x,z,y+2.1,y+10.45,.18,iron,steel,true)
	column(m,"Brass ring",x,z,y+9.21,y+9.48,.34,bronze)
	column(m,"Lantern foot",x,z,y+9.7,y+10.02,.64,iron)
	local glass=box(m,"Opal glass",x,y+10.95,z,1.12,1.86,1.12,warm,Enum.Material.Neon)
	for _,i in {-1,1} do for _,j in {-1,1} do
		box(m,"Frame",x+i*.56,y+10.95,z+j*.56,.1,1.86,.1,iron)
	end end
	column(m,"Eave",x,z,y+11.88,y+12.12,1.05,iron)
	local cap=box(m,"Domed cap",x,y+12.06,z,1.65,1.14,1.65,iron)
	cap.Shape=Enum.PartType.Ball
	column(m,"Finial",x,z,y+12.53,y+12.95,.12,bronze)
	local bulb=Instance.new("PointLight")
	bulb.Color=warm
	bulb.Range=21
	bulb.Brightness=1.25
	bulb.Shadows=false
	bulb.Parent=glass
end
local function seat(p)
	local m=model(furniture,"Promenade bench",true)
	local x,z=p.Position.X,p.Position.Z
	local lawn=p.Parent:FindFirstChild("Park lawn")
	local ground=if p.Parent.Name=="Civic Commons" then 1.08 elseif lawn then .9 elseif p.Parent.Name=="North Park" then .98 else .75
	local y=ground+1.35
	local sign=lawn and math.sign(z-lawn.Position.Z) or 1
	if not lawn then
		for _,other in p.Parent:GetChildren() do
			if other.Name=="Backrest" and (other.Position-p.Position).Magnitude<2 then
				sign=math.sign(other.Position.Z-z)
				break
			end
		end
	end
	local frame=CFrame.new(x,y,z)*CFrame.Angles(0,sign<0 and math.pi or 0,0)
	local function piece(name,u,h,k,w,thick,d,c,mat,solid,tilt)
		return part(m,name,frame*CFrame.new(u,h,k)*CFrame.Angles(tilt or 0,0,0),v(w,thick,d),c,mat,solid)
	end
	for i=-2,2 do
		piece("Seat slat",0,.2,.405*i,8,.18,.36,Color3.fromHex(i%2==0 and "9C6035" or "B07442"),wood)
	end
	for i=0,3 do piece("Back slat",0,.68+i*.42,.88+i*.07,8,.365,.17,Color3.fromHex("965732"),wood,false,.16) end
	for _,k in {-1,1} do
		piece("Leg",k*3,-.63,0,.29,1.5,1.44,iron,steel,true)
		piece("Back stay",k*3,1.08,1.16,.17,2.38,.18,iron,steel,false,.16)
		piece("Arm rest",k*3.62,.89,.02,.28,.17,1.86,iron)
		piece("Arm support",k*3.62,.54,-.73,.17,.85,.17,iron)
	end
	local hit=piece("Seat collision",0,.14,0,8,.29,1.99,iron,steel,true)
	hit.Transparency=1
	hit.CastShadow=false
end
local function bin(x,y,z)
	local m=model(furniture,"Litter bin",true)
	column(m,"Waste basket",x,z,y,y+3,.94,iron,Enum.Material.DiamondPlate,true)
	column(m,"Rolled rim",x,z,y+2.91,y+3.1,1.03,zinc)
	column(m,"Opening",x,z,y+3.1,y+3.13,.76,Color3.fromHex("161F22"))
	column(m,"Raised base",x,z,y,y+.25,1.01,zinc)
end


local function irrigation(x,y,z)
	local m=model(services,"Garden hose reel",true)
	local function pos(a,h,k) return v(x+a,y+h,z+k) end
	local hose=Color3.fromHex("21865F")
	box(m,"Service pad",x,y+.08,z,5.7,.16,3.7,limestone,concrete,true)
	for _,s in {-1,1} do
		bar(m,"Stand",pos(-1.43,.19,s*.67),pos(1.43,.19,s*.67),.105,iron)
		bar(m,"Frame",pos(-1.23,.19,s*.67),pos(0,1.81,s*.67),.11,iron)
		bar(m,"Frame",pos(1.23,.19,s*.67),pos(0,1.81,s*.67),.11,iron)
		bar(m,"Wheel rim",pos(0,1.81,s*.53),pos(0,1.81,s*.64),1.31,zinc)
	end
	for i=-3,3 do
		bar(m,"Coiled hose",pos(0,1.81,i*.15-.068),pos(0,1.81,i*.15+.068),1.16,hose,Enum.Material.Rubber)
	end
	bar(m,"Spindle",pos(0,1.81,-.87),pos(0,1.81,.87),.24,bronze)
	bar(m,"Crank arm",pos(0,1.81,.88),pos(.56,2.14,.88),.08,iron)
	bar(m,"Hand grip",pos(.56,2.14,.86),pos(.56,2.14,1.38),.11,iron)
	bar(m,"Standpipe",pos(-2,.16,0),pos(-2,2.54,0),.135,zinc)
	bar(m,"Spigot",pos(-2,2.47,0),pos(-1.52,2.47,0),.14,bronze)
	bar(m,"Valve",pos(-2.34,2.81,0),pos(-1.66,2.81,0),.09,Color3.fromHex("B84232"))
	bar(m,"Valve stem",pos(-2,2.47,0),pos(-2,2.81,0),.08,bronze)
	local points={pos(-1.52,2.47,0),pos(-1.38,2.35,0),pos(-1.32,.69,0),pos(-1.12,.46,-.24),pos(-.88,.52,-.33),pos(-.68,1.06,-.45)}
	for i=2,#points do bar(m,"Supply hose",points[i-1],points[i],.088,hose,Enum.Material.Rubber) end
	local points2={pos(.78,1.05,.28),pos(1.27,.36,.6),pos(1.74,.26,1.11),pos(2.39,.26,1.06),pos(2.62,.26,.53),pos(2.24,.26,-.12)}
	for i=2,#points2 do bar(m,"Hose tail",points2[i-1],points2[i],.095,hose,Enum.Material.Rubber) end
	bar(m,"Brass nozzle",points2[#points2],pos(1.87,.26,-.62),.13,bronze)
end
local function fountainJets(water)
	local m=model(gardens,"Fountain jets",true)
	local x,z=water.Position.X,water.Position.Z
	local anchor=box(m,"Spray manifold",x,2.63,z,.1,.1,.1,zinc)
	anchor.Transparency=1
	for n=1,10 do
		local a=n*math.pi/5
		local dx,dz=math.cos(a),math.sin(a)
		local from=Instance.new("Attachment")
		from.Position=v(dx*11.8,.14,dz*11.8)
		from.Axis=v(-dx*.43,.9,-dz*.43).Unit
		from.Parent=anchor
		local to=Instance.new("Attachment")
		to.Position=v(dx*4.3,.04,dz*4.3)
		to.Axis=v(-dx*.43,-.9,-dz*.43).Unit
		to.Parent=anchor
		local jet=Instance.new("Beam")
		jet.Name="Water arc"
		jet.Attachment0=from
		jet.Attachment1=to
		jet.FaceCamera=true
		jet.CurveSize0=6
		jet.CurveSize1=6
		jet.Segments=12
		jet.Width0=.105
		jet.Width1=.19
		jet.Transparency=NumberSequence.new(.22)
		jet.Color=ColorSequence.new(Color3.fromRGB(167,229,246),Color3.fromRGB(234,253,255))
		jet.Parent=anchor
		column(m,"Jet ring",x+dx*11.8,z+dz*11.8,2.57,2.84,.2,bronze)
	end
end
local function bed(x,y,z,width,depth,seed)
	local rng=Random.new(seed)
	local m=model(gardens,"Perennial border")
	box(m,"Sawn curb",x,y+.36,z,width,.72,depth,limestone,concrete,true)
	box(m,"Compost",x,y+.74,z,width-.66,.13,depth-.66,soil,Enum.Material.Ground)
	local count=math.max(2,math.floor(width/3.7))
	for n=1,count do
		local u=x-width/2+(n-.5)*width/count
		local name=({"Hydrangea","Bluebells","Salvia","Shrub"})[(n+seed)%4+1]
		local sz=rng:NextNumber(2.2,2.95)
		local h=y+.7-(name=="Shrub" and .11 or sz*.15)
		plant(m,name,u,h,z+rng:NextNumber(-.55,.55),sz,rng:NextNumber(0,6.28))
		for _,k in {-1,1} do
			plant(m,k==1 and "Grass" or "Sedge",u+rng:NextNumber(-1.3,1.3),y+.59,z+k*(depth*.33),rng:NextNumber(.86,1.62),rng:NextNumber(0,6.28))
		end
	end
end
local function grassDrift(m,x,y,z,rng,count)
	local yaw=rng:NextNumber(0,6.28)
	for i=1,count do
		local angle=i*2.4+yaw
		local radius=math.sqrt(i)*.72
		local name=i%3==0 and "Sedge" or "Grass"
		plant(m,name,x+math.cos(angle)*radius,y-.12,z+math.sin(angle)*radius,rng:NextNumber(1.1,2.5),angle)
	end
end
local function streetTree(m,x,y,z,height,rng,oak,sidewalk)
	local name=oak and "Oak" or "Maple"
	local tree=plant(m,name,x,y-.24,z,height,rng:NextNumber(0,6.28))
	local radius=math.clamp(height*.032,.37,1.1)
	local hit=column(tree,"Trunk collision",x,z,y,y+height*.29,radius,iron,steel,true)
	hit.Transparency=1
	hit.CastShadow=false
	if sidewalk then
		box(tree,"Tree well",x,y+.048,z,4.5,.096,4.5,soil,Enum.Material.Ground)
	end
end


local function shadeArbor(x,y,z)
	local m=model(gardens,"Cedar pergola",true)
	local cedar=Color3.fromHex("99603B")
	box(m,"Stone terrace",x,y+.135,z,29,.27,17,limestone,concrete,true)
	for _,k in {-1,1} do
		for i=-1,1 do
			box(m,"Timber post",x+i*11,y+5.3,z+k*5,.72,10.3,.72,cedar,wood,true)
			box(m,"Post shoe",x+i*11,y+.71,z+k*5,.98,1,.98,iron)
		end
		box(m,"Beam",x,y+10.34,z+k*5,26,.96,.72,cedar,wood)
	end
	for i=-6,6 do box(m,"Rafter",x+i*2,y+11.17,z,.41,.73,14,cedar,wood) end
	for _,k in {-1,1} do bed(x+k*7,y+.27,z+6.4,10,3.3,math.floor(math.abs(x))+k+123) end
end
local function improvePark(block,lawn)
	local x,z=lawn.Position.X,lawn.Position.Z
	local w,d=lawn.Size.X,lawn.Size.Z
	local y=lawn.Position.Y+lawn.Size.Y/2
	local name=block:GetAttribute("ParkName")
	local seed=math.floor((x+5100)*81+(z+5000)*211)
	local rng=Random.new(seed)
	local m=model(gardens,name)
	if name=="North Park" then
		-- Keep an open playing field, four gate axes and the long cross-park vista.
		for k=1,40 do
			local angle=k*math.pi/20
			local cx,cz=math.cos(angle),math.sin(angle)
			local px,pz=x+cx*327,z+cz*482
			if math.abs(px-x)>18 and math.abs(pz-z)>18 then
				if k%2==0 then lantern(px,y,pz) end
				grassDrift(m,px+cx*3,y,pz+cz*3,rng,6)
			end
		end
		for i=0,59 do
			local a=i*math.pi/30
			local xx,zz=x+219*math.cos(a),z-219+172*math.sin(a)
			if math.abs(xx-x)>32 or zz<z-219 then
				grassDrift(m,xx,y,zz,rng,9)
				if i%2==0 then plant(m,"Shrub",xx,y-.35,zz,rng:NextNumber(2.8,5.4),a) end
			end
		end
		for _,k in {-1,1} do
			irrigation(x+k*41,y,z+17)
			for _,j in {-1,1} do
				bed(x+k*59,y,z+j*12.6,33,6,seed+k+j)
				lantern(x+k*84,y,z+j*11)
				bin(x+k*92,y,z+j*11)
				for i=1,4 do streetTree(trees,x+k*(100+i*35),y,z+j*17,26+rng:NextNumber(0,10),rng,i%2==0,false) end
			end
			shadeArbor(x+k*256,y,z+54)
		end
		return
	end
	local civic=name=="Civic Commons"
	local square=civic and block:FindFirstChild("Civic square",true)
	local walkingY=square and square.Position.Y+square.Size.Y/2 or y
	for _,k in {-1,1} do
		for _,j in {-1,1} do
			-- Planters sit behind the benches and outside the 12-stud paths.
			bed(x+k*27,walkingY,z+j*15.7,19,5.3,seed+13*k+3*j)
			lantern(x+k*18,walkingY,z+j*9.6)
			lantern(x+k*9.2,y,z+j*(d/2-12))
			local px=x+k*(w/2-18)
			local pz=z+j*(d/2-13)
			grassDrift(m,px,y,pz,rng,8)
			if j==1 or k==-1 then
				plant(m,"Shrub",px,y-.28,pz,rng:NextNumber(2.7,4.6),rng:NextNumber(0,6))
			end
		end
		bin(x+k*35,walkingY,z+9.8)
		bed(x+k*27,y,z+d/2-7.4,26,5.6,seed+31*k)
		for i=1,3 do
			local zz=z+d/2-24-i*10.3
			local xx=x+k*(w/2-21+i*1.4)
			grassDrift(m,xx,y,zz,rng,6)
		end
	end
	irrigation(x-12.6,y,z+d/2-18)
	if civic then
		for _,k in {-1,1} do
			bed(x+k*46,walkingY,z+39,26,7.8,seed+51*k)
			lantern(x+k*64,walkingY,z+48)
			for i=1,3 do
				streetTree(trees,x+k*(18+22*(i-1)),y,z+80+rng:NextNumber(-3,4),24+rng:NextNumber(0,7),rng,i~=2,false)
				grassDrift(m,x+k*(17+22*(i-1)),y,z+82,rng,11)
			end
		end
		bed(x-44,walkingY,z-40,28,7.8,seed+61)
	elseif name=="Juniper Gardens" or name=="Willow Basin" then
		local pond=block:FindFirstChild("Garden pond",true)
		for i=1,22 do
			local a=i*math.pi/11
			local xx,zz=pond.Position.X+math.cos(a)*34,pond.Position.Z+math.sin(a)*34
			if math.abs(zz-pond.Position.Z)>8 and xx>x+12 and zz<z-16 then
				grassDrift(m,xx,y,zz,rng,7)
				if i%3==0 then plant(m,"Salvia",xx,y-.35,zz,3.2,a) end
			end
		end
		shadeArbor(x-w*.24,y,z+d*.24)
	elseif name~="Eastgate Athletic Park" then
		shadeArbor(x-w*.23,y,z-d*.23)
		for i=1,5 do
			streetTree(trees,x+(i-3)*w*.13,y,z+d*.27,20+rng:NextNumber(0,8),rng,i%2==0,false)
		end
	end
end

-- Index the saved scene by position so recreation is independent of replication order.
local replaced={["Streetlight footing"]=true,Streetlight=true,["Light arm"]=true,["Lamp hood"]=true,
	Luminaire=true,["Tree trunk"]=true,["Tree crown"]=true,["Columnar crown"]=true,["Secondary crown"]=true,
	["Slatted seat"]=true,["Bench legs"]=true,Backrest=true}
local old,blocks,existingTrees,lawns,water,benches={}, {}, {}, {}, {}, {}
local function ordered(a,b)
	if a.Position.X~=b.Position.X then return a.Position.X<b.Position.X end
	return a.Position.Z<b.Position.Z
end
for _,p in city:GetDescendants() do
	if not p:IsA("BasePart") then continue end
	if replaced[p.Name] then table.insert(old,p) end
	if p.Name=="Tree trunk" then table.insert(existingTrees,p)
	elseif p.Name=="Sidewalk and curbs" or p.Name=="Park sidewalk" then table.insert(blocks,p)
	elseif p.Name=="Park lawn" or p.Name=="North Park lawn" then table.insert(lawns,p)
	elseif p.Name=="Fountain water" then table.insert(water,p)
	elseif p.Name=="Slatted seat" then table.insert(benches,p) end
end
assert(#existingTrees==2411 and #blocks==772 and #lawns==17 and #benches==86,"City layout changed. Inspect the source before applying.")
table.sort(blocks,ordered)
table.sort(existingTrees,ordered)
table.sort(lawns,ordered)
local rng=Random.new(193762)
for i,p in existingTrees do
	local x,z=p.Position.X,p.Position.Z
	local park=p:FindFirstAncestorWhichIsA("Model")
	local natural=park:GetAttribute("ParkName") or park.Parent:GetAttribute("ParkName") or park.Name=="River walks and piers"
	local oak=natural and rng:NextNumber()<.46
	local base=natural and .9 or .76
	local height=natural and rng:NextNumber(19,31) or rng:NextNumber(14.5,21.5)
	if park.Name=="North Park" then base=.98;height=rng:NextNumber(22,38) end
	if park.Name=="River walks and piers" then base=math.abs(z)>4870 and .36 or .77 end
	streetTree(trees,x,base,z,height,rng,oak,not natural)
	if i%80==0 then task.wait() end
end
for i,slab in blocks do
	local x,z=slab.Position.X,slab.Position.Z
	local hx,hz=slab.Size.X/2,slab.Size.Z/2
	local park=slab.Parent:GetAttribute("ParkName")
	local central=math.abs(x)<965 and math.abs(z)<965
	local count=if park=="North Park" then 5 elseif central or park then 2 else 1
	for j=1,count do
		local direction=(i+j)%2==0 and 1 or -1
		if count==1 and i%3==0 then
			streetLamp(x+direction*hx*.42,z+direction*(hz-3.25),0,direction)
		else
			local offset=count==5 and ((j-3)*hz*.34) or direction*hz*.45
			streetLamp(x+direction*(hx-3.25),z+offset,direction,0)
		end
	end
	if central or park or i%3==0 then
		local k=i%2==0 and 1 or -1
		plant(services,"Hydrant",x+k*(hx-20),.76,z-k*(hz-3.2),3.15,k>0 and 0 or math.pi)
	end
	if i%40==0 then task.wait() end
end
for _,p in benches do seat(p) end
for _,p in water do fountainJets(p) end
for _,p in lawns do
	local block=p.Parent
	if not block:GetAttribute("ParkName") then block=block.Parent end
	improvePark(block,p)
	task.wait()
end
-- Local streets have staggered lights. Complete the cross-street pairs in the central district and around parks.
local kerbs=model(root,"Sidewalk trim")
for _,slab in blocks do
	local x,z=slab.Position.X,slab.Position.Z
	local hx,hz=slab.Size.X/2,slab.Size.Z/2
	local park=slab.Parent:GetAttribute("ParkName")
	if park or (math.abs(x)<965 and math.abs(z)<965) then
		for _,sgn in {-1,1} do
			local offset=sgn*hx*.62
			streetLamp(x+offset,z+sgn*(hz-3.25),0,sgn)
			if park=="North Park" then streetLamp(x-offset,z+sgn*(hz-3.25),0,sgn) end
			box(kerbs,"Curb",x+sgn*(hx-.34),.81,z,.68,.1,hz*2,limestone,concrete)
			box(kerbs,"Curb",x,.81,z+sgn*(hz-.34),hx*2-1.36,.1,.68,limestone,concrete)
		end
	end
end
-- Cut joints and aggregate borders give the civic paving human scale.
local plaza=city:FindFirstChild("Civic square",true)
local hx,hz=plaza.Size.X/2,plaza.Size.Z/2
local joint=Color3.fromHex("AC9F86")
for _,axis in {-1,1} do
	for i=-5,5 do
		local along=axis>0 and hz or hx
		local across=axis>0 and hx or hz
		local offset=i*across/6
		local line=box(kerbs,"Paver joint",axis>0 and offset or 0,1.102,axis<0 and offset or 0,
			axis>0 and .14 or 2*along,.048,axis<0 and .14 or 2*along,joint,concrete)
		line.CastShadow=false
	end
end
for _,k in {-1,1} do
	box(kerbs,"Paver border",k*(hx-1.1),1.13,0,1.3,.058,2*hz-2.2,joint,concrete).CastShadow=false
	box(kerbs,"Paver border",0,1.13,k*(hz-1.1),2*hx-2.2,.058,1.3,joint,concrete).CastShadow=false
end


-- Complete the pond approaches and keep the bridge landings open for characters.
local function pondEdge(pond)
	local cx,cz=pond.Position.X,pond.Position.Z
	local m=model(gardens,"Water garden")
	local rng=Random.new(math.floor(4015+cz))
	for _,tree in trees:GetChildren() do
		local pivot=tree:GetPivot()
		if math.abs(pivot.X-cx)<48 and math.abs(pivot.Z-cz)<7 then
			tree:PivotTo(pivot+v(4,0,23))
		end
	end
	for _,planter in gardens:GetChildren() do
		local curb=planter:FindFirstChild("Sawn curb")
		if curb and curb.Position.X>cx-31 and curb.Position.X<cx and curb.Position.Z>cz and curb.Position.Z<cz+33 then
			planter:PivotTo(planter:GetPivot()+v(-7,0,2))
		end
	end
	local lawn=pond.Parent:FindFirstChild("Park lawn")
	local east=lawn.Position.X+lawn.Size.X/2
	local left=lawn.Position.X+6
	if cx-40.2>left then
		box(m,"Bridge approach",(cx-40.2+left)/2,.96,cz,cx-40.2-left,.12,7.2,limestone,concrete,true)
	end
	box(m,"Bridge approach",(cx+40.2+east)/2,.96,cz,east-cx-40.2,.12,7.2,limestone,concrete,true)
	for _,sgn in {-1,1} do
		for j=-1,1 do
			local x=cx+j*19
			box(m,"Bridge bollard",x,4.07,cz+sgn*3.44,.48,2.05,.48,iron)
			box(m,"Bridge post cap",x,5.18,cz+sgn*3.44,.67,.22,.67,bronze)
		end
		box(m,"Timber handrail",cx,5.06,cz+sgn*3.44,66,.23,.41,Color3.fromHex("885133"),wood)
	end
	local rockColors={"817A6B","636864","928974","60686B"}
	for n=1,52 do
		local a=n*math.pi/26
		local dx,dz=math.cos(a),math.sin(a)
		if math.abs(dz)<.26 then continue end
		local x,z=cx+31.1*dx,cz+31.1*dz
		local rock=part(m,"Bank stone",CFrame.new(x,1.51,z)*CFrame.Angles(.16,-a+.13,.08),
			v(rng:NextNumber(2,4.6),rng:NextNumber(1.6,3.7),rng:NextNumber(3.7,5.2)),
			Color3.fromHex(rockColors[n%4+1]),Enum.Material.Rock)
		rock.Shape=Enum.PartType.Ball
		if n%4==0 then
			for j=1,5 do
				local p=v(x-dx*2+rng:NextNumber(-1,1),2.01,z-dz*2+rng:NextNumber(-1,1))
				local tip=p+v(rng:NextNumber(-.4,.4),rng:NextNumber(1.2,3.4),rng:NextNumber(-.4,.4))
				bar(m,"Reed",p,tip,.054,Color3.fromHex("768337"),Enum.Material.Grass)
				if j%2==0 then bar(m,"Cattail",tip,tip+v(0,.61,0),.115,soil,wood) end
			end
		end
	end
	for n=1,6 do
		local a=({.81,1.37,2.61,3.65,4.15,5.51})[n]
		local x,z=cx+22*math.cos(a),cz+22*math.sin(a)
		for j=1,5 do
			local px,pz=x+math.cos(j*2.4)*2.5,z+math.sin(j*2.4)*2.5
			column(m,"Water lily",px,pz,2.07,2.135,rng:NextNumber(.61,1.25),Color3.fromHex(j%2==0 and "5C894A" or "44765B"),Enum.Material.SmoothPlastic)
		end
		for j=1,6 do
			local angle=j*math.pi/3
			local petal=part(m,"Lily petal",CFrame.new(x+.29*math.cos(angle),2.29,z+.29*math.sin(angle))*CFrame.Angles(0,-angle,.48),
				v(.83,.18,.4),Color3.fromHex("F6D6E0"),Enum.Material.SmoothPlastic)
			petal.Shape=Enum.PartType.Ball
		end
		column(m,"Lily center",x,z,2.12,2.36,.23,Color3.fromHex("EDBD5B"))
	end
end
local function finishDetails()
	local features={}
	for _,p in city:GetDescendants() do
		if p.Name=="Garden pond" or p.Name=="Sculpture base" or p.Name=="Civic sculpture"
			or p.Name=="CIVIC EXCHANGE" or p.Name=="Reservoir" then table.insert(features,p) end
	end
	for _,p in features do
		if p.Name=="Garden pond" then pondEdge(p) end
		if p.Name=="Sculpture base" then
			local x,z=p.Position.X,p.Position.Z
			column(gardens,"Fountain plinth",x,z,2.64,3.13,4.51,iron,concrete,true)
			column(gardens,"Bronze coping",x,z,5.25,5.61,3.73,bronze,steel,true)
		end
	end
	local detailRng=Random.new(7901)
	for _,slab in lawns do
		if slab.Name=="Park lawn" then
			local x,z=slab.Position.X,slab.Position.Z
			local m=model(gardens,"Lawn edges")
			for _,k in {-1,1} do
				for index=1,4 do
					local xx=x+k*(slab.Size.X*.5-9)
					local zz=z+slab.Size.Z*(index-2.5)*.23
					if math.abs(xx-x)<80 and zz<z and slab.Parent:FindFirstChild("Garden pond") then continue end
					plant(m,"Shrub",xx,.59,zz,detailRng:NextNumber(3.1,4.5),detailRng:NextNumber(0,6.28))
					grassDrift(m,xx-k*3.4,.9,zz,detailRng,5)
				end
			end
		end
	end
	for _,lamp in lighting:GetDescendants() do
		if lamp:IsA("Light") then
			lamp:AddTag("XenoShiftCityLamp")
			lamp.Enabled=false
			lamp.Parent.Material=Enum.Material.SmoothPlastic
			lamp.Parent.Color=Color3.fromRGB(212,220,214)
		end
	end
	return features
end
local features=finishDetails()

local added=0
for _,p in root:GetDescendants() do
	if p:IsA("BasePart") then
		added+=1
		assert(p.Anchored and p.Position.Y<70,"Unexpected part "..p:GetFullName())
	end
	assert(not p:IsA("LuaSourceContainer"),"Unexpected script in dressing")
end
assert(not city:FindFirstChild(root.Name) and city:GetAttribute("BuildRevision")==4)
root.Parent=city
for _,p in old do p:Destroy() end
for _,p in lawns do
	p.Color=Color3.fromHex(p.Name=="Park lawn" and "7F9B56" or "799A51")
	p.Material=Enum.Material.Grass
end
for _,p in water do p.Color=Color3.fromHex("4DA6AE") end
city:SetAttribute("BuildRevision",5)
for _,p in features do
	if p.Name=="Garden pond" or p.Name=="Reservoir" then
		p.Material=Enum.Material.Glass
		p.Color=Color3.fromHex("397F83")
		p.Reflectance=.12
	elseif p.Name=="Civic sculpture" then
		-- Cross the two metal bars low enough for both ends to sit on the pedestal.
		local base=p.Parent:FindFirstChild("Sculpture base")
		local side=math.sign(p.Position.X-base.Position.X)
		p.CFrame=CFrame.new(base.Position.X,11.23,base.Position.Z+side*.68)*CFrame.Angles(0,0,math.rad(side*22))
		p.Size=v(1.76,13.1,1.28)
		p.Color=Color3.fromHex("C18B41")
	elseif p.Name=="CIVIC EXCHANGE" and p.Position.Y<12 then
		p:Destroy()
	end
end
local light=game:GetService("Lighting")
light.ColorShift_Top=Color3.fromRGB(22,12,2)
light.OutdoorAmbient=Color3.fromRGB(99,99,94)
local count=0
for _,p in city:GetDescendants() do if p:IsA("BasePart") then count+=1 end end
city:SetAttribute("PartCount",count)

return {Added=added,Removed=#old,CityParts=city:GetAttribute("PartCount"),Trees=#trees:GetChildren(),Lights=#lighting:GetChildren()}
