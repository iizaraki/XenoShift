-- Build the east-side theater district in Studio Edit mode after dress-city.luau.
assert(not game:GetService("RunService"):IsRunning(),"Use Edit mode")
local city=assert(workspace:FindFirstChild("XenoShiftCity"))
local previous=city:FindFirstChild("Xeno Square") or city:FindFirstChild("Times Square")
local rev=city:GetAttribute("BuildRevision")
assert((rev==5 and not previous) or (rev==6 and previous and previous:GetAttribute("BillboardCount")==28),"Expected the landscaped city or its first plaza")
assert(not city:FindFirstChild("City billboards") and city:GetAttribute("BuildingCount")==2614)
local view=assert(city:FindFirstChild("Streetscape"))
local block=assert(city["City blocks"]:FindFirstChild("05-04 Meridian Center"))
local east=assert(city["City blocks"]:FindFirstChild("06-04 Eastgate"))
local remove={}
for _,name in {"544 Station Boulevard","545 Station Boulevard","547 Market Boulevard","548 Market Boulevard","644 Station Boulevard","647 Market Boulevard"} do
	local m=assert(block:FindFirstChild(name) or east:FindFirstChild(name))
	assert(m:GetAttribute("Use") and not m:GetAttribute("ComplexType") and not m:GetAttribute("Skyscraper"))
	remove[m]=true
end
local square=Instance.new("Model")
square.Name="Xeno Square"
local function group(name)
	local m=Instance.new("Model")
	m.Name=name
	m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
	m.Parent=square
	return m
end
local function color(hex) return Color3.fromHex(hex) end
local V=Vector3.new
local C=CFrame.new
local neon=Enum.Material.Neon
local metal=Enum.Material.Metal
local dark="161928"
local white="FFF7DF"
local pink="FE3867"
local aqua="26E6ED"
local gold="FFD763"
local function blockPart(parent,name,cf,w,h,d,hex,material,solid)
	local p=Instance.new("Part")
	p.Name=name
	p.Anchored=true
	p.CanTouch=false
	p.CanCollide=solid==true
	p.CanQuery=p.CanCollide
	p.CastShadow=solid==true
	p.Size=V(w,h,d)
	p.CFrame=cf
	p.Color=color(hex)
	p.Material=material or metal
	p.Parent=parent
	return p
end
local function flood(parent,face,hex,brightness,reach)
	local light=Instance.new("SurfaceLight")
	light.Face=face
	light.Color=color(hex)
	light.Angle=128
	light.Brightness=brightness
	light.Range=reach
	light.Shadows=false
	light.Parent=parent
end
local function frame(parent,x,y,w,h,hex,angle,round)
	local f=Instance.new("Frame")
	f.BorderSizePixel=0
	f.AnchorPoint=Vector2.new(.5,.5)
	f.Size=UDim2.fromScale(w,h)
	f.Position=UDim2.fromScale(x,y)
	f.BackgroundColor3=color(hex)
	f.Rotation=angle or 0
	if round then
		local u=Instance.new("UICorner")
		u.CornerRadius=UDim.new(round,0)
		u.Parent=f
	end
	f.Parent=parent
	return f
end
local function gradient(f,a,b,rot)
	local g=Instance.new("UIGradient")
	g.Rotation=rot or 90
	g.Color=ColorSequence.new(color(a),color(b))
	f.BackgroundColor3=Color3.new(1,1,1)
	g.Parent=f
end
local function word(parent,str,x,y,w,h,hex,font)
	local label=Instance.new("TextLabel")
	label.AnchorPoint=Vector2.new(.5,.5)
	label.Position=UDim2.fromScale(x,y)
	label.Size=UDim2.fromScale(w,h)
	label.BackgroundTransparency=1
	label.Font=font or Enum.Font.GothamBlack
	label.Text=str
	label.TextScaled=true
	label.TextColor3=color(hex)
	label.Parent=parent
	return label
