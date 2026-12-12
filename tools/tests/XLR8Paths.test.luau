-- From repo root, luau tools/tests/XLR8Paths.test.luau
local paths = require("../../src/shared/XLR8Paths")
local function point(slot,t,x,z)
	local a,b=paths.offset(slot,t)
	assert(math.abs(a-x) < .001 and math.abs(b-z) < .001, "slot " .. slot .. " at " .. t)
end
for slot=1,5 do
	point(slot,-1,0,0)
	point(slot,0,0,0)
	local prevX,prevZ=0,0
	for sample=1,60 do
		local x,z=paths.offset(slot,sample/60)
		assert((x-prevX)^2+(z-prevZ)^2 <= 2^2, "path exceeds 120 studs/s")
		if slot==3 then assert(math.abs(x*x+(z+7)^2-49) < .001) end
		prevX,prevZ=x,z
	end
end
point(1,1,0,-14)
point(2,1,0,-24)
point(3,.185,7,-7)
point(3,.37,0,-14)
point(3,.8,0,0)
point(4,13/60,0,0)
point(4,1,0,-42)
point(5,.15,0,0)
point(5,.355,5,-12)
point(5,1,10,0)
for slot=0,5 do
	assert(paths.damage(30,false,slot)==30)
	assert(paths.damage(30,true,slot)==(slot==0 and 0 or slot>=4 and 30 or 3))
end
print("Passed all five paths, speed bounds, guard and bypass checks")
