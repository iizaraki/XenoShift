-- Attach a fresh imported skin to the movement controller. The caller owns the
-- returned visual and destroys it on the next form change or character removal.
local function mount(template, carrier, rootToPivot)
    local visual = template:Clone()
    local parts = {}
    for _, item in ipairs(visual:GetDescendants()) do
        if item:IsA("BasePart") then
            table.insert(parts, item)
        end
    end
    if #parts == 0 then
        visual:Destroy()
        error("Alien X visual needs an imported mesh", 2)
    end

    -- Set the pose and every offset before connecting anything to the live root.
    visual:PivotTo(carrier.CFrame * rootToPivot)
    for _, part in ipairs(parts) do
        part.Anchored = false
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Massless = true

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = carrier
        weld.Part1 = part
        weld.Parent = part
    end
    visual.Parent = carrier.Parent
    return visual
end

return mount