end
local function screen(p,w,h,brightness)
	local gui=Instance.new("SurfaceGui")
	gui.Name="Billboard artwork"
	gui.Face=Enum.NormalId.Front
	gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
	local scale=math.min(26,510/math.max(w,h))
	gui.CanvasSize=Vector2.new(math.floor(w*scale),math.floor(h*scale))
	gui.LightInfluence=0
	gui.Brightness=brightness or 1.45
	gui.MaxDistance=1000
	gui.ClipsDescendants=true
	gui.Parent=p
	local f=frame(gui,.5,.5,1,1,dark)
	f.ClipsDescendants=true
	return f
end
local function billboard(parent,cf,w,h,rim,lit)
	local box=blockPart(parent,"LED cabinet",cf,w+1.02,h+1.02,1.14,dark,metal)
	blockPart(parent,"Illuminated trim",cf*C(0,0,-.62),w+.43,h+.43,.15,rim,neon)
	local panel=blockPart(parent,"Video wall",cf*C(0,0,-.76),w,h,.18,dark)
	if lit then flood(box,Enum.NormalId.Front,rim,.74,29) end
	return screen(panel,w,h)
end
local function rays(f,tint)
	for i=0,6 do frame(f,.08+.155*i,.51,.065,1.44,tint,28) end
end
local function citrus(f)
	gradient(f,"FF9A20","E6380E",40)
	rays(f,"FB7C13")
	frame(f,.65,.48,.61,.79,"FFE081",0,.5)
	local can=frame(f,.65,.5,.285,.76,"FF4E15",13,.115)
	gradient(can,"D73810","FF8628",5)
	for _,y in {.028,.972} do frame(can,.5,y,.88,.05,"F4EAC6",0,.45) end
	frame(can,.50,.46,.88,.46,"FBF7C7",0,.5)
	word(can,"POP",.5,.45,.85,.27,"DF3517",Enum.Font.FredokaOne)
	word(can,"SODA",.5,.63,.74,.086,"A11D1E")
	word(f,"CITRUS",.252,.32,.42,.24,"FFF6D2")
	word(f,"POP!",.237,.55,.41,.34,"FFF6D2",Enum.Font.FredokaOne)
	word(f,"ORANGE  •  01",.239,.77,.35,.078,"7E220F")
end
local function vinyl(f)
	gradient(f,"271458","CB2068",68)
	for i=0,5 do frame(f,.68,.40,.76-i*.085,.72-i*.08,i%2==0 and "180F33" or "36204E",0,.5) end
	frame(f,.68,.4,.19,.18,"FA4674",0,.5)
	frame(f,.68,.4,.035,.034,"F2CB7D",0,.5)
	word(f,"STEREO",.39,.68,.73,.24,"FFD657")
	word(f,"NIGHTS",.39,.86,.73,.21,"FFFFFF")
	word(f,"LIVE   /   8 PM",.24,.105,.39,.08,"FFE2A8")
end
local function moon(f)
	gradient(f,"0B1855","904DD2",110)
	frame(f,.52,.34,.71,.48,"86ECFF",0,.5)
	frame(f,.67,.267,.60,.39,"2C227B",0,.5)
	for i=1,16 do
		local x=(i*37%93)*.01
		local y=.64-(i*17%47)*.004
		frame(f,x,y,.091,.35,i%2==1 and "272467" or "161F51")
	end
	frame(f,.5,.87,1,.31,"111638")
	word(f,"LUNA",.5,.792,.91,.154,"EFFFFB")
	word(f,"THE MUSICAL",.5,.937,.8,.062,"8ADFE7")
end
local function sprint(f)
	gradient(f,"DE1350","641791",52)
	for n=1,5 do
		frame(f,n*.21,.34,.13,.57,n%2==0 and "FE4B60" or "FF937B",-37)
	end
	word(f,"RUSH",.5,.68,.94,.36,"FFFFFF")
	word(f,"CITY  RUN  CLUB",.5,.903,.76,.085,"FFE192")
end
local function horizon(f)
	gradient(f,"036968","27DAC6",120)
	frame(f,.59,.43,.57,.72,"FFF5C9",0,.5)
	for j=0,2 do
		frame(f,.35+j*.19,.86,.34,.68,({"164750","0F4254","142E4C"})[j+1],45)
	end
	word(f,"SUMMIT",.5,.2,.9,.28,"142E4C")
	word(f,"OUTDOOR  GOODS",.5,.88,.78,.087,"D2FFDF")
