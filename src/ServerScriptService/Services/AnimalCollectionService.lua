local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local MutationDatabase = require(ReplicatedStorage.Shared.MutationDatabase)
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local DataService = require(ServerScriptService.Services.DataService)

local AnimalCollectionService = {}
local lastRequestAt = {}
local REQUEST_COOLDOWN = 1

local function isValidAnimalDefinition(animal)
    return type(animal) == "table"
        and type(animal.DisplayName) == "string"
        and type(animal.Rarity) == "string"
        and GameConfig.Rarities[animal.Rarity] ~= nil
        and type(animal.BaseValue) == "number"
        and animal.BaseValue >= 0
        and animal.BaseValue < math.huge
end

local function rollMutation()
    local totalWeight = 0
    for _, mutation in pairs(MutationDatabase) do
        totalWeight += mutation.Weight
    end
    local roll = math.random(1, totalWeight)
    local cursor = 0
    for mutationId, mutation in pairs(MutationDatabase) do
        cursor += mutation.Weight
        if roll <= cursor then return mutationId, mutation end
    end
    return "Normal", MutationDatabase.Normal
end

local function rollSize()
    local roll = math.random()
    if roll <= 0.01 then return math.random(55, 150) / 100 end
    if roll <= 0.08 then return math.random(70, 130) / 100 end
    return math.random(85, 115) / 100
end

function AnimalCollectionService:GetCount(player)
    local data = DataService:Get(player)
    if not data or type(data.AnimalInventory) ~= "table" then return 0 end
    return #data.AnimalInventory
end

function AnimalCollectionService:IsFull(player)
    return self:GetCount(player) >= GameConfig.Collection.MaxAnimals
end

function AnimalCollectionService:AddCaughtAnimal(player, animalId)
    local data = DataService:Get(player)
    local animal = AnimalDatabase[animalId]
    if not data or type(data.AnimalInventory) ~= "table"
        or type(data.DiscoveredAnimals) ~= "table"
        or not isValidAnimalDefinition(animal)
        or self:IsFull(player) then
        return nil
    end

    local mutationId, mutation = rollMutation()
    local record = {
        InstanceId = HttpService:GenerateGUID(false),
        AnimalId = animalId,
        DisplayName = animal.DisplayName,
        Rarity = animal.Rarity,
        SizeMultiplier = rollSize(),
        Mutation = mutationId,
        MutationMultiplier = mutation.IncomeMultiplier,
        BaseValue = animal.BaseValue,
        CaughtAt = os.time(),
    }

    table.insert(data.AnimalInventory, record)
    data.DiscoveredAnimals[animalId] = true
    DataService:MarkDirty(player)
    return record
end

function AnimalCollectionService:GetSnapshot(player)
    local data = DataService:Get(player)
    if not data then return nil end

    local inventory = {}
    if type(data.AnimalInventory) == "table" then
        for _, record in ipairs(data.AnimalInventory) do
            if type(record) == "table"
                and type(record.InstanceId) == "string"
                and type(record.AnimalId) == "string"
                and type(record.DisplayName) == "string"
                and type(record.Rarity) == "string" then
                table.insert(inventory, {
                    InstanceId = record.InstanceId,
                    AnimalId = record.AnimalId,
                    DisplayName = record.DisplayName,
                    Rarity = record.Rarity,
                    SizeMultiplier = record.SizeMultiplier,
                    Mutation = record.Mutation or "Normal",
                    MutationMultiplier = record.MutationMultiplier or 1,
                    BaseValue = record.BaseValue,
                    CaughtAt = record.CaughtAt,
                })
            end
        end
    end

    local discovered = {}
    local discoveredCount = 0
    if type(data.DiscoveredAnimals) == "table" then
        for animalId, isDiscovered in pairs(data.DiscoveredAnimals) do
            if type(animalId) == "string" and isDiscovered == true
                and AnimalDatabase[animalId] then
                discovered[animalId] = true
                discoveredCount += 1
            end
        end
    end

    local totalSpecies = 0
    for _ in pairs(AnimalDatabase) do
        totalSpecies += 1
    end

    return {
        Inventory = inventory,
        DiscoveredAnimals = discovered,
        InventoryCount = #inventory,
        InventoryCapacity = GameConfig.Collection.MaxAnimals,
        DiscoveredCount = discoveredCount,
        TotalSpecies = totalSpecies,
    }
end

function AnimalCollectionService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    local requestInventory = remotes:WaitForChild("RequestInventory")
    local inventoryUpdated = remotes:WaitForChild("InventoryUpdated")

    requestInventory.OnServerEvent:Connect(function(player)
        local now = os.clock()
        if lastRequestAt[player] and now - lastRequestAt[player] < REQUEST_COOLDOWN then
            return
        end
        lastRequestAt[player] = now

        local snapshot = self:GetSnapshot(player)
        if snapshot and player.Parent then
            inventoryUpdated:FireClient(player, {Type = "Snapshot", Data = snapshot})
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastRequestAt[player] = nil
    end)
end

return AnimalCollectionService
