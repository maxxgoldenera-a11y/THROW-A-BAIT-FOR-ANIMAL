local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local requestRemote = remotes:WaitForChild("RequestAreaTravel")
local updateRemote = remotes:WaitForChild("AreaTravelUpdated")

local gui = Instance.new("ScreenGui")
gui.Name = "AreaTravelGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 21
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(instance, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius or 10)
    item.Parent = instance
end

local function label(parent, text, size, position, fontSize, color)
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Size = size
    item.Position = position
    item.Font = Enum.Font.GothamBold
    item.Text = text
    item.TextSize = fontSize
    item.TextColor3 = color or Color3.fromRGB(240, 245, 235)
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local openButton = Instance.new("TextButton")
openButton.Name = "OpenAreas"
openButton.Size = UDim2.fromOffset(92, 40)
openButton.Position = UDim2.fromOffset(12, 78)
openButton.BackgroundColor3 = Color3.fromRGB(34, 43, 31)
openButton.Text = "AREAS"
openButton.TextColor3 = Color3.fromRGB(183, 243, 107)
openButton.TextSize = 14
openButton.Font = Enum.Font.GothamBold
openButton.Parent = gui
corner(openButton, 10)
local openStroke = Instance.new("UIStroke")
openStroke.Color = Color3.fromRGB(183, 243, 107)
openStroke.Parent = openButton

local panel = Instance.new("Frame")
panel.Name = "AreaPanel"
panel.Size = UDim2.new(0.9, 0, 0.72, 0)
panel.Position = UDim2.new(0.05, 0, 0.14, 0)
panel.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
panel.Visible = false
panel.Parent = gui
corner(panel, 16)
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(183, 243, 107)
panelStroke.Transparency = 0.2
panelStroke.Parent = panel

label(panel, "WORLD AREAS", UDim2.new(1, -70, 0, 36), UDim2.fromOffset(16, 8), 18)
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(38, 34)
close.Position = UDim2.new(1, -50, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(57, 67, 52)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = panel
corner(close, 8)

local status = label(panel, "Select an unlocked area to travel.", UDim2.new(1, -28, 0, 24), UDim2.fromOffset(14, 47), 12, Color3.fromRGB(183, 243, 107))
local list = Instance.new("ScrollingFrame")
list.Name = "AreaEntries"
list.Size = UDim2.new(1, -24, 1, -86)
list.Position = UDim2.fromOffset(12, 78)
list.BackgroundColor3 = Color3.fromRGB(30, 37, 28)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()
list.Parent = panel
corner(list, 10)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function clearRows()
    for _, child in ipairs(list:GetChildren()) do
        if child ~= layout then child:Destroy() end
    end
end

local function renderAreas(areas)
    clearRows()
    for _, area in ipairs(areas or {}) do
        local row = Instance.new("Frame")
        row.Name = area.Id
        row.Size = UDim2.new(1, -8, 0, 54)
        row.BackgroundColor3 = Color3.fromRGB(39, 48, 36)
        row.LayoutOrder = area.Order or 0
        row.Parent = list
        corner(row, 8)

        local title = label(row, area.Name or area.Id, UDim2.new(0.58, -8, 0, 24), UDim2.fromOffset(10, 4), 13)
        local realm = label(row, area.Realm or "", UDim2.new(0.58, -8, 0, 18), UDim2.fromOffset(10, 29), 10, Color3.fromRGB(174, 190, 165))
        realm.Font = Enum.Font.Gotham

        local action = Instance.new("TextButton")
        action.Size = UDim2.new(0.34, -8, 0, 34)
        action.Position = UDim2.new(0.66, 0, 0.5, -17)
        action.Font = Enum.Font.GothamBold
        action.TextSize = 11
        action.Parent = row
        corner(action, 8)

        if area.Status == "Current" then
            action.Text = "CURRENT"
            action.BackgroundColor3 = Color3.fromRGB(55, 68, 47)
            action.TextColor3 = Color3.fromRGB(183, 243, 107)
            action.Active = false
            action.AutoButtonColor = false
        elseif area.Status == "Travel" then
            action.Text = "TRAVEL"
            action.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
            action.TextColor3 = Color3.fromRGB(20, 27, 17)
            action.Activated:Connect(function()
                status.Text = "Travelling to " .. (area.Name or area.Id) .. "..."
                requestRemote:FireServer("Travel", area.Id)
            end)
        elseif area.Status == "Unavailable" then
            action.Text = "UNAVAILABLE"
            action.BackgroundColor3 = Color3.fromRGB(57, 62, 54)
            action.TextColor3 = Color3.fromRGB(170, 177, 164)
            action.Active = false
            action.AutoButtonColor = false
        else
            action.Text = "LOCKED"
            action.BackgroundColor3 = Color3.fromRGB(57, 62, 54)
            action.TextColor3 = Color3.fromRGB(170, 177, 164)
            action.Active = false
            action.AutoButtonColor = false
        end
    end
end

openButton.Activated:Connect(function()
    panel.Visible = true
    status.Text = "Loading area status..."
    requestRemote:FireServer("GetAreas")
end)

close.Activated:Connect(function()
    panel.Visible = false
end)

updateRemote.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then return end
    if type(payload.Message) == "string" then status.Text = payload.Message end
    if payload.Type == "Areas" or payload.Type == "Result" then
        renderAreas(payload.Areas)
        if payload.Type == "Areas" and not payload.Message then
            status.Text = "Select an unlocked area to travel."
        end
    end
end)