end
local function arcade(f)
	gradient(f,"041D3B","173474",65)
	for i=1,8 do frame(f,.5,.1*i,1,.008,"3F62A2") end
	for i=1,4 do
		local x=.18*i+.02
		frame(f,x,.36,.21,.21,"46E6E5",45)
		frame(f,x,.36,.14,.14,"133065",45)
	end
	word(f,"PIXEL",.50,.66,.85,.25,"FFF34A",Enum.Font.Arcade)
	word(f,"ARCADE",.50,.86,.86,.113,"F576AC",Enum.Font.Arcade)
end
local function logo(f)
	gradient(f,"09171D","074536",60)
	for i=1,11 do
		frame(f,.5,.39,.73-i*.048,.48-i*.032,i%2==1 and "167557" or "0C2C31",45)
	end
	for _,k in {-1,1} do frame(f,.5,.39,.137,.53,"BBFF38",k*36,.085) end
	word(f,"XENO",.5,.756,.89,.174,"EDFFDB")
	word(f,"SHIFT",.5,.901,.89,.17,"BCFF36")
end
local function towerBanner(f,str,background,ink)
	f.BackgroundColor3=color(background)
	local n=#str
	for i=1,n do word(f,str:sub(i,i),.5,.05+(i-.5)*.90/n,.82,.93/n,ink) end
end
local function marquee(m,cf,w,text,accent)
	blockPart(m,"Theater awning",cf*C(0,-.43,1.4),w+1,1.1,4.1,dark,metal)
	local panel=billboard(m,cf,w,4.6,accent,true)
	panel.BackgroundColor3=color("181528")
	word(panel,text,.5,.5,.9,.7,white)
	for _,k in {-1,1} do
		for i=0,math.floor(w/2.2) do
			local p=blockPart(m,"Marquee bulb",cf*C(-w*.5+i*2.2,k*2.5,-.87),.38,.38,.38,gold,neon)
			p.Shape=Enum.PartType.Ball
		end
	end
end
local function cylinder(m,name,x,y,z,height,diameter,tint,material,solid)
	local p=blockPart(m,name,C(x,y+height/2,z)*CFrame.Angles(0,0,math.pi/2),height,diameter,diameter,tint,material,solid)
	p.Shape=Enum.PartType.Cylinder
	return p
end

local function coffee(f)
	gradient(f,"4C1612","B64D22",130)
	for i=1,3 do frame(f,.26+i*.06,.17,.018,.17,"FFC586",15,.5) end
	frame(f,.55,.46,.2,.27,"FFE4BC",0,.5)
	frame(f,.55,.46,.13,.16,"76321D",0,.5)
	frame(f,.365,.464,.393,.38,"FFEAD0",0,.33)
	frame(f,.366,.303,.361,.085,"3A180C",0,.5)
	word(f,"BEAN & CO.",.5,.8,.93,.25,"FFE1AF",Enum.Font.Garamond)
end
local function flight(f)
	gradient(f,"053B86","27BFD1",72)
	frame(f,.78,.33,.27,.42,"FFEBB6",0,.5)
	for i=1,3 do frame(f,.36,.43+.07*i,.94,.025,"7DDDEC",-19) end
	frame(f,.66,.377,.26,.07,white,-19,.5)
	frame(f,.653,.377,.054,.328,white,-37)
	word(f,"BLUE AIR",.34,.246,.58,.29,"FFFFFF")
	word(f,"FLY   THE   COAST",.56,.82,.77,.13,"E1FFF8")
end
local function garden(f)
	gradient(f,"0D4B40","146C57",30)
	for i=0,7 do
		local a=i*math.pi/4
		frame(f,.75+.156*math.cos(a),.5+.246*math.sin(a),.257,.186,"FFB1AF",i*45,.5)
	end
	frame(f,.75,.5,.156,.25,"FFCA45",0,.5)
	word(f,"IN",.24,.32,.27,.24,"F9EAC9")
	word(f,"BLOOM",.277,.55,.51,.27,"F9EAC9")
	word(f,"CITY  GARDENS",.27,.76,.43,.096,"F9B9C1")
