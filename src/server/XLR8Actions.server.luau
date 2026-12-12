-- Only admitted actions reach the movement and hit resolver.
local Combat = require(script.Parent:WaitForChild("XLR8Combat"))
local Players = game:GetService("Players")
local Replicated = game:GetService("ReplicatedStorage")
local remote = Instance.new("RemoteEvent")
remote.Name = "XLR8Input"
local moves = {"PassingStrike", "VortexRun", "RedlineRush", "SkidSweep"}
local punches = {20, 23, 27}
local kit = require(Replicated:WaitForChild("HudKits")).XLR8
local sessions = {}
local function now()
	return workspace:GetServerTimeNow()
end

local function speed(p, s)
	if sessions[p] ~= s or p:GetAttribute("ActiveAlien") ~= "XLR8" then return end
	local boosted = p:GetAttribute("UltimateActive")
	local base = boosted and 48 or p:GetAttribute("FormSpeed") or 36
	local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.WalkSpeed = s.guard and 10 or s.ultra and (boosted and kit.ultimateUltraSpeed or kit.ultraSpeed) or s.sprint and (boosted and 74 or 56) or base
	end
end

local function cue(p, clip, time, duration)
	p:SetAttribute("ActionEndsAt", time + duration)
	p:SetAttribute("XLR8Action", clip .. "@" .. string.format("%.4f", time))
end

local function attach(p)
	local function reset()
		sessions[p] = nil
		for _, key in {"XLR8Action", "XLR8CastUltimate", "XLR8Sprint", "XLR8UltraAt", "Blocking"} do
			p:SetAttribute(key, nil)
		end
		if p:GetAttribute("ActiveAlien") == "XLR8" then
			sessions[p] = {punch = 0, last = 0, nextCheck = 0}
		end
	end
	p:GetAttributeChangedSignal("ActiveAlien"):Connect(reset)
	p:GetAttributeChangedSignal("UltimateActive"):Connect(function()
		local s = sessions[p]
		if s then
			s.chain = nil
			speed(p, s)
		end
	end)
	reset()
end
Players.PlayerAdded:Connect(attach)
Players.PlayerRemoving:Connect(function(p) sessions[p] = nil end)
for _, p in Players:GetPlayers() do attach(p) end

script.Parent:WaitForChild("MoveCooldowns"):WaitForChild("MoveStarted").Event:Connect(function(p, form, slot, ends)
	if form == "XLR8" and sessions[p] and moves[slot] then
		sessions[p].chain = nil
		local started = ends - kit.actionTimes[slot]
		p:SetAttribute("XLR8CastUltimate", p:GetAttribute("UltimateActive") == true)
		p:SetAttribute("XLR8Action", moves[slot] .. "@" .. string.format("%.4f", started))
		Combat.start(p, slot, started, ends)
	end
end)

remote.OnServerEvent:Connect(function(p, action, held)
	local s = sessions[p]
	if not s or type(action) ~= "string" or type(held) ~= "boolean" then return end
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 or (h.Sit and held) or not c:FindFirstChild("AlienBody") then return end
	local t = now()
	-- Never drop a release behind a debounce.
	if action == "Sprint" or action == "Guard" then
		if action == "Sprint" then
			if s.sprint == held or (held and t < (s.sprintAt or 0)) then return end
			s.sprint, s.sprintAt = held, t + 0.08
			p:SetAttribute("XLR8Sprint", held)
		elseif held then
			if s.guard or t < (p:GetAttribute("ActionEndsAt") or 0) then return end
			s.chain = nil
			s.guard = true
			p:SetAttribute("Blocking", true)
			cue(p, "GuardEnter", t, 11/60)
		elseif s.guard then
			s.guard = false
			p:SetAttribute("Blocking", nil)
			cue(p, "GuardExit", t, 0.2)
		else
			return
		end
		speed(p, s)
		return
	end
	if not held or s.guard or t < s.nextCheck or t < (p:GetAttribute("ActionEndsAt") or 0) then return end
	s.nextCheck = t + 0.06
	if action == "Punch" then
		-- Swing count still enforces recovery on whiffs. Only a confirmed
		-- damaging contact carries the hit streak into the next swing.
		if t - s.last > 1.3 then
			s.punch = 0
			s.chain = nil
		end
		s.last = t
		s.punch = s.punch % 4 + 1
		local variant = (s.punch - 1) % 3 + 1
		local previous = s.chain
		local hits = previous and previous.body == c.AlienBody and previous.hits or 0
		local swing = {body = c.AlienBody, hits = 0}
		s.chain = swing
		cue(p, "Punch0" .. variant, t, punches[variant]/60 + (s.punch == 4 and 0.38 or 0))
		Combat.punch(p, variant, function()
			if sessions[p] ~= s or s.chain ~= swing then return false end
			if hits < 3 then
				swing.hits = hits + 1
				return false
			end
			s.chain = nil
			return true
		end)
	elseif action == "Ultra" and t >= (p:GetAttribute("XLR8UltraReady") or 0) then
		if not Combat.canStart(c) then return end
		s.chain = nil
		s.ultra = true
		p:SetAttribute("XLR8UltraAt", t)
		p:SetAttribute("XLR8UltraReady", t + kit.ultraDuration + kit.ultraRecharge)
		cue(p, "UltraSpeedEnter", t, 0.4)
		Combat.start(p, -1, t, t + 0.4)
		speed(p, s)
		task.delay(kit.ultraDuration, function()
			if sessions[p] ~= s then return end
			s.ultra = false
			p:SetAttribute("XLR8UltraAt", nil)
			speed(p, s)
			local stop = now()
			if not s.guard and stop >= (p:GetAttribute("ActionEndsAt") or 0) then
				cue(p, "UltraSpeedExit", stop, 0.3)
			end
		end)
	end
end)
remote.Parent = Replicated
