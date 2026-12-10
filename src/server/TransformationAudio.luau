-- Server-side reveal hook. The morph controller supplies the accepted revision and
-- the incoming species' RevealSoundId. Pass nil on a human reveal to end an old cue.
local Debris = game:GetService("Debris")
local lastRevision = setmetatable({}, {__mode = "k"})
local activeSound = setmetatable({}, {__mode = "kv"})

local function reveal(root, revision, assetId)
    if revision <= (lastRevision[root] or -1) then
        return
    end
    lastRevision[root] = revision

    local previous = activeSound[root]
    if previous then
        previous:Destroy()
        activeSound[root] = nil
    end
    if type(assetId) ~= "string" or not assetId:match("^[1-9]%d*$") then
        return
    end

    local sound = Instance.new("Sound")
    sound.Name = "TransformationReveal"
    sound.SoundId = "rbxassetid://" .. assetId
    sound.Looped = false
    sound.Parent = root
    activeSound[root] = sound
    sound.Ended:Once(function()
        sound:Destroy()
    end)
    -- A private, unavailable or deleted audio asset may never fire Ended.
    Debris:AddItem(sound, 120)
    sound:Play()
end

return reveal