end

-- Two public spaces on opposite sides of the existing avenue.
local function pave(name,x,w)
	local p=group(name)
	blockPart(p,"Granite promenade",C(x,.92,0),w,.2,212,"83818B",Enum.Material.Pavement,true)
	for _,k in {-1,1} do
		local dx=(w/2-8)*k
		blockPart(p,"Granite edging",C(x+dx,1.044,0),1.82,.06,201,"393E51")
		blockPart(p,"Brass trim",C(x+dx-k*1.68,1.045,0),.36,.06,198,"F7CE86")
		blockPart(p,"Granite edging",C(x,1.044,k*100),w-14,.06,1.82,"393E51")
		blockPart(p,"Brass trim",C(x,1.045,k*98.32),w-18,.06,.36,"F7CE86")
	end
	for j=-6,6 do
		blockPart(p,"Paver joint",C(x,1.03,15*j),w-21,.038,.19,"616372")
	end
	for j=-math.floor((w-20)/30),math.floor((w-20)/30) do
		blockPart(p,"Paver joint",C(x+15*j,1.034,0),.19,.038,195,"636573")
	end
	return p
end
local main=pave("Broadway pedestrian plaza",284,192)
local annex=pave("Theater promenade",497,122)
-- Compass rose and brass inlays underfoot. No collision on the mosaic.
for i,spec in {{76,"333949"},{73,"DFBC82"},{72,"494A60"},{63,"EBCC9A"},{61,"393744"}} do
	cylinder(main,"Compass ring",278,1.04+.026*i,0,.06,spec[1],spec[2],Enum.Material.Slate)
end
for i=1,32 do
	local cf=C(278,1.216,0)*CFrame.Angles(0,i*math.pi/16,0)
	blockPart(main,"Rose inlay",cf*C(0,0,33.65),i%4==0 and 1.2 or .5,.05,i%4==0 and 3.7 or 1.65,"F6CE82")
end
for _,k in {-1,1} do
	blockPart(main,"X inlay",C(278,1.24+k*.012,0)*CFrame.Angles(0,k*.62,0),6,.06,43,"F1DBA8",Enum.Material.Marble)
end
local steps=group("Red glass steps")
for j=1,18 do
	local z=-55-(j-.5)*2.15
	local h=j*.65
	local w=49+j*1.04
	blockPart(steps,"Red step",C(277,1.02+h/2,z),w,h,2.15,"B91333",Enum.Material.SmoothPlastic,true)
	blockPart(steps,"Glowing nosing",C(277,.91+h,z+1.10),w-.14,.14,.095,"FF244F",neon)
	for _,k in {-1,1} do
		blockPart(steps,"Step cheek",C(277+k*w/2,2.04+h/2,z),.55,h+2,2.15,"602033",metal,true)
	end
end
blockPart(steps,"Stair back",C(277,8.07,-94.1),68.65,14.1,1.12,"261833",metal,true)
blockPart(steps,"Top rail",C(277,15.32,-94.1),69,.42,.81,pink,neon)
local stairFace=billboard(steps,C(277,8.4,-95.3),61,8.55,pink,true)
word(stairFace,"XENO   SQUARE",.5,.5,.91,.82,white)

local stage=group("One Xeno Square")
local front=CFrame.lookAt(V(341,0,0),V(340,0,0))
blockPart(stage,"Landmark core",front*C(0,78.5,14),43,155,28,"20223A",metal,true)
for _,k in {-1,1} do
	for j=0,2 do
		blockPart(stage,"Luminous fin",front*C(k*(21.9-j*1.35),78,3+j*10),1.05,154,5,j==1 and aqua or pink,neon)
	end
	local side=CFrame.lookAt(V(355,78,k*21.5),V(355,78,k*22))
	local banner=billboard(stage,side*C(0,0,-2.8),21,124,aqua,false)
	towerBanner(banner,"BROADWAY","082437","5AF2FE")
	for i=0,13 do
		blockPart(stage,"Stepped trim",side*C(0,68-i*10,-.83),28,.84,1.69,"394052")
	end
