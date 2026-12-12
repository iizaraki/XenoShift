-- Run once from Studio's Edit command bar in the XenoShift place.
-- The finished city consists of ordinary editable parts. Nothing runs on join.
assert(not game:GetService("RunService"):IsRunning(), "Build the city in Edit mode")
assert(not workspace:FindFirstChild("XenoShiftCity"), "A city already exists; preserve the existing build")
local spawn = assert(workspace:FindFirstChildOfClass("SpawnLocation"))
local origin = Vector3.new(spawn.Position.X, workspace.Baseplate.Position.Y + workspace.Baseplate.Size.Y / 2, spawn.Position.Z)
local grid = {-960, -681, -409, -150, 150, 409, 681, 960}
local widths = {34, 38, 42, 60, 60, 42, 38, 34}
local rng = Random.new(23017)
local city = Instance.new("Model")
city.Name = "XenoShiftCity"
city:SetAttribute("FootprintStuds", 10000)
city:SetAttribute("BuildRevision", 4)

local palette = {
	asphalt="3F494F", paint="EEEBDB", yellow="E5B85F", stone="C2B9A6", curb="D6D1BE",
	plaza="CEBFA4", path="DDCDA9", lawn="769468", grass="839E70", green="537E64",
	leaf="426D58", spring="709469", sage="759B83", bark="755E4B", metal="38494C",
	water="518C99", waterEdge="CAD1C2", wood="946D50", red="A55241", brass="C0975C",
	cream="E4D7B7", teal="416D70", blue="537981", slate="626C70", roof="666B6B",
	glass="4C7180", lightGlass="7395A0", darkGlass="3E5865", clay="B67758", amber="D49354",
	brick="A66250", buff="BEA27D", oldbrick="966756", grey="909898", ivory="D7CDBA",
	sand="BFAF95", tar="575D5B", signal="D4A454", lamp="F5E4BA", white="E9E4D1",
}
local colors = {}
for key, hex in palette do colors[key] = Color3.fromHex(hex) end
local parts = 0
local function group(parent, name, atomic)
	local m = Instance.new("Model")
	m.Name = name
	if atomic then m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic end
	m.Parent = parent
	return m
end
local function box(parent, name, x, bottom, z, w, h, d, color, material, solid)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanQuery = p.CanCollide
	p.CanTouch = false
	p.CastShadow = p.CanCollide or h > 4
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = colors[color] or color
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = Vector3.new(w, h, d)
	p.CFrame = CFrame.new(origin + Vector3.new(x, bottom + h/2, z))
	p.Parent = parent
	parts += 1
	if parts % 320 == 0 then task.wait() end
	return p
end
local concrete, brick, grass, asphalt = Enum.Material.Concrete, Enum.Material.Brick, Enum.Material.Grass, Enum.Material.Asphalt
local function post(parent,name,x,y,z,r,h,col,solid)
	local p = box(parent,name,x,y,z,2*r,h,2*r,col,nil,solid)
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(h,2*r,2*r)
	p.CFrame = CFrame.new(origin+Vector3.new(x,y+h/2,z))*CFrame.Angles(0,0,math.pi/2)
	return p
end
local function canopy(parent,name,x,y,z,w,h,d,col)
	local p = box(parent,name,x,y,z,w,h,d,col,Enum.Material.SmoothPlastic,false)
	p.Shape = Enum.PartType.Ball
	return p
end
local function tree(parent,x,z,scale,kind,base)
	local y=base or 0.8
	local c = ({"leaf","spring","sage","green"})[kind%4+1]
	post(parent,"Tree trunk",x,y,z,0.68*scale,6.8*scale,"bark",true)
	if kind%3==0 then
		canopy(parent,"Columnar crown",x,y+4.7*scale,z,6.8*scale,14*scale,7*scale,c)
	else
		canopy(parent,"Tree crown",x,y+5.1*scale,z,11*scale,9.5*scale,10.3*scale,c)
		canopy(parent,"Secondary crown",x+2.7*scale,y+7.0*scale,z-1.8*scale,7.3*scale,7.4*scale,7.7*scale,c)
	end
end
local function bench(parent,x,z,reverse)
	local sign=reverse and -1 or 1
	box(parent,"Bench legs",x,0.75,z,5.8,1.1,1.35,"metal",nil,true)
	box(parent,"Slatted seat",x,1.8,z,8,0.48,2.1,"wood",Enum.Material.Wood,true)
	box(parent,"Backrest",x,2.25,z+sign*0.83,8,1.55,0.32,"wood",Enum.Material.Wood,true)
end
local function label(part, text, face)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Lettering"
	gui.Face = face
	gui.CanvasSize = Vector2.new(768,120)
	gui.MaxDistance = 135
	gui.LightInfluence = 0.38
	gui.Parent = part
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(0.96,0.82)
	l.Position = UDim2.fromScale(0.02,0.09)
	l.BackgroundTransparency = 1
	l.TextScaled = true
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = colors.cream
	l.Text = text
	l.Parent = gui
end
local function plaque(parent,x,y,z,w,h,text,front,color)
	local p=box(parent,text,x,y,z,w,h,0.38,color or "teal")
	label(p,text,front>0 and Enum.NormalId.Back or Enum.NormalId.Front)
end
local function streetlamp(parent,x,z,dir)
	post(parent,"Streetlight footing",x,0.75,z,0.72,1.5,"metal",true)
	post(parent,"Streetlight",x,2.15,z,0.27,13.3,"metal",true)
	box(parent,"Light arm",x+dir*1.7,15.25,z,3.8,.28,.38,"metal")
	box(parent,"Lamp hood",x+dir*3.4,15,z,2.3,.55,1.4,"metal")
	box(parent,"Luminaire",x+dir*3.4,14.91,z,1.9,.15,1.02,"lamp",Enum.Material.Neon)
end
local streets=group(city,"Streets and crossings")
local districts=group(city,"City blocks")
local edge=group(city,"Waterfront and foundations")

local xNames={"West Loop","Foundry Road","Juniper Street","Civic Avenue","Meridian Avenue","Broad Street","Eastgate Road","East Loop"}
local zNames={"North Loop","Alder Street","Museum Road","Station Boulevard","Market Boulevard","Laurel Street","Port Road","South Loop"}
local function roadRect(parent,name,vertical,c,a,b,width,bottom,height,color,material,solid)
	local mid=(a+b)/2
	if vertical then return box(parent,name,c,bottom,mid,width,height,b-a,color,material,solid) end
	return box(parent,name,mid,bottom,c,b-a,height,width,color,material,solid)
end
local function approach(parent,vertical,c,along,width)
	local stripes=math.floor((width-3)/4)
	for i=1,stripes do
		local u=c+(i-(stripes+1)/2)*4
		roadRect(parent,"Zebra stripe",vertical,u,along-3.7,along+3.7,2.35,.29,.07,"paint")
	end
end

-- Avenues and cross streets meet at sidewalk corners. The northern park occupies twelve parcels.
local xs={-2240,-1900,-1580,-1280,table.unpack(grid)}
for _,v in {1280,1580,1900,2200} do table.insert(xs,v) end
local zs={-4820,-4380,-3900,-3390,-3050,-2690,-2370,-2110,-1850,-1570,-1280,table.unpack(grid)}
for _,v in {1280,1570,1850,2110,2370,2690,3050,3390,3900,4380,4820} do table.insert(zs,v) end
local function streetWidth(c)
	for i,v in grid do if v==c then return widths[i] end end
	if c==-2240 or c==2200 or c==-2110 or c==1570 then return 48 end
	return 38
end
local function tiled(parent,name,x0,x1,z0,z1,bottom,h,color,material,solid)
	local nx,nz=math.ceil((x1-x0)/1100),math.ceil((z1-z0)/1100)
	local w,d=(x1-x0)/nx,(z1-z0)/nz
	for i=1,nx do for j=1,nz do box(parent,name,x0+(i-.5)*w,bottom,z0+(j-.5)*d,w,h,d,color,material,solid) end end
end
tiled(edge,"Island bed",-2280,2252,-5000,5000,-5,5.12,"stone",concrete,true)
for _,r in {{-2500,-2280},{2252,2420}} do
	tiled(edge,"Riverbed",r[1],r[2],-5000,5000,-18,2,"slate",concrete,true)
	tiled(edge,"River surface",r[1],r[2],-5000,5000,-4,.5,"water",Enum.Material.Glass,false)
