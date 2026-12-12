-- From repo root, luau tools/tests/XLR8Paths.test.luau
local paths = require("../../src/shared/XLR8Paths")

local function close(a,b)
	assert(math.abs(a-b)<.001, tostring(a).." expected "..tostring(b))
end
local function point(slot,t,x,z,range,ultimate)
	local a,b=paths.offset(slot,t,range,ultimate)
	close(a,x)
	close(b,z)
end

for _,ult in {false,true} do
	local counts = ult and {13,16,18,11} or {11,12,18,9}
	for slot,n in counts do
		assert(paths.count(slot,ult)==n)
		local w=paths.windows[slot]
		assert(w[2] < ({2.88,4.8,3.2,3.6})[slot])
		local beat=(w[2]-w[1])/n
		if slot == 1 then assert(beat < (ult and .215 or .254)) end
		local sum=0
		for i=1,n do
			local t=w[1]+beat*(i-.5)
			local pass,phase=paths.phase(slot,t,ult)
			assert(pass==i)
			close(phase,.5)
			sum+=paths.hitDamage(slot,i,ult)
			local finish=w[1]+beat*i
			if slot==1 then
				for _,d in {3,12,17,28,38} do point(slot,t,0,-d,d,ult) end
			elseif slot==2 then
				point(slot,finish,0,14*i/n,nil,ult)
				point(slot,finish,0,10*i/n,16,ult)
			elseif slot==3 then
				point(slot,t,0,-27,nil,ult)
				point(slot,finish,0,i%2==1 and -54 or 0,nil,ult)
			else
				point(slot,t,0,-18,nil,ult)
				point(slot,finish,0,0,nil,ult)
			end
		end
		assert(sum==(slot==3 and 90 or 72)*(ult and 1.5 or 1))
	end
	for _,slot in {-1,1,2,3,4} do
		local d=slot==1 and (ult and 38 or 28) or nil
		point(slot,-1,0,0,d,ult)
		point(slot,0,0,0,d,ult)
		local prevX,prevZ,turns,crossings=0,0,0,0
		local peak=0
		for sample=1,1440 do
			local t=sample/240
			local x,z=paths.offset(slot,t,d,ult)
			local speed=math.sqrt((x-prevX)^2+(z-prevZ)^2)*240
			peak=math.max(peak,speed)
			assert(speed <= (slot==-1 and 720 or paths.driveLimit),"Drive limit, slot "..slot)
			if slot==2 then
				local r=math.sqrt(x*x+(z+6)^2)
				assert(r+.001>=math.sqrt(prevX^2+(prevZ+6)^2))
				turns+=math.atan2((prevZ+6)*x-prevX*(z+6),prevX*x+(prevZ+6)*(z+6))/(2*math.pi)
			elseif slot==3 and (z < -27) ~= (prevZ < -27) then crossings+=1 end
			prevX,prevZ=x,z
		end
		if slot==2 then close(turns,counts[2]) end
		if slot==3 then assert(crossings==18) end
		print(ult and "Ultimate" or "Base",slot,"peak studs/s",math.round(peak))
	end
	point(-1,.4,0,ult and -176 or -66,nil,ult)
	point(1,2.88,0,-8,12,ult)
end
for slot=0,4 do
	assert(paths.damage(30,false,slot)==30)
	assert(paths.damage(30,true,slot)==(slot==0 and 0 or slot>=3 and 30 or 3))
end
print("Passed both forms, all crossings, speed limits, damage, guard and bypass")