end
local title=billboard(stage,front*C(0,25,-1.8),47,34,"FF3456",true)
gradient(title,"DC0738","870A3E",95)
word(title,"XENO",.5,.30,.91,.43,white)
word(title,"SQUARE",.5,.714,.93,.378,white)
logo(billboard(stage,front*C(0,86,-1.6),43,81,"AEFF3C",true))
local tap=billboard(stage,front*C(0,141,-1.45),42,23,aqua,false)
tap.BackgroundColor3=color("101638")
word(tap,"ONE",.5,.37,.92,.57,white)
word(tap,"BROADWAY",.5,.79,.93,.24,aqua)
local base=billboard(stage,front*C(0,4.02,-1.47),44,4.82,gold,false)
word(base,"★    MERIDIAN    •    NEW YORK    ★",.5,.5,.92,.75,gold)
local back=CFrame.lookAt(V(369,0,0),V(370,0,0))
for _,k in {-1,1} do
	blockPart(stage,"Backlit rail",back*C(19*k,78,-.45),.81,150,1,aqua,neon)
end
for j=1,19 do
	blockPart(stage,"Steel grille",back*C(0,j*7.77,-.4),36,.92,1,"42465B")
end
moon(billboard(stage,back*C(0,65,-2),35,79,"D899F8",true))
for j=1,4 do blockPart(stage,"Crown",front*C(0,154.5+j*3,14),46-j*7,3,29-j*4,j%2==0 and aqua or dark,j%2==0 and neon or metal) end
cylinder(stage,"Ball mast",355,168,0,39,1.13,"B8B6C2",metal,true)
local ball=blockPart(stage,"Crystal ball",C(355,192,0),16,16,16,"49CEC6",neon)
ball.Shape=Enum.PartType.Ball
for i=-3,3 do
	local delta=i*2.19
	cylinder(stage,"Crystal band",355,192+delta,0,.39,math.sqrt(8^2-delta^2)*2+.49,white,neon)
end

-- The east block has two active theater frontages, with a walk between the buildings.
for index,show in {
	{"645 Station Boulevard","ORPHEUM    •    LIVE",pink,vinyl,"SHOWS"},
	{"648 Market Boulevard","EAST SIDE ARCADE",aqua,arcade,"PLAY"},
} do
	local base=east[show[1]]["Ground floor"]
	local pos=base.Position-V(base.Size.X/2,base.Position.Y,0)
	local m=group(show[2])
	local facing=CFrame.lookAt(pos,pos-V(1,0,0))
	local w=base.Size.Z-3.5
	local h=index==1 and 53 or 40
	for _,k in {-1,1} do
		blockPart(m,"Steel frame",facing*C(k*(w/2-1),h/2+8,-1.22),.82,h+16,1.4,dark)
	end
	blockPart(m,"Box office",facing*C(0,5.3,-.66),w,9.1,1.15,dark)
	for n=0,8 do
		local dx=(n-4)*w/9
		blockPart(m,"Lobby glass",facing*C(dx,5.1,-1.37),w/9-.65,7.5,.24,"173851",Enum.Material.Glass)
		blockPart(m,"Lobby light",facing*C(dx,8.95,-1.52),w/9-.72,.25,.24,show[3],neon)
		if n>=3 and n<=5 then blockPart(m,"Door pull",facing*C(dx+1.5,4.8,-1.67),.2,2.45,.21,gold) end
	end
	marquee(m,facing*C(0,11.93,-3.47),w,show[2],show[3])
	show[4](billboard(m,facing*C(-8,16+h/2,-2.07),w-16,h,show[3],true))
	local side=billboard(m,facing*C((w-14)/2,16+h/2,-2.07),14,h,aqua,false)
	towerBanner(side,show[5],index==1 and "BA163F" or "372186",white)
