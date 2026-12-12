-- ServerScriptService.CityClock. Both settings can be edited in Properties.
-- Rebase the shared clock on a speed change so the sun stays where it was.
local Lighting = game:GetService("Lighting")
local start = workspace:GetServerTimeNow()
local function duration()
	return math.clamp(tonumber(script:GetAttribute("DayLengthMinutes")) or 24, .25, 1440) * 60
end
local function firstHour()
	return (tonumber(script:GetAttribute("StartHour")) or 17) % 24
end
local length = duration()
local function setClock(hour)
	length = duration()
	start = workspace:GetServerTimeNow() - length * hour / 24
	Lighting:SetAttribute("CityDaySeconds", length)
	Lighting:SetAttribute("CityDayEpoch", start)
	Lighting.ClockTime = hour
end
local function currentHour()
	return ((workspace:GetServerTimeNow() - start) % length) * 24 / length
end
setClock(firstHour())
script:GetAttributeChangedSignal("StartHour"):Connect(function()
	setClock(firstHour())
end)
script:GetAttributeChangedSignal("DayLengthMinutes"):Connect(function()
	setClock(currentHour())
end)
while task.wait(.5) do
	Lighting.ClockTime = currentHour()
end
