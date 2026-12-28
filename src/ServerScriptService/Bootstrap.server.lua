local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Services.DataService)
local TrainingService = require(ServerScriptService.Services.TrainingService)
local ThrowingService = require(ServerScriptService.Services.ThrowingService)

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "Remotes"
    remotes.Parent = ReplicatedStorage
end

local remoteNames = {
    "RequestThrow", "ThrowResult",
    "RequestCatchAction", "CatchState",
    "RequestTrain", "TrainingResult",
    "RequestEquipBait", "RequestEquipRod",
    "InventoryUpdated",
}

for _, name in ipairs(remoteNames) do
    if not remotes:FindFirstChild(name) then
        local remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotes
    end
end

local function setupLeaderstats(player, data)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    for name, value in pairs({
        Cash = data.Cash,
        EXP = data.EXP,
        ThrowPower = data.ThrowPower,
    }) do
        local stat = Instance.new("IntValue")
        stat.Name = name
        stat.Value = value
        stat.Parent = leaderstats
    end
end

TrainingService:Start()
ThrowingService:Start()

Players.PlayerAdded:Connect(function(player)
    local data = DataService:Load(player)
    if data then setupLeaderstats(player, data) end
end)

Players.PlayerRemoving:Connect(function(player)
    DataService:Release(player)
end)

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        DataService:Save(player)
    end
end)