end
tiled(edge,"East bank",2420,5000,-5000,5000,-5,5.12,"stone",concrete,true)
tiled(edge,"West bank",-5000,-2500,-5000,5000,-5,5.12,"stone",concrete,true)
local avenueNames={"Riverside Drive","West End Avenue","Amsterdam Avenue","Columbus Avenue",table.unpack(xNames)}
for _,n in {"Park Avenue","Lexington Avenue","Canal Street","East River Drive"} do table.insert(avenueNames,n) end
local crossNames={"Gate Street","Palisade Road","Broadway Heights","North Shore","Grand Concourse","College Avenue","Uptown Drive","Park North","Reservoir Street","Observatory Street","Terrace Street",table.unpack(zNames)}
for _,n in {"Canal Market","Fulton Street","Seaport Street","Atlantic Street","South Ferry","Wall Street","Battery Place","South Quay","Freight Street","Yard Boulevard","Harbor Gate"} do table.insert(crossNames,n) end
local function inPark(x,z) return x> -409 and x<409 and z> -2110 and z< -960 end
for _,vertical in {true,false} do
	local along=vertical and zs or xs
	local across=vertical and xs or zs
	for idx,c in across do
		local street=group(streets,(vertical and avenueNames or crossNames)[idx])
		local w=streetWidth(c)
		for j=1,#along-1 do
			local t=(along[j]+along[j+1])/2
			if inPark(vertical and c or t,vertical and t or c) then continue end
			local a,b=along[j]+streetWidth(along[j])/2,along[j+1]-streetWidth(along[j+1])/2
			roadRect(street,"Carriageway",vertical,c,a,b,w,.13,.15,"asphalt",asphalt,true)
			approach(street,vertical,c,a+5,w);approach(street,vertical,c,b-5,w)
			for _,dir in {-1,1} do
				roadRect(street,"Centerline",vertical,c+dir*.50,a+15,b-15,.42,.30,.08,"yellow")
				if w>=48 then for u=a+20,b-24,24 do
					roadRect(street,"Lane dash",vertical,c+dir*w/4,u,u+10,.47,.30,.08,"paint")
				end end
				local atStart=(vertical and dir>0) or (not vertical and dir<0)
				local at=atStart and a+11 or b-11
				roadRect(street,"Stop bar",vertical,c+dir*w/4,at-.58,at+.58,w/2-2,.30,.08,"paint")
			end
		end
	end
end
for ix,x in xs do for iz,z in zs do
	if inPark(x,z) then continue end
	local corner=group(streets,string.format("Junction %d-%d",ix,iz))
	local wx,wz=streetWidth(x),streetWidth(z)
	box(corner,"Intersection",x,.13,z,wx,.15,wz,"asphalt",asphalt,true)
	if (math.abs(x)==150 or math.abs(z)==150 or x==-409 and z< -960) and ix>1 and ix<#xs and iz>1 and iz<#zs then
		for _,k in {-1,1} do
			local sx,sz=x+k*(wx/2+2.5),z+k*(wz/2+2.5)
			post(corner,"Signal pole",sx,.75,sz,.32,10,"metal",true)
			box(corner,"Signal housing",sx,9.1,sz,1.9,4.35,1.6,"metal")
			for n,col in {"red","signal","green"} do
				box(corner,"Signal lens",sx,12.45-(n-1)*1.22,sz-k*.84,.79,.79,.16,col,n==3 and Enum.Material.Neon or nil)
			end
		end
	end
end end

local counts={Buildings=0,Parks=0}
local function building(block,name,x,z,w,d,h,front,style,wall,accent,shop)
	local m=group(block,name,true)
	counts.Buildings+=1
	m:SetAttribute("BuildingHeight",h)
	m:SetAttribute("Use",style)
	local streetZ=z+front*d/2
	local ground=.8
	local stoneWall=style=="Masonry" and brick or concrete
	local podium=style=="Warehouse" and 11 or 10.3
	local function at(n,dx,bottom,dz,sx,sy,sz,col,mat,solid)
		return box(m,n,x+dx,ground+bottom,z+dz,sx,sy,sz,col,mat,solid)
	end
	local function frontBand(n,dx,y,offset,sx,sy,sz,col,mat)
		return at(n,dx,y,front*(d/2+offset),sx,sy,sz,col,mat)
	end
	at("Street plinth",0,0,0,w+1,.65,d+1,"slate",concrete,true)
	at("Ground floor",0,.65,0,w,podium-.65,d,wall,stoneWall,true)
	local glazing=style=="Tower" and "glass" or (style=="Masonry" and "darkGlass" or "lightGlass")
	-- Recessed bays and overlapping opaque structural bands give windows depth on all sides.
	local setback=(style=="Tower" or style=="Deco") and math.floor(h*.22) or 0
	local shaftTop=h-setback
	local function facades(y0,top,sw,sd)
		local height=top-y0
		at("Glazed facade",0,y0,0,sw,height,sd,glazing,Enum.Material.SmoothPlastic,true)
		local bay=style=="Warehouse" and 21 or (style=="Deco" and 13 or 16)
		for _,k in {-1,1} do
			local nx=math.max(2,math.ceil(sw/bay))
			for n=0,nx do
				local pos=(n/nx-.5)*(sw-1.25)
				at("Facade pier",pos,y0,k*sd/2,style=="Masonry" and 3.2 or 1.45,height,.95,wall,stoneWall)
			end
			local nz=math.max(2,math.ceil(sd/bay))
			for n=0,nz do
				local pos=(n/nz-.5)*(sd-1.25)
				at("Return pier",k*sw/2,y0,pos,.95,height,style=="Masonry" and 3.2 or 1.45,wall,stoneWall)
			end
		end
		local floors=math.max(1,math.floor(height/(style=="Warehouse" and 12 or 9.2)+.5))
		for level=0,floors-1 do
			local band=style=="Masonry" and 3.1 or (style=="Tower" and 1.15 or 2.05)
			at("Floor spandrel",0,y0+level*height/floors,0,sw+2.4,band,sd+2.4,wall,stoneWall)
		end
	end
	facades(podium,shaftTop-1.1,w,d)
	at("Projecting cornice",0,shaftTop-1.1,0,w+2.2,1.1,d+2.2,accent,concrete,true)
	local roofW,roofD=w,d
	if setback>0 then
		roofW=w*.78;roofD=d*.77
		facades(shaftTop,h-1.15,roofW,roofD)
		at("Upper cornice",0,h-1.15,0,roofW+2.6,1.15,roofD+2.6,accent,concrete,true)
	end
	local serviceH=math.max(1.7,math.min(4,h*.035))
	at("Lift overrun",-roofW*.24,h,-roofD*.19,roofW*.18,serviceH,roofD*.16,"grey",concrete,true)
	at("Roof vent",roofW*.23,h,roofD*.17,roofW*.115,1.4,roofD*.12,"metal")
	if style=="Deco" then
		for _,k in {-1,0,1} do at("Crown fin",k*3,h-3,0,1.8,7-math.abs(k)*1.5,roofD*.36,accent,concrete) end
	end
	local bays=math.max(2,math.floor(w/15))
	for n=1,bays do
		local u=((n-.5)/bays-.5)*w
		frontBand("Street window",u,1.5,.13,w/bays-2,5.8,.36,"darkGlass")
		frontBand("Window mullion",u,1.5,.38,.28,5.8,.16,accent)
	end
	frontBand("Entrance glazing",0,.5,.51,6.5,7.5,.4,"glass")
	frontBand("Door stile",0,.5,.77,.36,7.5,.2,"metal")
	if style=="Masonry" or style=="Deco" then
		frontBand("Shop canopy",0,7.7,1.6,w*.82,.85,3.8,accent)
		frontBand("Valance",0,7.14,3.33,w*.82,.65,.36,accent)
	elseif style=="Warehouse" then
		frontBand("Loading shutter",-w*.24,.4,.51,13,8.3,.6,"slate",Enum.Material.DiamondPlate)
	else
		frontBand("Entrance canopy",0,8,2.3,math.min(w*.6,24),.85,5,accent)
	end
	if shop then plaque(m,x,8.7,streetZ+front*.80,math.min(30,w*.72),3.2,shop,front,"metal") end
end

local function bank(block,x,z)
	local m=group(block,"Meridian Bank",true)
	counts.Buildings+=1
	m:SetAttribute("Use","Walk-in bank");m:SetAttribute("BuildingHeight",46)
	local w,d=68,55
	local function p(n,dx,y,dz,sx,sy,sz,col,mat,solid)
		return box(m,n,x+dx,y,z+dz,sx,sy,sz,col,mat,solid)
	end
	p("Lobby floor",0,.76,0,w,.55,d,"ivory",Enum.Material.Marble,true)
	p("Rear wall",0,1.3,-d/2,w,16,1.4,"sand",concrete,true)
	for _,k in {-1,1} do
		p("Side wall",k*w/2,1.3,0,1.4,16,d,"buff",concrete,true)
		p("Entrance wing",k*20,1.3,d/2,27,16,1.6,"ivory",concrete,true)
		p("Lobby glazing",k*20,3.5,d/2+1,21,8,.4,"glass")
		p("Teller desk",k*16,1.3,-10,18,3.5,3.5,"wood",Enum.Material.Wood,true)
		p("Countertop",k*16,4.6,-10,19,.4,4,"cream",Enum.Material.Marble,true)
	end
	p("Upper banking hall",0,17,0,w,27,d,"buff",concrete,true)
	for level=1,3 do
		p("Clerestory",0,17+level*6,0,w+.5,3.3,d+.5,"darkGlass")
	end
	for _,dx in {-27,-10,10,27} do
		post(m,"Limestone column",x+dx,1.1,z+d/2+5.1,1.15,15.2,"cream",true)
		p("Column capital",dx,15.5,d/2+5.1,3.6,1.3,3.6,"ivory")
	end
	p("Portico",0,16.6,d/2+3.5,w+3,2.8,9.5,"cream",concrete,true)
	p("Roof cornice",0,44,0,w+3,2,d+3,"ivory",concrete,true)
	plaque(m,x,20.2,z+d/2+1,36,4.7,"MERIDIAN BANK",1,"teal")
	return m
