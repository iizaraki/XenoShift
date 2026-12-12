local Rules = require("../../src/server/TransformationRules")
local count = 0
for name, form in Rules.forms do
	count += 1
	assert(form.duration > 0 and form.reuse >= Rules.recharge)
	local state = Rules.new()
	local start = 1000000
	assert(Rules.charge(state, start) == 1)
	Rules.enter(state, name, start)
	assert(Rules.charge(state, start + form.duration / 2) == 0.5)
	local now = start + form.duration / 2
	Rules.leave(state, now)
	assert(state.name == nil and state.readyAt == now + 45)
	assert(state.cooldown[name] == now + form.reuse / 2)
	local other = name == "XLR8" and "Heatblast" or "XLR8"
	assert(not Rules.available(state, other, now + 44.99))
	assert(Rules.available(state, other, now + 45))
	assert(not Rules.available(state, name, now + 45))
	assert(Rules.available(state, name, state.cooldown[name]))
	Rules.enter(state, other, now + 45)
	assert(Rules.charge(state, now + 45) == 1)
	local finish = now + 45 + Rules.forms[other].duration
	assert(Rules.charge(state, finish + 1) == 0)
	Rules.leave(state, finish)
	assert(state.readyAt == finish + 90)
	assert(Rules.charge(state, finish) == 0)
	assert(Rules.charge(state, finish + 45) == 0.5)
	assert(Rules.charge(state, finish + 180) == 1)
	assert(not Rules.available(state, "Unknown", finish + 180))
end
assert(count == 20 and Rules.forms["Way Big"].duration < 60)
print("Passed watch timing and switching tests for " .. count .. " forms")