end
local function botanical(m,name,x,y,z,h)
	local plant=assert(view:FindFirstChild(name,true)):Clone()
	plant:ScaleTo(plant:GetScale()*h/plant:GetExtentsSize().Y)
	plant:PivotTo(C(x,y,z)*CFrame.Angles(0,(x*7+z)*.74,0))
	plant.Parent=m
end
local function planter(x,z,tree)
	local p=group("Broadway planter")
	cylinder(p,"Blackened steel bowl",x,1.02,z,2.14,11.2,"292E3D",metal,true)
	cylinder(p,"Bronze lip",x,3.16,z,.17,11.52,"CEA069",metal,true)
	cylinder(p,"Topsoil",x,3.33,z,.13,10.8,"523E38",Enum.Material.Ground)
	botanical(p,tree and "Maple" or "Shrub",x,3.15,z,tree and 19+(x%5) or 3.6)
	for j=1,6 do
		local a=j*math.pi/3
		botanical(p,j%2==0 and "Salvia" or "Hydrangea",x+3.7*math.cos(a),3.29,z+3.7*math.sin(a),2.4)
	end
end
local function lighting(x,z)
	local lamp=view:FindFirstChild("Garden lantern",true):Clone()
	lamp:PivotTo(C(x,7.495,z)*lamp:GetPivot().Rotation)
	lamp.Parent=square
end
local function cafe(x,z,accent)
	local m=group("Sidewalk cafe")
	cylinder(m,"Foot",x,1.02,z,.26,2.8,"31323E")
	cylinder(m,"Pedestal",x,1.26,z,2.27,.4,"323B44")
	cylinder(m,"Table",x,3.53,z,.32,4.9,accent,metal,true)
	cylinder(m,"Parasol post",x,3.8,z,5.82,.21,"E1E0D7")
	for i=1,4 do cylinder(m,"Sun shade",x,8.72+i*.32,z,.34,12.6-i*2.06,accent,Enum.Material.Fabric) end
	for _,k in {-1,1} do
		local cf=C(x+3.95*k,1.02,z)*CFrame.Angles(0,math.pi/2*k,0)
		blockPart(m,"Chair seat",cf*C(0,1.55,0),2.1,.28,2.04,accent)
		blockPart(m,"Chair back",cf*C(0,2.58,1),2.14,2.18,.25,accent)
		for _,j in {-1,1} do blockPart(m,"Chair base",cf*C(j*.78,.73,0),.16,1.5,1.61,dark) end
	end
end
for _,k in {-1,1} do
	for _,x in {211,354,452,525} do
		planter(x,k*83,true)
		lighting(x,k*68)
	end
	for _,x in {202,359,451,534} do
		planter(x,k*36,false)
		lighting(x,k*22)
	end
	for _,x in {236,322,475,504} do
		cafe(x,k*47,x%2==0 and "C71D39" or "168988")
	end
	for _,x in {212,341,474,503} do
		local bench=view:FindFirstChild("Promenade bench",true):Clone()
		bench:PivotTo(C(x,2.846,k*57)*CFrame.Angles(0,k>0 and 0 or math.pi,0))
		bench.Parent=square
	end
end
-- A low concessions pavilion balances the bleachers without obstructing the avenue.
local booth=group("Broadway ticket pavilion")
local boothCF=C(277,0,81)
blockPart(booth,"Pavilion",boothCF*C(0,6.83,0),41,11.62,17,"242237",metal,true)
blockPart(booth,"Flat canopy",boothCF*C(0,12.55,0),48,.83,25,"302638",metal,true)
blockPart(booth,"Luminous cornice",boothCF*C(0,13.15,0),48.6,.52,25.6,gold,neon)
for _,k in {-1,1} do
	local face=boothCF*CFrame.Angles(0,k>0 and 0 or math.pi,0)
	for i=-2,2 do
		blockPart(booth,"Ticket window",face*C(7.8*i,6.5,-8.6),7.2,6.6,.34,"325169",Enum.Material.Glass)
		blockPart(booth,"Ticket counter",face*C(7.8*i,3.45,-9),7.6,.4,1.5,"AE6F4D",Enum.Material.Wood)
		blockPart(booth,"Booth light",face*C(7.8*i,9.52,-8.9),7.12,.33,.42,gold,neon)
	end
	local display=billboard(booth,face*C(0,13,-12.9),44,5.4,pink,true)
	word(display,"BROADWAY   •   TICKETS",.5,.48,.95,.73,white)