end

local function fountain(m,x,z)
	post(m,"Fountain apron",x,.8,z,18,.5,"sand",true)
	post(m,"Stone basin",x,1.3,z,14.4,1.25,"waterEdge",true)
	post(m,"Fountain water",x,2.5,z,13.6,.14,"water",false)
	post(m,"Sculpture base",x,2.65,z,3.2,2.6,"cream",true)
	for _,a in {-38,38} do
		local st=box(m,"Civic sculpture",x+(a/38)*1.9,4.8,z,2.6,14.8,3.3,"brass",Enum.Material.Metal,true)
		st.CFrame *= CFrame.Angles(0,0,math.rad(a))
	end
end
local parks={["4:4"]="Civic Commons",["2:3"]="Juniper Gardens",["6:5"]="Eastgate Athletic Park",["3:6"]="Willow Basin",["5:2"]="North Terrace"}
local function park(block,i,j,x,z,w,d,name)
	counts.Parks+=1
	block:SetAttribute("ParkName",name)
	local m=group(block,name)
	box(m,"Park lawn",x,.77,z,w-18,.13,d-18,"lawn",grass,true)
	local squareW=name=="Civic Commons" and w*.57 or 12
	local squareD=name=="Civic Commons" and d*.56 or 12
	for _,side in {-1,1} do
		local dx=(w-18-squareW)/2
		local dz=(d-18-squareD)/2
		box(m,"East-west promenade",x+side*(squareW+dx)/2,.9,z,dx,.18,12,"path",concrete,true)
		box(m,"North-south promenade",x,.9,z+side*(squareD+dz)/2,12,.18,dz,"path",concrete,true)
	end
	if name~="Civic Commons" then box(m,"Path crossing",x,.9,z,12,.18,12,"path",concrete,true) end
	if name=="Civic Commons" then
		box(m,"Civic square",x,.9,z,w*.57,.18,d*.56,"plaza",concrete,true)
		fountain(m,x+46,z-34)
		building(block,"Civic Exchange",x,z-d*.35,78,38,48,1,"Deco","ivory","teal","CIVIC EXCHANGE")
	elseif name=="Willow Basin" or name=="Juniper Gardens" then
		local px,pz=x+w*.21,z-d*.21
		post(m,"Pond surround",px,.90,pz,32,1.0,"waterEdge",true)
		post(m,"Garden pond",px,1.92,pz,30.7,.14,"water",false)
		box(m,"Footbridge",px,2.16,pz,66,.9,7.2,"wood",Enum.Material.WoodPlanks,true)
		for _,side in {-1,1} do for n=1,3 do
			box(m,"Bridge step",px+side*(33+(n-.5)*2.4),.90,pz,2.4,2.16-n*.53,7.2,"wood",Enum.Material.WoodPlanks,true)
		end end
		for _,k in {-1,1} do box(m,"Bridge rail",px,4.4,pz+k*3.45,65,.35,.35,"metal") end
		for _,k in {-1,1} do for a=-27,27,13.5 do post(m,"Bridge post",px+a,2.9,pz+k*3.45,.17,1.9,"metal",false) end end
	elseif name=="Eastgate Athletic Park" then
		local px,pz=x+w*.17,z-d*.20
		box(m,"Court surface",px,.91,pz,90,.22,52,"teal",concrete,true)
		for _,off in {-23,23} do box(m,"Touchline",px,1.14,pz+off,82,.08,.55,"white") end
		for _,off in {-41,0,41} do box(m,"Court stripe",px+off,1.14,pz,.55,.08,46,"white") end
		for _,k in {-1,1} do
			box(m,"Hoop support",px+k*43,1.1,pz,.65,9.8,.65,"metal",nil,true)
			box(m,"Backboard",px+k*41,9.4,pz,.55,4.2,6.4,"white")
			local rim=post(m,"Basket rim",px+k*39.5,8.85,pz,1.15,.19,"red",false)
			post(m,"Rim opening",px+k*39.5,9.01,pz,.9,.05,"metal",false)
		end
	else
		fountain(m,x+w*.20,z-d*.19)
	end
	for _,sx in {-1,1} do
		for _,sz in {-1,1} do
			for n=0,3 do
				local tx=x+sx*(w*.40-n*2.6)
				local tz=z+sz*(d*.34-n*13)
				tree(m,tx,tz,1.1+(n%3)*.12,n+i+j,.90)
			end
			bench(m,x+sx*27,z+sz*10,sz>0)
		end
	end
	local signZ=z+d/2-10.8
	box(m,"Park directory",x+18,.79,signZ,21,4.2,.9,"teal",nil,true)
	plaque(m,x+18,1.18,signZ+.55,19,3.2,string.upper(name),1)
end

local districtNames={
	West="Juniper Ward", North="North Terrace", Central="Meridian Center",
	East="Eastgate", Port="Port Yards", South="Old Market",
}
local shopSigns={"CORNER GROCER","DAYBREAK CAFE","RECORD EXCHANGE","BOOKSHOP","NORTHLINE SUPPLY","MARKET HALL","CYCLE WORKS","SUNRISE BAKERY","ARCADE","FLORIST","PHARMACY","CITY POST"}
local function roofWedge(parent,x,y,z,w,h,d,col,flip)
	local p=Instance.new("WedgePart");p.Name="Roof slope";p.Anchored=true;p.CanCollide=true;p.CanTouch=false
	p.Material=Enum.Material.Slate;p.Color=colors[col];p.Size=Vector3.new(w,h,d)
	p.CFrame=CFrame.new(origin+Vector3.new(x,y+h/2,z))*CFrame.Angles(0,flip and math.pi or 0,0)
	p.Parent=parent;parts+=1
end
local function station(block,x,z)
	local m=group(block,"Northline Terminal",true)
	counts.Buildings+=1;m:SetAttribute("BuildingHeight",90);m:SetAttribute("Use","Station")
	box(m,"Station hall",x,.8,z,109,23,50,"brick",brick,true)
	box(m,"Station cornice",x,23.8,z,113,2.6,53,"cream",concrete,true)
	roofWedge(m,x,26.4,z-13,110,11,26,"teal",false)
	roofWedge(m,x,26.4,z+13,110,11,26,"teal",true)
	for dx=-42,42,14 do
		box(m,"Arched bay",x+dx,2.2,z+25.2,8.5,14,.65,"darkGlass")
		box(m,"Stone lintel",x+dx,16.1,z+25.5,10,1,.85,"cream")
	end
	local tx=x-37
	box(m,"Clock tower",tx,.8,z-3,19,71,19,"buff",brick,true)
	box(m,"Belfry cornice",tx,71.8,z-3,22,2.5,22,"cream",concrete,true)
	box(m,"Lantern",tx,74.3,z-3,14,9,14,"teal",nil,true)
	roofWedge(m,tx,83.3,z-7,17,7.5,8.5,"teal",false)
	roofWedge(m,tx,83.3,z+1,17,7.5,8.5,"teal",true)
	for _,k in {-1,1} do
		local face=box(m,"Station clock",tx,56,z-3+k*9.65,11,11,.5,"cream")
		face.Shape=Enum.PartType.Cylinder;face.Size=Vector3.new(.5,11,11)
		face.CFrame=CFrame.new(origin+Vector3.new(tx,61.5,z-3+k*9.65))*CFrame.Angles(0,math.pi/2,0)
		box(m,"Minute hand",tx,61.4,z-3+k*10.02,.48,4.1,.2,"metal")
		box(m,"Hour hand",tx+1.3,61.3,z-3+k*10.02,3,.5,.2,"metal")
	end
	plaque(m,x+13,17.9,z+25.7,43,4.4,"NORTHLINE TERMINAL",1,"metal")
end
local function waterTower(block,x,z)
	local m=group(block,"Yard water tower",true)
	for _,sx in {-1,1} do for _,sz in {-1,1} do box(m,"Tower leg",x+sx*6,.8,z+sz*6,1,30,1,"metal",Enum.Material.Metal,true) end end
	post(m,"Tank platform",x,28,z,12,2.0,"metal",true)
	post(m,"Water tank",x,30,z,11,17,"red",true)
	for _,y in {31,37,43,47} do post(m,"Tank hoop",x,y,z,11.3,.5,"metal",false) end
	canopy(m,"Tank roof",x,46,z,22.5,4,22.5,"grey")
