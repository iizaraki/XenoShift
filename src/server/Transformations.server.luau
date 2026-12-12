-- ServerScriptService.Transformations. The original character owns movement,
-- health and respawns. A confirmed selection attaches one imported visual.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local kits = require(ReplicatedStorage:WaitForChild("HudKits"))
local Rules = require(script.Parent.TransformationRules)
local Rig = require(script.Parent.RosterVisual)
local meter = require(script.Parent.HudCharge)
local revealSound = require(script.Parent.TransformationAudio)

local remote = Instance.new("RemoteEvent")
remote.Name = "TransformInput"
local sessions = {}
local function clock()
	return workspace:GetServerTimeNow()
end

local function message(player, reason)
	remote:FireClient(player, "Status", reason)
end

local function allowed(player, name)
	local kit = kits[name]
	return (player:GetAttribute("RosterLevel") or 1) >= kit.level
		or player:GetAttribute("UnlockedAlien" .. kit.index) == true
end

local function live(player, state)
	local character = state.character
	if not character or player.Character ~= character or not character:IsDescendantOf(workspace) then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or root.Anchored or humanoid.Sit then return end
	return character, humanoid, root
end

local function resolve(name, humanoid, root, ultimate)
	local roster = ServerStorage:FindFirstChild("ParkedAlienRoster")
	local info = Rig.resolve(roster, name, kits[name].index)
	if not info then return nil, "Rig unavailable" end
	local config = Rules.forms[name]
	info = Rig.atHeight(info, ultimate and config.ultimateHeight or config.height)
	local pivot = Rig.placement(info, root, humanoid, Rules.forms[name].hover or 0)
	if not pivot then return nil, "Find more open space" end
	return info, pivot
end

local function effect(state, root, id)
	state.revision += 1
	revealSound(root, state.revision, id)
	remote:FireAllClients("Reveal", root)
end

local function revert(player, state, now, silent)
	if not state.name then return end
	local root = state.character and state.character:FindFirstChild("HumanoidRootPart")
	state.lockUntil = now + (state.name == "Way Big" and 1.4 or 0.55)
	Rules.leave(state, now)
	state.restore()
	if state.humanoid and state.humanoid.Parent then state.humanoid.WalkSpeed = state.originalSpeed end
	state.humanoid = nil
	player:SetAttribute("FormSpeed", nil)
	state.restore = nil
	meter.setForm(player, nil)
	player:SetAttribute("UltimateActive", nil)
	player:SetAttribute("XLR8UltimateEndsAt", nil)
	player:SetAttribute("FormHeight", nil)
	meter.setWatch(player, Rules.charge(state, now))
	if root and not silent then effect(state, root, nil) end
end

local function enter(player, state, name, now)
	state.pending = nil
	player:SetAttribute("QueuedAlien", nil)
	local character, humanoid, root = live(player, state)
	if not character or not allowed(player, name) or not Rules.available(state, name, now) then
		message(player, "Form unavailable")
		return
	end
	local info, pivot = resolve(name, humanoid, root)
	if not info then
		message(player, pivot)
		return
	end
	local ok, body = pcall(Rig.prepare, info, root, pivot)
	if not ok then
		warn("Failed to prepare " .. name, body)
		message(player, "Rig unavailable")
		return
	end
	state.humanoid, state.originalSpeed = humanoid, humanoid.WalkSpeed
	humanoid.WalkSpeed = Rules.forms[name].speed
	player:SetAttribute("FormSpeed", humanoid.WalkSpeed)
	state.restore = Rig.show(character, body)
	Rules.enter(state, name, now)
	state.lockUntil = now + (info.scale and 1.4 or 0.55)
	player:SetAttribute("FormHeight", info.size.Y + (Rules.forms[name].hover or 0))
	meter.setWatch(player, 1)
	meter.setForm(player, name)
	effect(state, root, info.model:GetAttribute("RevealSoundId"))
end

local function clear(player, state)
	state.pending = nil
	player:SetAttribute("QueuedAlien", nil)
	if state.death then state.death:Disconnect() state.death = nil end
	revert(player, state, clock(), true)
	state.character = nil
end

