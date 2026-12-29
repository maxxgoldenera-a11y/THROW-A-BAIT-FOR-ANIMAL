local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local request = remotes:WaitForChild("RequestIdleFishing")
local updated = remotes:WaitForChild("IdleFishingUpdated")

local gui = Instance.new("ScreenGui")
gui.Name = "IdleFishingHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 22
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Name = "IdleFishingButton"
button.Size = UDim2.fromOffset(112, 38)
button.Position = UDim2.new(0, 12, 0, 120)
button.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
button.TextColor3 = Color3.fromRGB(20, 27, 17)
button.Font = Enum.Font.GothamBold
button.TextSize = 13
button.Text = "IDLE FISHING"
button.Parent = gui
Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(0.9, 0, 0, 48)
status.Position = UDim2.new(0.05, 0, 1, -220)
status.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
status.BackgroundTransparency = 0.12
status.TextColor3 = Color3.fromRGB(245, 248, 240)
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextWrapped = true
status.Visible = false
status.Parent = gui
Instance.new("UICorner", status).CornerRadius = UDim.new(0, 10)

local running = false
button.Activated:Connect(function()
    request:FireServer(running and "Stop" or "Start")
end)

updated.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then return end
    if payload.Type == "Started" then
        running = true
        button.Text = "STOP IDLE"
        status.Text = payload.Message
        status.Visible = true
    elseif payload.Type == "CycleResult" then
        status.Text = "Idle catch: " .. tostring(payload.Animal) .. " (" .. tostring(payload.Rarity)
            .. (payload.Mutation and payload.Mutation ~= "Normal" and (", " .. payload.Mutation) or "")
            .. ")  +" .. tostring(payload.Cash) .. " Cash  +" .. tostring(payload.EXP) .. " EXP"
            .. (payload.LevelledUp and "  LEVEL UP!" or "")
        status.Visible = true
    elseif payload.Type == "Stopped" then
        running = false
        button.Text = "IDLE FISHING"
        status.Text = payload.Message or "Idle Fishing stopped."
        status.Visible = true
    elseif payload.Type == "Error" then
        status.Text = payload.Message or "Unable to start Idle Fishing."
        status.Visible = true
    end
end)
