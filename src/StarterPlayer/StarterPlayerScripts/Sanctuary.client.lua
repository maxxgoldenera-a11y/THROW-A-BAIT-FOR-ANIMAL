local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local RequestSanctuary = remotes:WaitForChild("RequestSanctuary")
local SanctuaryUpdated = remotes:WaitForChild("SanctuaryUpdated")
local RequestPlace = remotes:WaitForChild("RequestSanctuaryPlace")
local RequestRemove = remotes:WaitForChild("RequestSanctuaryRemove")
local RequestClaim = remotes:WaitForChild("RequestSanctuaryClaim")

local gui = Instance.new("ScreenGui")
gui.Name = "SanctuaryHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 21
gui.Parent = player:WaitForChild("PlayerGui")

local open = Instance.new("TextButton")
open.Name = "OpenSanctuary"
open.Size = UDim2.fromOffset(112, 38)
open.Position = UDim2.new(0, 12, 0, 76)
open.BackgroundColor3 = Color3.fromRGB(34, 43, 31)
open.TextColor3 = Color3.fromRGB(183, 243, 107)
open.Font = Enum.Font.GothamBold
open.TextSize = 13
open.Text = "SANCTUARY"
open.Parent = gui
Instance.new("UICorner", open).CornerRadius = UDim.new(0, 10)

local panel = Instance.new("Frame")
panel.Name = "SanctuaryPanel"
panel.Size = UDim2.new(0.9, 0, 0.68, 0)
panel.Position = UDim2.new(0.05, 0, 0.16, 0)
panel.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 34)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Text = "YOUR SANCTUARY"
title.TextColor3 = Color3.fromRGB(245, 248, 240)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(36, 32)
close.Position = UDim2.new(1, -48, 0, 8)
close.Text = "X"
close.Font = Enum.Font.GothamBold
close.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 42)
status.Position = UDim2.fromOffset(12, 48)
status.BackgroundTransparency = 1
status.Text = "Loading Sanctuary..."
status.TextColor3 = Color3.fromRGB(183, 243, 107)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextWrapped = true
status.Parent = panel

local claim = Instance.new("TextButton")
claim.Size = UDim2.new(1, -24, 0, 38)
claim.Position = UDim2.fromOffset(12, 92)
claim.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
claim.TextColor3 = Color3.fromRGB(20, 27, 17)
claim.Font = Enum.Font.GothamBold
claim.TextSize = 14
claim.Text = "COLLECT OFFLINE INCOME"
claim.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -24, 1, -142)
list.Position = UDim2.fromOffset(12, 138)
list.BackgroundColor3 = Color3.fromRGB(30, 37, 28)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = panel
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 10)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local function clearRows()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
    end
end

local function makeRow(text, callback, order)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, -12, 0, 42)
    row.Position = UDim2.fromOffset(6, 0)
    row.BackgroundColor3 = Color3.fromRGB(48, 58, 43)
    row.TextColor3 = Color3.fromRGB(240, 245, 234)
    row.Font = Enum.Font.Gotham
    row.TextSize = 13
    row.TextWrapped = true
    row.Text = text
    row.LayoutOrder = order
    row.Parent = list
    row.Activated:Connect(callback)
end

open.Activated:Connect(function()
    panel.Visible = not panel.Visible
    if panel.Visible then RequestSanctuary:FireServer() end
end)
close.Activated:Connect(function() panel.Visible = false end)
claim.Activated:Connect(function() RequestClaim:FireServer() end)

SanctuaryUpdated.OnClientEvent:Connect(function(data)
    if type(data) ~= "table" then return end
    status.Text = (data.Message and data.Message .. "\n" or "")
        .. "Placed: " .. tostring(#(data.PlacedAnimals or {})) .. "/" .. tostring(data.Capacity)
        .. "  |  Pending: " .. tostring(data.PendingIncome or 0) .. " Cash"
    clearRows()
    local order = 1
    for _, animal in ipairs(data.PlacedAnimals or {}) do
        local mutationText = animal.Mutation and animal.Mutation ~= "Normal" and ("  •  " .. animal.Mutation) or ""
        makeRow("REMOVE  •  " .. animal.DisplayName .. "  (" .. animal.Rarity .. mutationText .. ")", function()
            RequestRemove:FireServer(animal.InstanceId)
        end, order)
        order += 1
    end
    for _, animal in ipairs(data.Inventory or {}) do
        if # (data.PlacedAnimals or {}) < (data.Capacity or 0) then
            local mutationText = animal.Mutation and animal.Mutation ~= "Normal" and ("  •  " .. animal.Mutation) or ""
            makeRow("PLACE  •  " .. animal.DisplayName .. "  (" .. animal.Rarity .. mutationText .. ")", function()
                RequestPlace:FireServer(animal.InstanceId)
            end, order)
            order += 1
        end
    end
    if order == 1 then
        makeRow("Catch animals to start your Sanctuary collection.", function() end, 1)
    end
end)
