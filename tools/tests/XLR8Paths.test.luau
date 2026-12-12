-- From repo root, luau tools/tests/XLR8Paths.test.luau
local paths = require("../../src/shared/XLR8Paths")
local function point(slot,t,x,z,range,ultimate)
	local a,b=paths.offset(slot,t,range,ultimate)
	assert(math.abs(a-x) < .001 and math.abs(b-z) < .001, "slot " .. slot .. " at " .. t)
end

for _,slot in {-1,1,2,3,4} do
	point(slot,-1,0,0)
	point(slot,0,0,0)
	local prevX,prevZ=0,0
	local seen = {}
	for sample=1,720 do
		local t=sample/120
		local x,z=paths.offset(slot,t,slot==1 and 38 or nil,true)
		assert((x-prevX)^2+(z-prevZ)^2 <= (165/120)^2, "path exceeds drive limit")
		local pass,phase,u=paths.phase(slot,t)
		assert(phase>=0 and phase<=1)
		seen[pass]=true
		if slot==2 then
			local r = math.sqrt(x*x+(z+6)^2)
			assert(math.abs(r-(6+14*u))<.001)
			assert(r+.001>=math.sqrt(prevX^2+(prevZ+6)^2))
		end
		prevX,prevZ=x,z
	end
	assert(#seen==(slot==-1 and 1 or slot==2 and 4 or 3))
end
point(-1,.4,0,-33)
point(-1,.4,0,-44,nil,true)
for _,range in {3,12,17,28,38} do
	for _,t in {.6,1.8,3} do point(1,t,0,-range,range) end
	point(1,3.6,0,4-range,range)
end
for lap=1,4 do
	point(2,lap*1.45,0,lap*3.5)
	point(2,lap*1.45,0,lap*2.5,16)
end
point(3,.65,0,0)
point(3,1.7,0,-54)
point(3,2.75,0,0)
point(3,4,0,-54)
for _,t in {.75,2.25,3.75} do point(4,t,0,-18) end
point(4,4.5,0,0)
for slot=0,4 do
	assert(paths.damage(30,false,slot)==30)
	assert(paths.damage(30,true,slot)==(slot==0 and 0 or slot>=3 and 30 or 3))
end
for i,total in {68,66,76,62} do
	local sum=0
	for _,amount in paths.damageByPass[i] do sum+=amount end
	assert(sum==total)
end
print("Passed launch, three targeted crossings, four expanding laps, rush and hooks, damage, speed and guard checks")