local function connect(player)
	if sessions[player] then return end
	local function syncLevel()
		local level = player:GetAttribute("Level")
		if typeof(level) ~= "number" then level = 1 end
		player:SetAttribute("RosterLevel", math.max(1, math.floor(level)))
	end
	player:GetAttributeChangedSignal("Level"):Connect(syncLevel)
	syncLevel()
	local state = Rules.new()
	state.revision = 0
	sessions[player] = state
	local function spawn(character)
		if player.Character ~= character or state.character == character then return end
		clear(player, state)
		state.character = character
		state.lockUntil = 0
		meter.setForm(player, nil)
		meter.setWatch(player, Rules.charge(state, clock()))
		local humanoid = character:WaitForChild("Humanoid", 10)
		if humanoid and state.character == character and sessions[player] == state then
			state.death = humanoid.Died:Connect(function()
				if state.character == character then clear(player, state) end
			end)
		end
	end
	player.CharacterAdded:Connect(spawn)
	player.CharacterRemoving:Connect(function(character)
		if state.character == character then clear(player, state) end
	end)
	if player.Character then task.defer(spawn, player.Character) end
end

Players.PlayerAdded:Connect(connect)
Players.PlayerRemoving:Connect(function(player)
	local state = sessions[player]
	if state then clear(player, state) end
	sessions[player] = nil
end)
for _, player in Players:GetPlayers() do connect(player) end

remote.OnServerEvent:Connect(function(player, name, expected, action)
	local state = sessions[player]
	local now = clock()
	if not state or now < state.lockUntil then return end
	state.lockUntil = now + 0.2
	if typeof(name) ~= "string" or #name > 32 or not kits[name] or not Rules.forms[name] then return end
	-- A delayed duplicate Select must never become a Revert.
	if expected ~= (state.name or "") then return end
	local character, humanoid, root = live(player, state)
	if not character then message(player, "Stand up to transform") return end
	if now < (player:GetAttribute("ActionEndsAt") or 0) then
		message(player, "Finish your move first")
		return
	end
	if action == "Ultimate" then
		if name ~= state.name or player:GetAttribute("UltimateActive") or player:GetAttribute("Blocking")
			or (player:GetAttribute("UltimateCharge") or 0) < 1 then return end
		if name == "XLR8" then
			if not character:FindFirstChild("AlienBody") or not meter.spendUltimate(player) then return end
			-- Use the existing rig and watch budget. A stale expiry cannot
			-- cancel a later activation or a different alien.
			local duration = kits.XLR8.ultimateDuration
			local expiry = now + duration
			player:SetAttribute("XLR8UltimateEndsAt", expiry)
			player:SetAttribute("UltimateActive", true)
			effect(state, root, nil)
			task.delay(duration, function()
				if sessions[player] == state and player:GetAttribute("XLR8UltimateEndsAt") == expiry then
					player:SetAttribute("UltimateActive", nil)
					player:SetAttribute("XLR8UltimateEndsAt", nil)
				end
			end)
			return
		end
		if not Rules.forms[name].ultimateHeight then return end
		local info, pivot = resolve(name, humanoid, root, true)
		if not info then message(player, pivot) return end
		local ok, body = pcall(Rig.prepare, info, root, pivot)
		if not ok then message(player, "Rig unavailable") return end
		if not meter.spendUltimate(player) then body:Destroy() return end
		state.restore()
		state.restore = Rig.show(character, body)
		state.lockUntil = now + 1.4
		humanoid.WalkSpeed = Rules.forms[name].ultimateSpeed
		player:SetAttribute("FormSpeed", humanoid.WalkSpeed)
		player:SetAttribute("FormHeight", info.size.Y)
		player:SetAttribute("UltimateActive", true)
		effect(state, root, nil)
		return
	elseif action ~= nil then
		return
	end
	if name == state.name then
		revert(player, state, now, false)
		return
	end
	if state.pending == name then
		state.pending = nil
		player:SetAttribute("QueuedAlien", nil)
		message(player, "Switch cancelled")
		return
	end
	if not allowed(player, name) then message(player, "Form locked") return end
	if now < (state.cooldown[name] or 0) then
		message(player, name .. " is recovering")
		return
	end
	if state.name then
		-- Do not charge a switch if the new body cannot fit here.
		local info, reason = resolve(name, humanoid, root)
		if not info then message(player, reason) return end
		revert(player, state, now, false)
		state.pending = name
		player:SetAttribute("QueuedAlien", name)
		message(player, "Recharging for " .. name)
	elseif now < state.readyAt then
		message(player, "Watch recharging")
	else
		enter(player, state, name, now)
	end
end)
remote.Parent = ReplicatedStorage

-- One clock for the server. A queued switch is revalidated at reveal time.
while true do
	task.wait(0.25)
	local now = clock()
	for player, state in sessions do
		if state.name and Rules.charge(state, now) <= 0 then
			revert(player, state, now, false)
		elseif state.pending and now >= state.readyAt and now >= state.lockUntil then
			enter(player, state, state.pending, now)
		end
		local value = Rules.charge(state, now)
		if value ~= player:GetAttribute("WatchCharge") then meter.setWatch(player, value) end
	end
end