end
for _,x in {242,312} do
	for _,z in {69,90} do
		planter(x,z,false)
		lighting(x+math.sign(277-x)*8,z)
	end
end

-- Aim low-glare floodlights into the gathering areas. Follow the same dusk clock as the park lights.
blockPart(booth,"Standing seam cap",boothCF*C(0,13.55,0),48.85,.35,25.9,"343044",metal,true)
for i=-5,5 do
	blockPart(booth,"Seam",boothCF*C(4*i,13.78,0),.14,.2,25.7,"504659")
end
local function mast(x,z,tx,tz,hex)
	local m=group("Plaza floodlight")
	cylinder(m,"Fluted base",x,1.02,z,3,1.67,"383749",metal,true)
	cylinder(m,"Lamp post",x,4,z,22,.59,"313644",metal,true)
	cylinder(m,"Brass collar",x,24.71,z,.33,.92,"DAAC69")
	local cf=CFrame.lookAt(V(x,26,z),V(tx,1,tz))
	blockPart(m,"Hood",cf,4,1.79,1.1,"27283C")
	local lens=blockPart(m,"Flood lens",cf*C(0,0,-.63),3.77,1.49,.22,"D4DCD6",Enum.Material.SmoothPlastic)
	local light=Instance.new("SpotLight")
	light.Face=Enum.NormalId.Front
	light.Color=color(hex)
	light.Angle=85
	light.Range=60
	light.Brightness=3.65
	light.Shadows=false
	light.Enabled=false
	light:AddTag("XenoShiftCityLamp")
	light.Parent=lens
end
mast(242,-35,269,-6,"F3DEFF")
mast(315,35,287,4,"FFDDA8")
mast(317,-56,290,-72,"FF9895")
mast(228,-55,260,-75,"FFACAC")
mast(463,-30,488,-3,"FFE5CB")
mast(527,30,504,6,"AFDDFF")

-- Distribute a single ad per selected facade. Reserve approaches, then fill large gaps
-- in the city with a seeded, spacing-limited selection of commercial buildings.
local boards=Instance.new("Model")
boards.Name="City billboards"
local campaigns={flight,citrus,moon,sprint,garden,arcade,vinyl,horizon,coffee}
local trims={aqua,gold,"B789FF",pink,"FDABBD",aqua,pink,"62D5A6",gold}
local sites={}
local districts={}
local function mount(building,side,id)
	local base=building:FindFirstChild("Ground floor") or building["Building shell"]
	local dx,dz=side.X,side.Z
	local center=base.Position
	local anchor=V(center.X+dx*base.Size.X/2,0,center.Z+dz*base.Size.Z/2)
	local w=math.min(79,(dx==0 and base.Size.X or base.Size.Z)*.82)
	local top=base.Position.Y+base.Size.Y*.5
	for _,part in building:GetChildren() do
		if part.Name=="Glazed facade" and math.abs(part.Size.X-base.Size.X)<1 then
			top=math.max(top,part.Position.Y+part.Size.Y*.5)
		end
	end
	local available=math.min(105,building:GetAttribute("BuildingHeight")*.77,top-2)-14
	assert(available>10,building.Name)
	local h=math.min(w*(id==3 and 1.17 or id==7 and 1 or .63),available)
	w=math.min(w,h*2.12)
	local y=14+h/2+math.min((available-h)*.46,22)
	local cf=CFrame.lookAt(anchor,anchor+side)*C(0,y,-2.35)
	local m=group(building.Name.." billboard")
	m.Parent=boards
	m:SetAttribute("Address",building:GetFullName())
	m:SetAttribute("Campaign",id)
	for _,k in {-1,1} do
		blockPart(m,"Wall bracket",cf*C(k*w*.38,0,1.5),1.33,h*.95,2.64,"253542")
	end
	campaigns[id](billboard(m,cf,w,h,trims[id],false))
	districts[building.Parent.Name]=true
	table.insert(sites,V(center.X,0,center.Z))
