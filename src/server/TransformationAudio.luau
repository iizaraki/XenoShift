-- Server-side reveal hook. The morph controller supplies the accepted revision and
-- the incoming species' RevealSoundId. Use a short built-in cue until supplied.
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
    local supplied = type(assetId) == "string" and assetId:match("^[1-9]%d*$")

    local sound = Instance.new("Sound")
    sound.Name = "TransformationReveal"
    sound.SoundId = supplied and ("rbxassetid://" .. assetId) or "rbxasset://sounds/electronicpingshort.wav"
    sound.Volume = supplied and 0.5 or 0.38
    sound.RollOffMaxDistance = 120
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
