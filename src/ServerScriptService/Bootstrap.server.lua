local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local DataService = require(ServerScriptService.Services.DataService)
local TrainingService = require(ServerScriptService.Services.TrainingService)
local EncounterService = require(ServerScriptService.Services.EncounterService)
local AnimalCollectionService = require(ServerScriptService.Services.AnimalCollectionService)
local EquipmentService = require(ServerScriptService.Services.EquipmentService)
local ThrowingService = require(ServerScriptService.Services.ThrowingService)
local WildAnimalService = require(ServerScriptService.Services.WildAnimalService)
local SanctuaryService = require(ServerScriptService.Services.SanctuaryService)
local IdleFishingService = require(ServerScriptService.Services.IdleFishingService)
local WorldValidationService = require(ServerScriptService.Services.WorldValidationService)
local AreaService = require(ServerScriptService.Services.AreaService)
local AreaTravelService = require(ServerScriptService.Services.AreaTravelService)
local EnvironmentService = require(ServerScriptService.Services.EnvironmentService)
local MeadowPresentationService = require(ServerScriptService.Services.MeadowPresentationService)

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AreaDatabase = require(ReplicatedStorage.Shared.AreaDatabase)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local RosterValidator = require(ReplicatedStorage.Shared.RosterValidator)

if RunService:IsStudio() then
    local rosterReport = RosterValidator.Validate(AnimalDatabase, AreaDatabase, GameConfig.Rarities)
    print(string.format(
        "[RosterAudit] Areas=%d BaseSpecies=%d ApexSpecies=%d Valid=%s",
        rosterReport.AreasChecked,
        rosterReport.BaseSpeciesCount,
        rosterReport.ApexSpeciesCount,
        tostring(rosterReport.IsValid)
    ))
    for _, issue in ipairs(rosterReport.Errors) do
        warn("[RosterAudit][" .. issue.Code .. "] " .. issue.Message)
    end
    for _, issue in ipairs(rosterReport.Warnings) do
        warn("[RosterAudit][" .. issue.Code .. "] " .. issue.Message)
    end
end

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
    "RequestBuyBait", "RequestBuyRod", "RequestShop", "ShopUpdated",
    "InventoryUpdated", "RequestInventory",
    "RequestSanctuary", "SanctuaryUpdated",
    "RequestSanctuaryPlace", "RequestSanctuaryRemove", "RequestSanctuaryClaim",
    "RequestIdleFishing", "IdleFishingUpdated",
    "RequestAreaTravel", "AreaTravelUpdated",
}

for _, name in ipairs(remoteNames) do
    if not remotes:FindFirstChild(name) then
        local remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotes
    end
end

local function setupLeaderstats(player, data)
    local leaderstats = player:FindFirstChild("leaderstats")
    if not leaderstats then
        leaderstats = Instance.new("Folder")
        leaderstats.Name = "leaderstats"
        leaderstats.Parent = player
    end

    for name, value in pairs({
        Cash = data.Cash,
        EXP = data.EXP,
        ThrowPower = data.ThrowPower,
        Level = data.PlayerLevel,
        PlayerEXP = data.PlayerEXP,
    }) do
        local stat = leaderstats:FindFirstChild(name)
        if not stat then
            stat = Instance.new("IntValue")
            stat.Name = name
            stat.Parent = leaderstats
        end
        stat.Value = value
    end
end

local function onPlayerAdded(player)
    local data = DataService:Load(player)
    if data and player.Parent then
        setupLeaderstats(player, data)
    end
end

DataService:StartAutosave()
TrainingService:Start()
AnimalCollectionService:Start()
EquipmentService:Start()
SanctuaryService:Start()
WildAnimalService:Start()
EncounterService:Start()
IdleFishingService:Start()
ThrowingService:Start()
WorldValidationService:Start()
AreaService:Start()
AreaTravelService:Start()
EnvironmentService:Start()
MeadowPresentationService:Start()

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(function(player)
    DataService:Release(player)
end)

-- PlayerAdded can be missed if this script starts after a player has joined.
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end

game:BindToClose(function()
    local pending = 0
    for _, player in ipairs(Players:GetPlayers()) do
        pending += 1
        task.spawn(function()
            DataService:Release(player)
            pending -= 1
        end)
    end

    local deadline = os.clock() + 25
    while pending > 0 and os.clock() < deadline do
        task.wait(0.1)
    end
end)