end
local approaches={
	{"Meridian State Tower",V(0,0,1),1},
	{"Harbor Beacon",V(0,0,-1),2},
	{"438 Station Boulevard",V(1,0,0),3},
	{"455 Market Boulevard",V(1,0,0),4},
	{"637 Station Boulevard",V(0,0,1),5},
	{"535 Museum Road",V(0,0,-1),9},
}
for _,spec in approaches do mount(assert(city["City blocks"]:FindFirstChild(spec[1],true)),spec[2],spec[3]) end
local candidates={}
for _,b in city:GetDescendants() do
	if not b:IsA("Model") or not b:GetAttribute("Use") then continue end
	local base=b:FindFirstChild("Ground floor") or b:FindFirstChild("Building shell")
	if remove[b] or b.Parent==east or b:GetAttribute("ComplexType") or not base or not b.Parent:FindFirstChild("Sidewalk and curbs") then continue end
	local k=b:GetAttribute("Use")
	if k=="Brownstone" or k=="Walk-in bank" or b:GetAttribute("BuildingHeight")<37 then continue end
	local pt=V(base.Position.X,0,base.Position.Z)
	local rank=math.floor(pt.X*47+pt.Z*71)
	table.insert(candidates,{model=b,p=pt,weight=Random.new(rank):NextNumber()})
end
table.sort(candidates,function(a,b)
	if a.weight==b.weight then return a.model:GetFullName()<b.model:GetFullName() end
	return a.weight<b.weight
end)
for _,candidate in candidates do
	local pt=candidate.p
	local clearance=pt.Magnitude<1550 and 348 or 590
	local ok=true
	for _,other in sites do
		if (other-pt).Magnitude<clearance then ok=false;break end
	end
	if not ok then continue end
	local b=candidate.model
	local offset=pt-b.Parent["Sidewalk and curbs"].Position
	local side=if math.abs(offset.X)>.1 and (#sites%3==0 or math.abs(offset.Z)<.1)
		then V(math.sign(offset.X),0,0) else V(0,0,math.sign(offset.Z))
	if side.Magnitude>0 then mount(b,side,1+(#sites*5)%#campaigns) end
end
local blocks=0
for _ in districts do blocks+=1 end
boards:SetAttribute("BlockCount",blocks)
boards:SetAttribute("BillboardCount",#sites)
assert(blocks>80,"Insufficient sites")
local panels=0
for _,obj in square:GetDescendants() do if obj:IsA("SurfaceGui") then panels+=1 end end
square:SetAttribute("BillboardCount",panels)
local surfaces={["Glazed facade"]=true,["Curtain wall"]=true,["Window bays"]=true,["Side window bays"]=true,["Clerestory"]=true,["Arched bay"]=true}
-- All replacements are staged before the original six lots are cleared.
if previous then previous:Destroy() end
for old in remove do old:Destroy() end
square.Parent=city
boards.Parent=city
local parts,windows,buildings=0,0,0
for _,obj in city:GetDescendants() do
	if obj:IsA("BasePart") then
		parts+=1
		if surfaces[obj.Name] and obj.Parent:GetAttribute("Use") then
			obj:AddTag("XenoShiftWindowWall")
			windows+=1
		end
	elseif obj:IsA("Model") and obj:GetAttribute("Use") then buildings+=1 end
end
for _,obj in city:GetDescendants() do
	if obj:IsA("Light") and (obj:HasTag("XenoShiftCityLamp") or obj:IsDescendantOf(square)) then
		if not obj:HasTag("XenoShiftCityLamp") then obj:AddTag("XenoShiftSignLight") end
		obj:SetAttribute("NightBrightness",obj.Brightness)
		obj.Enabled=false
	end
end
city:SetAttribute("BuildingCount",buildings)
city:SetAttribute("PartCount",parts)
city:SetAttribute("BuildRevision",7)
return {PlazaDisplays=panels,StreetBillboards=#sites,Blocks=blocks,Facades=windows,Parts=parts,Buildings=buildings}
