local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local DataService = require(ServerScriptService.Services.DataService)

local SanctuaryService = {}
local lastRequestAt = {}
local REQUEST_COOLDOWN = 0.35
local MAX_CASH = GameConfig.Economy.MaximumCash

local function calculateIncome(data, now)
    local sanctuary = data.Sanctuary
    if type(sanctuary) ~= "table" then return 0 end
    local placed = sanctuary.PlacedAnimals
    if type(placed) ~= "table" or #placed == 0 then return 0 end

    local elapsed = math.clamp(now - (sanctuary.LastClaimAt or now), 0,
        GameConfig.Sanctuary.OfflineCapHours * 3600)
    local totalPerHour = 0
    for _, record in ipairs(placed) do
        local animal = AnimalDatabase[record.AnimalId]
        if animal then
            local size = math.clamp(tonumber(record.SizeMultiplier) or 1, 0.1, 10)
            local mutationMultiplier = math.clamp(tonumber(record.MutationMultiplier) or 1, 1, 4)
            totalPerHour += animal.BaseValue * size * mutationMultiplier * GameConfig.Sanctuary.IncomeRatePerHour
        end
    end
    return math.max(0, totalPerHour * elapsed / 3600)
end

local function sendSnapshot(player, message)
    local data = DataService:Get(player)
    if not data then return end
    local sanctuary = data.Sanctuary
    local placed = {}
    for _, record in ipairs(sanctuary.PlacedAnimals) do
        table.insert(placed, {
            InstanceId = record.InstanceId,
            AnimalId = record.AnimalId,
            DisplayName = record.DisplayName,
            Rarity = record.Rarity,
            SizeMultiplier = record.SizeMultiplier,
            Mutation = record.Mutation or "Normal",
        })
    end
    ReplicatedStorage.Remotes.SanctuaryUpdated:FireClient(player, {
        PlacedAnimals = placed,
        Inventory = table.clone(data.AnimalInventory),
        PendingIncome = math.min(
            math.floor(calculateIncome(data, os.time()) + (sanctuary.IncomeRemainder or 0)),
            math.max(0, MAX_CASH - data.Cash)
        ),
        Capacity = GameConfig.Sanctuary.MaximumPlacedAnimals,
        Cash = data.Cash,
        Message = message,
    })
end

local function updateCash(player, data)
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash then cash.Value = data.Cash end
end

local function claim(player, data)
    local now = os.time()
    local exactAmount = calculateIncome(data, now) + (data.Sanctuary.IncomeRemainder or 0)
    local amount = math.floor(exactAmount)
    data.Sanctuary.IncomeRemainder = math.clamp(exactAmount - amount, 0, 0.999999)
    data.Sanctuary.LastClaimAt = now
    local credited = math.min(amount, math.max(0, MAX_CASH - data.Cash))
    if credited > 0 then
        data.Cash += credited
        updateCash(player, data)
    end
    DataService:MarkDirty(player)
    return credited
end

local function canRequest(player)
    local now = os.clock()
    if lastRequestAt[player] and now - lastRequestAt[player] < REQUEST_COOLDOWN then
        return false
    end
    lastRequestAt[player] = now
    return true
end

function SanctuaryService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")

    remotes.RequestSanctuary.OnServerEvent:Connect(function(player)
        if not canRequest(player) then return end
        sendSnapshot(player)
    end)

    remotes.RequestSanctuaryClaim.OnServerEvent:Connect(function(player)
        if not canRequest(player) then return end
        local data = DataService:Get(player)
        if not data then return end
        local amount = claim(player, data)
        sendSnapshot(player, amount > 0 and ("Collected " .. amount .. " Cash.") or "No Sanctuary income ready yet.")
    end)

    remotes.RequestSanctuaryPlace.OnServerEvent:Connect(function(player, instanceId)
        if not canRequest(player) then return end
        if typeof(instanceId) ~= "string" or #instanceId > 80 then return end
        local data = DataService:Get(player)
        if not data then return end
        local sanctuary = data.Sanctuary
        if #sanctuary.PlacedAnimals >= GameConfig.Sanctuary.MaximumPlacedAnimals then
            sendSnapshot(player, "Sanctuary is full.")
            return
        end

        local inventoryIndex
        for index, record in ipairs(data.AnimalInventory) do
            if record.InstanceId == instanceId then inventoryIndex = index break end
        end
        if not inventoryIndex then
            sendSnapshot(player, "That animal is not available in your collection.")
            return
        end

        claim(player, data)
        local record = table.remove(data.AnimalInventory, inventoryIndex)
        table.insert(sanctuary.PlacedAnimals, record)
        DataService:MarkDirty(player)
        sendSnapshot(player, record.DisplayName .. " was placed in your Sanctuary.")
    end)

    remotes.RequestSanctuaryRemove.OnServerEvent:Connect(function(player, instanceId)
        if not canRequest(player) then return end
        if typeof(instanceId) ~= "string" or #instanceId > 80 then return end
        local data = DataService:Get(player)
        if not data then return end
        if #data.AnimalInventory >= GameConfig.Collection.MaxAnimals then
            sendSnapshot(player, "Collection is full. Make room before removing an animal.")
            return
        end

        local placedIndex
        for index, record in ipairs(data.Sanctuary.PlacedAnimals) do
            if record.InstanceId == instanceId then placedIndex = index break end
        end
        if not placedIndex then
            sendSnapshot(player, "That animal is not placed in your Sanctuary.")
            return
        end

        claim(player, data)
        local record = table.remove(data.Sanctuary.PlacedAnimals, placedIndex)
        table.insert(data.AnimalInventory, record)
        DataService:MarkDirty(player)
        sendSnapshot(player, record.DisplayName .. " returned to your collection.")
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastRequestAt[player] = nil
    end)
end

return SanctuaryService
