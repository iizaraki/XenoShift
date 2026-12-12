-- Edit mode migration for a completed district. Leave the city geometry and tags intact.
assert(not game:GetService("RunService"):IsRunning(), "Use Edit mode")
local city = workspace.XenoShiftCity
local square = city:FindFirstChild("Times Square") or city:FindFirstChild("Xeno Square")
assert(square, "Missing plaza")
local tower = square:FindFirstChild("One Times Square") or square:FindFirstChild("One Xeno Square")
assert(tower, "Missing tower")
local signs = {}
local title
for _, label in tower:GetDescendants() do
	if label:IsA("TextLabel") and label.Text == "SQUARE" then title = label.Parent end
end
for _, label in square:GetDescendants() do
	if label:IsA("TextLabel") then
		if label.Parent == title and (label.Text == "TIMES" or label.Text == "XENO") then
			signs[label] = "XENO"
		elseif label.Text == "TIMES   SQUARE" or label.Text == "XENO   SQUARE" then
			signs[label] = "XENO   SQUARE"
		end
	end
end
local count = 0
for _ in signs do count += 1 end
assert(count == 2, "Inspect the tower and red steps before renaming")
for label, text in signs do
	label.Text = text
	local gui = label:FindFirstAncestorOfClass("SurfaceGui")
	if gui and gui.Enabled then
		gui.Enabled = false
		task.wait()
		gui.Enabled = true
	end
end
tower.Name = "One Xeno Square"
square.Name = "Xeno Square"
return "Renamed plaza, tower and two signs"