end
for i=1,7 do
	for j=1,7 do
		local left,right=grid[i]+widths[i]/2,grid[i+1]-widths[i+1]/2
		local north,south=grid[j]+widths[j]/2,grid[j+1]-widths[j+1]/2
		local x,z=(left+right)/2,(north+south)/2
		local w,d=right-left,south-north
		local key=i..":"..j
		local district=if i>=6 and j>=5 then "Port" elseif j<=2 then "North" elseif i<=2 then "West" elseif j>=6 then "South" elseif i>=6 then "East" else "Central"
		local block=group(districts,string.format("%02d-%02d %s",i,j,parks[key] or districtNames[district]))
		block:SetAttribute("District",districtNames[district])
		box(block,"Sidewalk and curbs",x,.12,z,w,.64,d,"stone",concrete,true)
		if parks[key] then
			park(block,i,j,x,z,w,d,parks[key])
		else
			box(block,"Courtyard paving",x,.76,z,w-23,.06,d-23,(district=="Port" and "slate") or "sand",concrete,true)
			local special=key=="4:3" or key=="4:5" or key=="7:7"
			for row=1,2 do
				local front=if row==1 then -1 else 1
				local buildingCount=(district=="West" and (i+j+row)%2==0) and 3 or 2
				local alley=12
				local frontage=(w-30-(buildingCount-1)*alley)/buildingCount
				for col=1,buildingCount do
					local bx=left+15+(col-.5)*frontage+(col-1)*alley
					local bw=frontage*rng:NextNumber(.75,.96)
					local bd=(d/2-22)*rng:NextNumber(.68,.91)
					local bz=(front<0 and north or south)-front*(14+bd/2+rng:NextNumber(0,5))
					local k=(i*7+j*3+row+col)%4
					local wall,accent,style,h
					if district=="Central" then
						style=(k%2==0) and "Tower" or "Deco"
						wall=({"ivory","grey","sand","buff"})[k+1];accent=({"teal","cream","slate","ivory"})[k+1]
						h=rng:NextInteger(77,124)
					elseif district=="Port" then
						style="Warehouse";wall=({"brick","slate","buff","grey"})[k+1];accent="cream";h=rng:NextInteger(19,38)
					elseif district=="West" or district=="South" then
						style="Masonry";wall=({"oldbrick","buff","brick","clay"})[k+1];accent=({"cream","teal","ivory","buff"})[k+1]
						h=rng:NextInteger(28,57)
					else
						style=(k<2) and "Tower" or "Masonry";wall=({"grey","ivory","buff","oldbrick"})[k+1]
						accent=({"teal","slate","cream","ivory"})[k+1];h=rng:NextInteger(48,96)
					end
					if key=="5:3" and row==2 and col==1 then h=153;style="Deco";wall="ivory";accent="brass" end
					if key=="3:4" and row==1 and col==2 then h=137;style="Tower";wall="slate";accent="teal" end
					if special and row==2 and col==1 then
						if key=="4:3" then station(block,bx,bz)
						elseif key=="4:5" then bank(block,bx,bz)
						else waterTower(block,bx,bz) end
					else
						local shop=nil
						if (i+j+row+col)%3==0 and style~="Warehouse" then shop=shopSigns[(i*3+j*7+row+col-1)%#shopSigns+1] end
						local name=string.format("%d %s",i*100+j*10+row*3+col,zNames[j+row-1])
						building(block,name,bx,bz,bw,bd,h,front,style,wall,accent,shop)
						local m=block:FindFirstChild(name)
						if style=="Masonry" and buildingCount==3 then
							roofWedge(m,bx,h+.8,bz-bd/4,bw+1,5.5,bd/2,"slate",false)
							roofWedge(m,bx,h+.8,bz+bd/4,bw+1,5.5,bd/2,"slate",true)
							box(m,"Chimney",bx-bw*.24,h+.8,bz,2.8,7.2,3,"brick",brick,true)
						elseif style=="Warehouse" then
							for kx=-1,1 do
								roofWedge(m,bx+kx*bw*.26,h+.8,bz,bw*.19,4.2,bd*.6,"grey",false)
							end
						end
					end
				end
			end
			for _,k in {-1,1} do
				for _,p in {-1,1} do tree(block,x+p*w*.25,z+k*(d/2-6),.8+rng:NextNumber(0,.12),i+j) end
			end
		end
		for _,k in {-1,1} do streetlamp(block,x+k*(w/2-4.5),z+k*d*.28,k) end
	end
end

local function beam(parent,name,a,b,width,depth,col,solid)
	local v=b-a
	local p=box(parent,name,0,0,0,width,depth,v.Magnitude,col,nil,solid)
	p.CFrame=CFrame.lookAt(origin+(a+b)/2,origin+b)
	return p
end

-- Each setback is finished by a single exposed cap; glazing, ribs and belts have separate face depths.
local skyline={
	{"345 Station Boulevard","Westward Exchange",355,"Glass"},
	{"334 Museum Road","Gramercy Trust",260,"Deco"},
	{"537 Station Boulevard","Meridian State Tower",612,"Spire"},
	{"454 Market Boulevard","Atlas Building",326,"Deco"},
	{"555 Market Boulevard","Harbor Beacon",401,"Beacon"},
}
local function raiseTower(m,spec)
	local base=m:FindFirstChild("Street plinth") or assert(m:FindFirstChild("Building shell"))
	local x,z=base.Position.X-origin.X,base.Position.Z-origin.Z
	local w=m:GetAttribute("TowerSupportWidth") or math.min((base.Size.X-1)*.76,96)
	local d=m:GetAttribute("TowerSupportDepth") or math.min((base.Size.Z-1)*.75,87)
	local y=m:GetAttribute("BuildingHeight")+.8
	local height,style=spec[3],spec[4]
	local col=style=="Spire" and "cream" or style=="Deco" and "buff" or style=="Beacon" and "slate" or "grey"
	local glassCol=style=="Spire" and "darkGlass" or style=="Beacon" and "teal" or "glass"
	m.Name=spec[2];m:SetAttribute("StreetAddress",spec[1]);m:SetAttribute("BuildingHeight",height);m:SetAttribute("Skyscraper",true);m.LevelOfDetail=Enum.ModelLevelOfDetail.SLIM
	for _,p in m:GetChildren() do
		if p.Name=="Lift overrun" or p.Name=="Roof vent" or p.Name=="Crown fin" then p:Destroy();parts-=1 end
	end
	local crown=if style=="Spire" then height*.135 elseif style=="Split" then height*.15 elseif style=="Sail" then height*.11 elseif style=="Beacon" then 20 else 9
	local towerBody=height-crown-y
	local stages=if style=="Spire" then {{.59,1},{.24,.80},{.12,.57},{.05,.36}}
		elseif style=="Deco" then {{.39,1},{.31,.86},{.18,.68},{.12,.51}}
		elseif style=="Sail" then {{.49,1},{.31,.84},{.20,.68}}
		elseif style=="Glass" then {{.81,1},{.19,.79}} else {{.68,1},{.32,.86}}
	local tw,td
	for stage,v in stages do
		tw,td=w*v[2],d*v[2]
		if style=="Sail" and stage>1 then x+=w*.065 end
		local total=towerBody*v[1]
		local sh=total-1.4
		box(m,"Curtain wall",x,y,z,tw,sh,td,glassCol,Enum.Material.SmoothPlastic,true)
		for _,sign in {-1,1} do
			for j=-2,2 do
				local rib=(style=="Glass") and 1.1 or (j==0 and 2.5 or 1.65)
				box(m,"Vertical rib",x+j*tw*.215,y,z+sign*(td/2+.22),rib,sh,1.7,col,concrete)
				box(m,"Side rib",x+sign*(tw/2+.22),y,z+j*td*.215,1.7,sh,rib,col,concrete)
			end
		end
		for level=1,math.floor((sh-3)/10) do
			box(m,"Office floor belt",x,y+level*10,z,tw+3.4,style=="Glass" and .85 or 1.35,td+3.4,col,concrete)
		end
		box(m,"Setback roof",x,y+sh,z,tw+3,1.4,td+3,col,concrete,true)
		y+=total
	end
	if style=="Spire" then
		for n,v in {{.31,.83},{.20,.60},{.14,.38}} do
			local ch=crown*v[1]
			box(m,"Stepped lantern",x,y,z,tw*v[2],ch,td*v[2],n==2 and "teal" or "brass",Enum.Material.Metal,true)
			y+=ch
		end
		post(m,"Spire mast",x,y,z,.82,height-y,"ivory",true)
	elseif style=="Sail" then
		roofWedge(m,x,y,z,tw,crown,td,"blue",false)
	elseif style=="Split" then
		for _,k in {-1,1} do
			local ch=crown*(k<0 and .72 or 1)
			box(m,"Twin lantern",x+k*tw*.24,y,z,tw*.34,ch-1.2,td*.72,glassCol,nil,true)
			box(m,"Lantern cap",x+k*tw*.24,y+ch-1.2,z,tw*.34+1.2,1.2,td*.72+1.2,"brass",concrete,true)
		end
	elseif style=="Beacon" then
		for _,sx in {-1,1} do for _,sz in {-1,1} do
			box(m,"Lantern upright",x+sx*tw*.41,y,z+sz*td*.41,1.8,crown-2,1.8,"brass",nil,true)
		end end
		box(m,"Lantern roof",x,y+crown-2,z,tw*.9,2,td*.9,"brass",Enum.Material.Metal,true)
	else
		box(m,"Mechanical penthouse",x,y,z,tw*.56,crown,td*.55,col,concrete,true)
	end
end
for _,spec in skyline do raiseTower(assert(districts:FindFirstChild(spec[1],true)),spec) end

local function roofTank(m,x,y,z)
	for _,sx in {-1,1} do for _,sz in {-1,1} do box(m,"Tank foot",x+sx*3,y,z+sz*3,.8,4.3,.8,"metal") end end
	post(m,"Cedar tank",x,y+4.3,z,5.6,7.6,"wood",false)
	for _,dy in {5.4,9.6} do post(m,"Iron tank band",x,y+dy,z,5.83,.36,"metal",false) end
	post(m,"Tank lid",x,y+11.9,z,5.84,.72,"slate",false)
end

-- Brownstone terraces share opaque backs and sides. Street-facing windows sit between brick piers and lintels.
local function frontage(block,x,z,w,d,h,front,kind,seed,plainRoof)
	local m=group(block,(kind.." "..seed),true)
	m:SetAttribute("Use",kind);m:SetAttribute("BuildingHeight",h);counts.Buildings+=1
	local glassCol=kind=="Loft" and "darkGlass" or "glass"
	local wall=kind=="Brownstone" and ({"oldbrick","clay","brick","buff"})[seed%4+1]
		or kind=="Warehouse" and ({"slate","brick","buff"})[seed%3+1] or ({"ivory","grey","buff","oldbrick"})[seed%4+1]
	local mat=kind=="Tower" and concrete or brick
	local y=.8;local floors=math.max(2,math.floor((h-2)/10+.5))
	local fz=z+front*(d/2)
	box(m,"Building shell",x,y,z,w,h-1.5,d,wall,mat,true)
	box(m,"Window bays",x,y+2.8,fz+front*.43,w-3,h-5,.76,glassCol)
	for _,side in {-1,1} do
		box(m,"Side window bays",x+side*(w/2+.43),y+3.4,z,.76,h-6,d-3,glassCol)
	end
	local bays=math.max(3,math.floor(w/(kind=="Brownstone" and 10 or 16)))
	for j=0,bays do
		box(m,"Street pier",x+(j/bays-.5)*(w-2),y+1.4,fz+front*.95,kind=="Brownstone" and 3.4 or 1.8,h-2,1.3,wall,mat)
	end
	for _,side in {-1,1} do
		for j=1,3 do box(m,"End pier",x+side*(w/2+.95),y+1.4,z+(j/4-.5)*d,1.3,h-2,2.8,wall,mat) end
	end
	for j=1,floors-1 do
		box(m,"Floor lintel",x,y+j*(h-2)/floors,z,w+4.3,kind=="Brownstone" and 3.3 or 2.3,d+4.3,wall,mat)
	end
	box(m,"Roof coping",x,y+h-1.5,z,w+4.8,1.5,d+4.8,"slate",concrete,true)
	if kind=="Brownstone" then
		for _,offset in {-.28,.24} do
			local dx=x+offset*w
			box(m,"Recessed door",dx,y+2.1,fz+front*1.88,4.6,6.5,.54,"metal")
			for n=1,3 do box(m,"Stoop step",dx,y,fz+front*(2.4+(n-.5)*1.4),6,2.15-(n-1)*.64,1.4,"buff",concrete,true) end
		end
		if seed%2==0 then
			local ex=x+w*.32
			for n=1,math.min(4,floors-1) do
				local by=y+n*(h-2)/floors
				box(m,"Fire escape landing",ex,by,fz+front*4,10,.55,4.3,"metal")
				box(m,"Iron railing",ex,by+2.7,fz+front*6.05,10,.33,.34,"metal")
				for _,k in {-1,1} do box(m,"Railing upright",ex+k*4.7,by,fz+front*6.05,.38,2.9,.38,"metal") end
				beam(m,"Escape stair",Vector3.new(ex-4,by,fz+front*4),Vector3.new(ex+4,by+(h-2)/floors,fz+front*4),1.3,.42,"metal")
			end
		end
	elseif seed%3==0 then
		box(m,"Shop canopy",x,y+8,fz+front*2.2,w*.68,.85,4.8,"teal")
		plaque(m,x,9.5,fz+front*2.3,math.min(29,w*.62),3.1,shopSigns[seed%#shopSigns+1],front,"metal")
	end
	if plainRoof then return m end
	if seed%7==0 and kind~="Warehouse" then
		roofTank(m,x-w*.25,y+h,z+d*.17)
	elseif seed%5==0 and kind=="Brownstone" then
		for _,k in {-1,1} do roofWedge(m,x,y+h,z+k*d/4,w+1.7,6.5,d/2,"slate",k==1) end
		for _,k in {-1,1} do box(m,"Chimney",x+k*w*.32,y+h,z,3,10,3.4,"oldbrick",brick,true) end
	elseif seed%3==0 and kind~="Warehouse" then
		local capH=math.max(4,math.floor(h*.12))
		box(m,"Penthouse",x+w*.13,y+h,z-d*.10,w*.45,capH,d*.4,wall,mat,true)
		box(m,"Penthouse coping",x+w*.13,y+h+capH,z-d*.10,w*.45+2,1,d*.4+2,"slate",concrete,true)
	end
	return m
end

-- Whole-lot complexes keep their pavilions, platforms and loading bays inside the parcel.
local facilities=0
local function bigLot(block,x,z,w,d,seed)
	local outlying=math.abs(x)>3400 or math.abs(z)>3400
	if seed%(outlying and 6 or 11)~=0 then return false end
	-- Mix the lot and type independently: a sixth-lot cadence must still allow all four families.
	local variant=(math.floor(seed/(outlying and 6 or 11))+math.floor(x/190))%4+1
	local use=({"Covered market","Freight depot","Passenger terminal","Terraced offices"})[variant]
	local width=w*(.70+(seed%8)*.018);local depth=d*(.50+(math.floor(seed/7)%6)*.035)
	local front=seed%3==0 and -1 or 1
	local baseH=({23,30,29,43})[variant]+seed%9
	local m=frontage(block,x,z,width,depth,baseH,front,variant==2 and "Warehouse" or "Loft",seed,true)
	m.Name=use.." "..seed;m:SetAttribute("Use",use);m:SetAttribute("ComplexType",use)
	m:SetAttribute("FootprintWidth",width);m:SetAttribute("FootprintDepth",depth);facilities+=1
	local roof=.8+baseH;local fz=z+front*depth/2
	if variant==1 then
		-- A raised clerestory and pitched central roof distinguish the market from its lower shopping wings.
		box(m,"Market clerestory",x,roof,z,width*.76,8,depth*.53,"lightGlass",nil,true)
		for _,k in {-1,1} do roofWedge(m,x,roof+8,z+k*depth*.1325,width*.78,8,depth*.265,"teal",k==1) end
		for _,k in {-1,1} do
			box(m,"Market arcade",x+k*width*.27,8.8,fz+front*5,width*.39,1.3,10,"red",concrete,true)
			for j=-1,1 do post(m,"Arcade column",x+k*width*.27+j*width*.16,.8,fz+front*9,.7,8,"cream",true) end
		end
	elseif variant==2 then
		for j=-2,2 do
			roofWedge(m,x+j*width*.175,roof,z,width*.148,8,depth*.64,"grey",false)
			box(m,"Dock shutter",x+j*width*.17,1.9,fz+front*2.1,width*.097,11,1,"slate",Enum.Material.DiamondPlate)
			box(m,"Loading platform",x+j*width*.17,.8,fz+front*6,width*.13,1.1,9,"grey",concrete,true)
		end
	elseif variant==3 then
		box(m,"Station upper hall",x,roof,z,width*.61,17,depth*.64,"ivory",concrete,true)
		for _,k in {-1,1} do roofWedge(m,x,roof+17,z+k*depth*.16,width*.65,12,depth*.32,"teal",k==1) end
		box(m,"Drop-off canopy",x,12.9,fz+front*9,width*.66,1.5,18,"teal",concrete,true)
		for j=-2,2 do post(m,"Canopy pier",x+j*width*.15,.8,fz+front*15,.85,12.1,"cream",true) end
	else
		local upper=26+seed%39
		box(m,"Office terrace",x,roof,z,width*.70,upper,depth*.69,"glass",nil,true)
		for j=1,math.floor((upper-2)/9) do
			box(m,"Terrace sill",x,roof+9*j,z,width*.70+2,1.2,depth*.69+2,"grey",concrete)
		end
		box(m,"Garden roof",x,roof+upper,z,width*.70+3,1.4,depth*.69+3,"ivory",concrete,true)
		m:SetAttribute("BuildingHeight",baseH+upper+1.4)
		m:SetAttribute("TowerSupportWidth",math.min(148,width*.59));m:SetAttribute("TowerSupportDepth",math.min(129,depth*.57))
	end
	if variant~=4 then
		local extra=({16,8,29})[variant];m:SetAttribute("BuildingHeight",baseH+extra)
	end
	for _,k in {-1,1} do tree(block,x+k*(w/2-10),z-front*d*.31,1.27,seed+k) end
	return true
end

local extended=group(city,"Outer neighborhoods")
local outerParkKeys={["2:4"]="West End Square",["14:6"]="Foundry Green",["6:14"]="Union Gardens",["12:16"]="Harbor Square",["4:11"]="Riverside Gardens"}
local parcels,sharedParkCells=49,0
local function parcelHeight(kind)
	local n=rng:NextNumber()
	if kind=="Brownstone" then
		return if n<.63 then rng:NextInteger(21,52) elseif n<.91 then rng:NextInteger(53,86) else rng:NextInteger(90,139)
	elseif kind=="Warehouse" then
		return if n<.7 then rng:NextInteger(15,36) else rng:NextInteger(38,68)
	elseif kind=="Loft" then
		return if n<.36 then rng:NextInteger(24,48) elseif n<.78 then rng:NextInteger(50,83) else rng:NextInteger(91,146)
	end
	return if n<.26 then rng:NextInteger(28,62) elseif n<.67 then rng:NextInteger(65,105) elseif n<.9 then rng:NextInteger(108,149) else rng:NextInteger(152,194)
end
for i=1,#xs-1 do for j=1,#zs-1 do
	local xa,xb=xs[i],xs[i+1];local za,zb=zs[j],zs[j+1]
	if xa>=-960 and xb<=960 and za>=-960 and zb<=960 then continue end
	local a,b=xa+streetWidth(xa)/2,xb-streetWidth(xb)/2
	local n,s=za+streetWidth(za)/2,zb-streetWidth(zb)/2
	local x,z=(a+b)/2,(n+s)/2;local w,d=b-a,s-n
	if inPark(x,z) then sharedParkCells+=1;continue end
	parcels+=1
	local kind=if za>=1280 and (x>680 or j%3==0) then "Warehouse"
		elseif math.abs(x)>1560 or (z< -960 and math.abs(x)>409) then "Brownstone"
		elseif z>680 then "Loft" else "Tower"
	local district=({Brownstone="West End",Warehouse="Seaport",Loft="SoHo",Tower="Parkside"})[kind]
	if kind=="Brownstone" and x>0 then district="East Village" end
	local key=i..":"..(j-6);local green=outerParkKeys[key]
	local block=group(extended,string.format("%02d-%02d %s",i,j,green or district))
	block:SetAttribute("District",district)
	box(block,"Sidewalk and curbs",x,.12,z,w,.64,d,"stone",concrete,true)
	if green then park(block,i,j,x,z,w,d,green);continue end
	box(block,"Courtyard paving",x,.76,z,w-22,.08,d-22,"sand",concrete,true)
	if bigLot(block,x,z,w,d,i*97+j*61) then continue end
	local perRow=(kind=="Brownstone" and w>=260 and (i+j)%3==0) and 3 or 2
	local lane=12;local lot=(w-26-(perRow-1)*lane)/perRow
	for row=1,2 do for col=1,perRow do
		local front=row==1 and -1 or 1
		local xBuilding=a+13+(col-.5)*lot+(col-1)*lane
		local depth=(d/2-24)*rng:NextNumber(.60,.97)
		local zBuilding=(front<0 and n or s)-front*(13+depth/2)
		local height=parcelHeight(kind)
		local seed=i*91+j*59+row*5+col
		frontage(block,xBuilding,zBuilding,lot*rng:NextNumber(.65,.97),depth,height,front,kind,seed)
	end end
	for _,sign in {-1,1} do
		tree(block,x+sign*(w*.24),z+sign*(d/2-6),.98,(i+j)%6)
		if (i+j)%2==0 then streetlamp(block,x-sign*(w*.32),z+sign*(d/2-4),sign) end
	end
end end
local function pathBetween(m,name,x1,z1,x2,z2,width,top,col)
	local a,b=Vector3.new(x1,top-.13,z1),Vector3.new(x2,top-.13,z2)
	return beam(m,name,a,b,width,.26,col or "path",true)
end
local function ellipse(m,name,x,y,z,rx,rz,h,col,material,solid)
	local p=post(m,name,x,y,z,rx,h,col,solid)
	p.Size=Vector3.new(h,2*rx,2*rz);p.Material=material;return p
end
local big=group(extended,"North Park")
big:SetAttribute("ParkName","North Park");big:SetAttribute("District","Parkside");counts.Parks+=1;parcels+=1
local x0,x1=-409+streetWidth(-409)/2,409-streetWidth(409)/2
local z0,z1=-2110+streetWidth(-2110)/2,-960-streetWidth(-960)/2
local nz=(z0+z1)/2
box(big,"Park sidewalk",0,.12,nz,x1-x0,.64,z1-z0,"stone",concrete,true)
box(big,"North Park lawn",0,.76,nz,x1-x0-16,.22,z1-z0-16,"lawn",grass,true)
-- A walking circuit links the gates, reservoir, Great Lawn and playing fields.
local loop={}
for k=0,39 do local t=k*math.pi*2/40;table.insert(loop,Vector2.new(313*math.cos(t),nz+468*math.sin(t))) end
for k,a in loop do local b=loop[k%#loop+1];pathBetween(big,"Park circuit",a.X,a.Y,b.X,b.Y,13,1.18,"sand") end
for _,f in {{x0,nz,-313,nz},{313,nz,x1,nz},{0,z0,0,nz-468},{0,nz+468,0,z1},{-313,nz,313,nz}} do
	pathBetween(big,"Gate path",f[1],f[2],f[3],f[4],15,1.34)
end
ellipse(big,"Reservoir embankment",0,1.02,nz-219,211,163,.88,"waterEdge",concrete,true)
ellipse(big,"Reservoir",0,1.90,nz-219,202,154,.33,"water",Enum.Material.Glass,false)
ellipse(big,"Great Lawn",-78,1.0,nz+218,151,109,.23,"spring",grass,true)
for base=0,3 do
	local a=base*math.pi/2;local b=(base+1)*math.pi/2
	local p={160+39*math.cos(a),nz+250+39*math.sin(a),160+39*math.cos(b),nz+250+39*math.sin(b)}
	pathBetween(big,"Base path",p[1],p[2],p[3],p[4],4,1.25,"buff")
	box(big,"Base",p[1],1.26,p[2],3.3,.25,3.3,"white")
end
for _,x in {-255,255} do for _,z in {nz-380,nz,nz+380} do bench(big,x,z,false) end end
for k=1,185 do
	local a=rng:NextNumber(0,math.pi*2);local dist=rng:NextNumber(1.06,1.19)
	local tx,tz=313*math.cos(a)*dist,nz+468*math.sin(a)*dist
	if tx>x0+10 and tx<x1-10 and tz>z0+10 and tz<z1-10 and math.abs(tx)>12 and math.abs(tz-nz)>14 then tree(big,tx,tz,rng:NextNumber(.95,1.65),k) end
end
for _,q in {{x0+12,nz+14},{x1-12,nz-14},{16,z1-13},{-16,z0+14}} do
	box(big,"Park gate marker",q[1],.78,q[2],13,5,2,"teal",concrete,true)
	plaque(big,q[1],1.3,q[2]+1.22,12,3.3,"NORTH PARK",1,"teal")
end

local seaWalk=group(edge,"River walks and piers")
tiled(seaWalk,"Hudson walk",-2280,-2264,-5000,5000,.12,.65,"stone",concrete,true)
tiled(seaWalk,"East river walk",2224,2252,-5000,5000,.12,.65,"stone",concrete,true)
for _,zz in {-4905,4905} do
	tiled(seaWalk,"Harbor lawn",-2264,2224,zz-49,zz+49,.12,.24,"lawn",grass,true)
	tiled(seaWalk,"Harbor promenade",-2264,2224,zz-6,zz+6,.36,.35,"path",concrete,true)
	for x=-2180,2150,70 do tree(seaWalk,x,zz+24,1.15,math.floor((x+2200)/70)) end
end
for _,side in {-1,1} do
	local shore=side<0 and -2280 or 2252
	for iz,z in {-2110,-1570,-960,-409,150,960,1570,2110} do
		local pier=group(seaWalk,"Pier "..(side<0 and "W" or "E")..iz,true)
		local width=iz%3==0 and 32 or 19;local length=iz%2==0 and 103 or 85
		local mid=shore+side*length/2
		box(pier,"Pier deck",mid,-.9,z,length,1.65,width,"wood",Enum.Material.WoodPlanks,true)
		for n=1,4 do for _,k in {-1,1} do
			post(pier,"Pier piling",shore+side*(n-.30)*length/4,-15,z+k*(width/2-1.7),.86,18,"wood",true)
		end end
		if iz%2==0 then
			for _,k in {-1,1} do bench(pier,mid,z+k*6,k>0) end
		end
	end
	for z=-4700,4700,110 do
		local x=shore-side*8
		tree(seaWalk,x,z,1.15,math.floor((z+2310)/110))
	end
end
-- A suspension bridge carries the cross street over the eastern channel. Ramps meet the shore pavement.
local bridge=group(edge,"East River Suspension Bridge",true)
local bz=409
local function ramp(xa,ya,xb,yb)
	local p=beam(bridge,"Bridge approach",Vector3.new(xa,ya-.6,bz),Vector3.new(xb,yb-.6,bz),29,1.2,"asphalt",true)
	p.Material=asphalt
end
ramp(2220,.28,2290,14.4);box(bridge,"Bridge deck",2362,13.2,bz,144,1.2,29,"asphalt",asphalt,true);ramp(2434,14.4,2475,.28)
for _,k in {-1,1} do
	local z=bz+12*k
	for _,x in {2290,2434} do
		box(bridge,"Masonry pier",x,-11,z,7.5,74,6.5,"buff",brick,true)
		box(bridge,"Pylon capital",x,62.8,z,8.7,2.5,8,"cream",concrete,true)
	end
	for j=0,11 do
		local t=j/12;local tn=(j+1)/12
		local function cable(t) return Vector3.new(2290+144*t,32+31*(2*t-1)^2,z) end
		beam(bridge,"Suspension cable",cable(t),cable(tn),.93,.93,"metal")
		if j>0 then local v=cable(t);box(bridge,"Steel hanger",v.X,14.4,z,.69,v.Y-14.4,.69,"metal") end
	end
	beam(bridge,"Shore cable",Vector3.new(2229,3,z),Vector3.new(2290,63,z),.93,.93,"metal")
	beam(bridge,"Shore cable",Vector3.new(2434,63,z),Vector3.new(2469,3,z),.93,.93,"metal")
	for _,seg in {{2220,.28,2290,14.4},{2290,14.4,2434,14.4},{2434,14.4,2475,.28}} do
		beam(bridge,"Bridge rail",Vector3.new(seg[1],seg[2]+3,z+k*2),Vector3.new(seg[3],seg[4]+3,z+k*2),.55,.55,"metal",true)
	end
end
for _,x in {2290,2434} do
	box(bridge,"Pylon lintel",x,53,bz,7,5,28,"buff",brick,true)
end
for n=1,39 do
	local z=-4880+n*241
	if math.abs(z-bz)>100 and math.abs(z+681)>100 then frontage(seaWalk,2447,z,37,67,23+n%3*8,1,"Warehouse",10020+n) end
end
local banks=group(city,"River boroughs")
local function sideStreets(area,xx,west)
	local areaName=west and "Hudson Heights" or "Kingsport"
	for _,vertical in {true,false} do
		local along=vertical and zs or xx;local across=vertical and xx or zs
		for i,c in across do
			local street=group(streets,areaName.." "..(vertical and "Avenue " or "Street ")..i)
			for j=1,#along-1 do
				local a,b=along[j]+(vertical and streetWidth(along[j])/2 or 20),along[j+1]-(vertical and streetWidth(along[j+1])/2 or 20)
				local w=vertical and 40 or streetWidth(c)
				roadRect(street,"Carriageway",vertical,c,a,b,w,.13,.15,"asphalt",asphalt,true)
				approach(street,vertical,c,a+5,w);approach(street,vertical,c,b-5,w)
				for _,dir in {-1,1} do
					roadRect(street,"Centerline",vertical,c+dir*.5,a+14,b-14,.42,.30,.08,"yellow")
					local start=(vertical and dir>0) or (not vertical and dir<0)
					local stop=start and a+11 or b-11
					roadRect(street,"Stop bar",vertical,c+dir*w/4,stop-.58,stop+.58,w/2-2,.30,.08,"paint")
				end
			end
		end
	end
	for i,x in xx do for j,z in zs do
		local junction=group(streets,areaName.." junction "..i.."-"..j)
		box(junction,"Intersection",x,.13,z,40,.15,streetWidth(z),"asphalt",asphalt,true)
	end end
	for i=1,#xx-1 do for j=1,#zs-1 do
		local x=(xx[i]+xx[i+1])/2;local n,s=zs[j]+streetWidth(zs[j])/2,zs[j+1]-streetWidth(zs[j+1])/2
		local z=(n+s)/2;local w=xx[i+1]-xx[i]-40;local d=s-n
		local block=group(area,areaName.." "..i.."-"..j);block:SetAttribute("District",areaName);parcels+=1
		box(block,"Sidewalk and curbs",x,.12,z,w,.64,d,"stone",concrete,true)
		if (j==4 or j==12 or j==22) and i==2 then park(block,i,j,x,z,w,d,areaName..(j==4 and " Green" or " Square"));continue end
		box(block,"Courtyard paving",x,.76,z,w-20,.08,d-20,"sand",concrete,true)
		if bigLot(block,x,z,w,d,(west and 13000 or 24000)+i*119+j*67) then continue end
		for row=1,2 do
			local front=row==1 and -1 or 1;local outlying=math.abs(x)>3500 or math.abs(z)>3500;local num=((i+j+row)%(outlying and 2 or 3)==0) and 1 or 2
			for col=1,num do
				local kind=if i==2 and j%4==0 then "Loft" elseif i==3 and j>15 then "Warehouse" elseif (j+row+col)%4==0 then "Tower" else "Brownstone"
				local step=(w-28)/num;local dw=math.min(step*rng:NextNumber(.67,.94),175)
				local dd=(d/2-18)*rng:NextNumber(.63,.96)
				local bx=x+(col-(num+1)/2)*step
				local zz=(front<0 and n or s)-front*(13+dd/2)
				frontage(block,bx,zz,dw,dd,parcelHeight(kind),front,kind,(west and 24100 or 39800)+i*623+j*17+row*3+col)
			end
		end
		for _,k in {-1,1} do tree(block,x+k*w*.32,z+k*(d/2-6),1.13,i+j) end
	end end
end
sideStreets(group(banks,"Hudson Heights"),{-4820,-4380,-3900,-3450,-3150,-2835,-2525},true)
sideStreets(group(banks,"Kingsport"),{2495,2810,3140,3450,3900,4380,4820},false)
-- Road bridges terminate at the edge of each junction. Near-vertical members stay outside the travel lanes.
local function crossing(name,west,z)
	local m=group(edge,name,true)
	local x0,x1=west and -2505 or 2224,west and -2264 or 2475
	local mid=(x0+x1)/2;local a,b=x0+47,x1-47;local y=10
	local function deck(ax,ay,bx,by)
		local p=beam(m,"Bridge approach",Vector3.new(ax,ay-.6,z),Vector3.new(bx,by-.6,z),28,1.2,"asphalt",true)
		p.Material=asphalt
	end
	deck(x0,.28,a,y);box(m,"Bridge deck",mid,y-1.2,z,b-a,1.2,28,"asphalt",asphalt,true);deck(b,y,x1,.28)
	for _,sg in {-1,1} do
		local zz=z+sg*13.4
		for _,xy in {{x0,.28,a,y},{a,y,b,y},{b,y,x1,.28}} do
			beam(m,"Bridge rail",Vector3.new(xy[1],xy[2]+2.6,zz),Vector3.new(xy[3],xy[4]+2.6,zz),.7,.55,"metal",true)
		end
		box(m,"Truss chord",mid,y+16,zz,b-a,1.1,1.1,"teal",nil,true)
		for k=0,7 do
			local xa=a+(b-a)*k/8;local xb=a+(b-a)*(k+1)/8
			beam(m,"Truss web",Vector3.new(xa,y+(k%2)*16,zz),Vector3.new(xb,y+((k+1)%2)*16,zz),1.05,1.05,"teal")
		end
	end
	m:SetAttribute("JunctionA_X",west and -2525 or 2200);m:SetAttribute("JunctionB_X",west and -2240 or 2495);m:SetAttribute("JunctionZ",z)
end
crossing("Hudson Market Bridge",true,-681)
crossing("West Harbor Bridge",true,1570)
crossing("Kingsport Rail Bridge",false,-681)
local firstBridge=edge["East River Suspension Bridge"]
firstBridge:SetAttribute("JunctionA_X",2200);firstBridge:SetAttribute("JunctionB_X",2495);firstBridge:SetAttribute("JunctionZ",409)

-- Choose dispersed sites around six transit and financial centers. Seeded heights taper away from each center.
local candidates={}
for _,container in {extended,banks} do for _,m in container:GetDescendants() do if m:IsA("Model") then
	local p=m:FindFirstChild("Building shell")
	if p and (not m:GetAttribute("ComplexType") or m:GetAttribute("ComplexType")=="Terraced offices") and p.Size.X>=50 and p.Size.Z>=48 then table.insert(candidates,{model=m,p=p.Position-origin}) end
end end end
table.sort(candidates,function(a,b) return a.p.X<b.p.X or (a.p.X==b.p.X and a.p.Z<b.p.Z) end)
local areas={
	{"Battery",150,2770,1120,10,815},{"East River",1410,440,1060,8,615},
	{"West End",-1450,-940,1000,7,535},{"North Park",490,-2380,1030,7,595},
	{"Kingsport",3010,-800,1110,9,690},{"Hudson",-2890,1360,1040,7,490},
	{"Quayside",3880,3500,1230,8,565},{"Westport",-4030,-3080,1170,7,620},
	{"Northgate",2900,-4060,1110,7,575},{"Palisades",-2220,4250,1040,7,570},
	{"Southgate",800,4390,980,6,510},{"University",-1190,-3910,1000,6,505},
}
local towerStyles={"Spire","Glass","Deco","Split","Sail","Beacon"}
local towerNames={"State","Exchange","Trust","Plaza","Sail","Lantern","Crown","Point","Center","Heights","Mercantile","One","Union","Commerce"}
local occupied={}
for _,spec in skyline do local p=districts:FindFirstChild(spec[2],true)["Street plinth"].Position-origin;table.insert(occupied,Vector2.new(p.X,p.Z)) end
for areaIdx,area in areas do
	local options={}
	for _,site in candidates do
		local delta=Vector2.new(site.p.X-area[2],site.p.Z-area[3]).Magnitude
		if delta<area[4] then table.insert(options,{site=site,dist=delta,rank=delta+rng:NextNumber(-260,260)}) end
	end
	table.sort(options,function(a,b) return a.rank<b.rank end)
	local used=0
	for _,o in options do
		local site=o.site;local clear=true
		local horizontal=Vector2.new(site.p.X,site.p.Z)
		for _,v in occupied do if (horizontal-v).Magnitude<385 then clear=false;break end end
		if not clear then continue end
		used+=1;table.insert(occupied,horizontal)
		local style=used==1 and ((areaIdx==1 or areaIdx==4) and "Spire" or "Sail") or towerStyles[(areaIdx+used*5-1)%#towerStyles+1]
		local height=used==1 and area[6] or math.round(223+(area[6]*.85-223)*math.clamp(1-o.dist/area[4],0,1)*rng:NextNumber(.48,1))
		local m=site.model;local spec={m.Name,area[1].." "..towerNames[used],height,style}
		for _,p in m:GetChildren() do
			if p.Name=="Penthouse" or p.Name=="Penthouse coping" or p.Name=="Roof slope" or p.Name=="Chimney" or p.Name=="Tank foot" or p.Name=="Cedar tank" or p.Name=="Iron tank band" or p.Name=="Tank lid" then p:Destroy();parts-=1 end
		end
		table.insert(skyline,spec);raiseTower(m,spec)
		if used>=area[5] then break end
	end
end

-- A few skyline sites use an entire commercial podium. Keep the neighboring tower sightlines open.
local broadSites={}
for _,site in candidates do
	local m=site.model
	if m:GetAttribute("ComplexType")=="Terraced offices" and not m:GetAttribute("Skyscraper") then table.insert(broadSites,site) end
end
table.sort(broadSites,function(a,b)
	local aw,bw=a.model:GetAttribute("FootprintWidth"),b.model:GetAttribute("FootprintWidth")
	if aw~=bw then return aw>bw end
	return a.p.X<b.p.X or (a.p.X==b.p.X and a.p.Z<b.p.Z)
end)
local broadNames={"Grand Central Exchange","Hudson Trade Centre","Waterfront House","Continental Plaza","Riverside Galleria"}
local broadHeights={425,349,289,376,260}
local broadStyles={"Deco","Split","Glass","Sail","Beacon"}
local broadCount=0
for _,site in broadSites do
	local at=Vector2.new(site.p.X,site.p.Z);local clear=true
	for _,v in occupied do if (at-v).Magnitude<420 then clear=false;break end end
	if not clear then continue end
	broadCount+=1;table.insert(occupied,at)
	local spec={site.model.Name,broadNames[broadCount],broadHeights[broadCount],broadStyles[broadCount]}
	table.insert(skyline,spec);raiseTower(site.model,spec)
	if broadCount==#broadNames then break end
end

-- Stands of mature trees frame long views across the reservoir and the playing fields.
for _,clump in {{-222,nz-280},{222,nz-304},{-209,nz-47},{227,nz-59},{-197,nz+120},{245,nz+150},{-172,nz+327},{105,nz+350},{21,nz+58}} do
	for k=1,10 do
		local theta=rng:NextNumber(0,2*math.pi);local r=rng:NextNumber(9,32)
		local tx,tz=clump[1]+math.cos(theta)*r,clump[2]+math.sin(theta)*r
		if ((tx/215)^2+((tz-(nz-219))/168)^2)>1.05 and math.abs(tz-nz)>16 then tree(big,tx,tz,rng:NextNumber(1.27,1.92),k+2) end
	end
end
local pavilion=group(big,"Reservoir terrace",true)
box(pavilion,"Terrace",0,.99,nz-37,47,.55,16,"buff",concrete,true)
for _,k in {-1,1} do for _,x in {-20,-7,7,20} do post(pavilion,"Pergola column",x,1.54,nz-37+k*6,.6,9,"cream",true) end end
for _,k in {-1,1} do box(pavilion,"Timber lintel",0,10.54,nz-37+k*6,45,.9,.9,"wood") end
for x=-22,22,4 do box(pavilion,"Pergola rafter",x,11.44,nz-37,.8,.7,16,"wood") end
for _,k in {-1,1} do pathBetween(big,"Terrace path",k*18,nz-30,k*28,nz-8,7,1.22,"sand") end
-- Double-sided street blades are visible at avatar height throughout the center.
local signs=group(streets,"Street names")
for i=3,6 do for j=3,6 do
	local xx=grid[i]+widths[i]/2+5.8;local zz=grid[j]-widths[j]/2-5.8
	post(signs,"Street sign post",xx,.76,zz,.2,12,"metal",true)
	local ns=box(signs,"Avenue blade",xx,11.45,zz,.22,1.15,8,"teal")
	local ew=box(signs,"Street blade",xx,12.68,zz,9,1.15,.22,"teal")
	label(ns,string.upper(xNames[i]),Enum.NormalId.Right);label(ns,string.upper(xNames[i]),Enum.NormalId.Left)
	label(ew,string.upper(zNames[j]),Enum.NormalId.Front);label(ew,string.upper(zNames[j]),Enum.NormalId.Back)
end end

-- A stone portico identifies the civic building from spawn.
local hall=districts:FindFirstChild("Civic Exchange",true)
local hp=hall["Street plinth"].Position-origin
for dx=-24,24,12 do
	post(hall,"Portico column",hp.X+dx,.8,hp.Z+24,1.25,12.8,"cream",true)
	post(hall,"Column capital",hp.X+dx,13.6,hp.Z+24,1.75,1,"ivory",false)
end
box(hall,"Portico entablature",hp.X,14.6,hp.Z+22.6,57,2.8,8,"cream",concrete,true)
plaque(hall,hp.X,14.86,hp.Z+26.9,35,2.1,"CIVIC EXCHANGE",1,"teal")
local atmos=game:GetService("Lighting"):FindFirstChildOfClass("Atmosphere")
if atmos then atmos.Density=.175 end
-- The exterior face stays on the exact map boundary. Adjacent sides meet edge-to-edge.
local barrier=group(city,"Perimeter wall")
barrier:SetAttribute("HeightStuds",40);barrier:SetAttribute("OuterSpanStuds",10000)
local wallWidth=8
for _,spec in {{"North",true,-1},{"South",true,1},{"West",false,-1},{"East",false,1}} do
	local name,horizontal,sign=spec[1],spec[2],spec[3]
	local side=group(barrier,name);local half=horizontal and 5000 or 5000-wallWidth
	local segmentCount=40;local span=half*2/segmentCount
	local function course(name,u,inset,bottom,length,height,depth,color)
		local cross=sign*(5000-wallWidth/2-inset)
		return box(side,name,horizontal and u or cross,bottom,horizontal and cross or u,horizontal and length or depth,height,horizontal and depth or length,color,concrete,true)
	end
	for i=1,segmentCount do
		local u=-half+(i-.5)*span
		-- The buried footing closes the channel below water level as well.
		course("Footing",u,0,-18,span,18.12,wallWidth,"slate")
		course("Plinth",u,0,.12,span,6,wallWidth,"slate")
		course("Wall panel",u,0,6.12,span,27.5,wallWidth,((i-1)%4==0) and "sand" or "buff")
		course("Marker band",u,0,33.62,span,2.5,wallWidth,"teal")
		course("Parapet",u,0,36.12,span,4,wallWidth,"cream")
		course("Buttress",u,5.24,.12,4.8,36,2.48,"stone")
		if i>1 then course("Expansion joint pier",u-span/2,5.25,-18,3,58.12,2.5,"slate") end
	end
end
city:SetAttribute("LargeComplexCount",facilities)
-- Keep human-scale detail nearby and let Studio generate distant silhouettes for the static skyscrapers.
workspace.StreamingTargetRadius=640

city:SetAttribute("BlockCount",parcels)
city:SetAttribute("SkyscraperCount",#skyline)
city:SetAttribute("ParkCount",counts.Parks)
city:SetAttribute("BuildingCount",counts.Buildings)
city:SetAttribute("PartCount",parts)
city.Parent=workspace
spawn.Transparency=1
for _,d in spawn:GetChildren() do if d:IsA("Decal") or d:IsA("Texture") then d.Transparency=1 end end
return {Buildings=counts.Buildings,Parks=counts.Parks,Parts=parts,Blocks=parcels,ParkParcels=sharedParkCells}
