local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local DataService = {}
local sessions = {}
local saving = {}
local loading = {}
local releasing = {}
local revisions = {}
local savedRevisions = {}

local MAX_STAT_VALUE = 2000000000
local MAX_THROW_POWER = 100000
local MAX_ANIMAL_RECORDS = GameConfig.Collection.MaxAnimals
local DEFAULT_DATA = {
    Version = GameConfig.DataVersion,
    Cash = GameConfig.StartingCash,
    EXP = GameConfig.StartingEXP,
    ThrowPower = GameConfig.StartingThrowPower,
    EquippedBait = "BasicBerry",
    EquippedRod = "WoodenRod",
    BaitInventory = { BasicBerry = 1 },
    RodInventory = { WoodenRod = true },
    AnimalInventory = {},
    DiscoveredAnimals = {},
}

local function clone(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do copy[key] = clone(item) end
    return copy
end

local function isFiniteNumber(value)
    return type(value) == "number"
        and value == value
        and value > -math.huge
        and value < math.huge
end

local function safeInteger(value, fallback, minimum, maximum)
    if not isFiniteNumber(value) then return fallback end
    return math.clamp(math.floor(value), minimum, maximum)
end

local function sanitizeBaitInventory(source)
    local inventory = { BasicBerry = 1 }
    if type(source) ~= "table" then return inventory end

    for itemId, count in pairs(source) do
        if type(itemId) == "string" and BaitDatabase[itemId] then
            local owned = safeInteger(count, 0, 0, 1)
            if owned > 0 then inventory[itemId] = owned end
        end
    end
    return inventory
end

local function sanitizeRodInventory(source)
    local inventory = { WoodenRod = true }
    if type(source) ~= "table" then return inventory end

    for itemId, owned in pairs(source) do
        if type(itemId) == "string" and RodDatabase[itemId] and owned == true then
            inventory[itemId] = true
        end
    end
    return inventory
end

local function sanitizeAnimalInventory(source)
    local inventory = {}
    local seenIds = {}
    if type(source) ~= "table" then return inventory end

    for _, record in ipairs(source) do
        if #inventory >= MAX_ANIMAL_RECORDS then break end
        if type(record) == "table"
            and type(record.InstanceId) == "string"
            and #record.InstanceId > 0
            and #record.InstanceId <= 80
            and not seenIds[record.InstanceId]
            and type(record.AnimalId) == "string"
            and #record.AnimalId > 0
            and #record.AnimalId <= 64
            and type(record.DisplayName) == "string"
            and #record.DisplayName > 0
            and #record.DisplayName <= 80
            and type(record.Rarity) == "string"
            and GameConfig.Rarities[record.Rarity] ~= nil then
            local size = record.SizeMultiplier
            local baseValue = record.BaseValue
            local caughtAt = record.CaughtAt

            if isFiniteNumber(size) and size >= 0.1 and size <= 10
                and isFiniteNumber(baseValue) and baseValue >= 0 and baseValue <= MAX_STAT_VALUE
                and isFiniteNumber(caughtAt) and caughtAt >= 0 then
                seenIds[record.InstanceId] = true
                table.insert(inventory, {
                    InstanceId = record.InstanceId,
                    AnimalId = record.AnimalId,
                    DisplayName = record.DisplayName,
                    Rarity = record.Rarity,
                    SizeMultiplier = size,
                    BaseValue = math.floor(baseValue),
                    CaughtAt = math.floor(caughtAt),
                })
            end
        end
    end
    return inventory
end

local function sanitizeDiscoveredAnimals(source)
    local discovered = {}
    if type(source) ~= "table" then return discovered end

    for animalId, isDiscovered in pairs(source) do
        if type(animalId) == "string"
            and AnimalDatabase[animalId] ~= nil
            and isDiscovered == true then
            discovered[animalId] = true
        end
    end
    return discovered
end

local function reconcile(data)
    if type(data) ~= "table" then data = {} end

    local sanitized = clone(DEFAULT_DATA)
    sanitized.Cash = safeInteger(data.Cash, DEFAULT_DATA.Cash, 0, MAX_STAT_VALUE)
    sanitized.EXP = safeInteger(data.EXP, DEFAULT_DATA.EXP, 0, MAX_STAT_VALUE)
    sanitized.ThrowPower = safeInteger(data.ThrowPower, DEFAULT_DATA.ThrowPower, 1, MAX_THROW_POWER)
    sanitized.BaitInventory = sanitizeBaitInventory(data.BaitInventory)
    sanitized.RodInventory = sanitizeRodInventory(data.RodInventory)
    sanitized.AnimalInventory = sanitizeAnimalInventory(data.AnimalInventory)
    sanitized.DiscoveredAnimals = sanitizeDiscoveredAnimals(data.DiscoveredAnimals)
    for _, record in ipairs(sanitized.AnimalInventory) do
        if AnimalDatabase[record.AnimalId] then
            sanitized.DiscoveredAnimals[record.AnimalId] = true
        end
    end

    if type(data.EquippedBait) == "string"
        and BaitDatabase[data.EquippedBait]
        and (sanitized.BaitInventory[data.EquippedBait] or 0) > 0 then
        sanitized.EquippedBait = data.EquippedBait
    end

    if type(data.EquippedRod) == "string"
        and RodDatabase[data.EquippedRod]
        and sanitized.RodInventory[data.EquippedRod] == true then
        sanitized.EquippedRod = data.EquippedRod
    end

    sanitized.Version = GameConfig.DataVersion
    return sanitized
end

function DataService:Get(player)
    return sessions[player]
end

-- Call after every successful mutation to the in-memory profile.
function DataService:MarkDirty(player)
    if not sessions[player] then return false end
    revisions[player] = (revisions[player] or 0) + 1
    return true
end

function DataService:Load(player)
    while loading[player] do
        task.wait(0.1)
    end
    if sessions[player] then return sessions[player] end
    loading[player] = true

    local key = "Player_" .. player.UserId
    local success, result = pcall(function()
        return store:GetAsync(key)
    end)

    loading[player] = nil

    if not success then
        warn("[DataService] Load failed for", player.UserId, result)
        if player.Parent then
            player:Kick("Your data could not be loaded. Please rejoin in a moment.")
        end
        return nil
    end

    if not player.Parent then return nil end

    if type(result) == "table"
        and isFiniteNumber(result.Version)
        and result.Version > GameConfig.DataVersion then
        warn("[DataService] Profile version is newer than this server for", player.UserId)
        player:Kick("Your saved data requires a newer game version. Please update and rejoin.")
        return nil
    end

    local data = reconcile(result)
    sessions[player] = data
    revisions[player] = 1
    savedRevisions[player] = 0
    return data
end

function DataService:Save(player)
    local data = sessions[player]
    if not data then return true end
    if saving[player] then return false end

    saving[player] = true
    local key = "Player_" .. player.UserId
    local allSaved = false

    -- A mutation during a DataStore request leaves the profile dirty.
    -- Make a bounded follow-up pass so ordinary concurrent updates are captured.
    for pass = 1, 3 do
        local revision = revisions[player] or 0
        if (savedRevisions[player] or 0) >= revision then
            allSaved = true
            break
        end

        local snapshot = clone(data)
        local success, err = pcall(function()
            store:UpdateAsync(key, function()
                return snapshot
            end)
        end)

        if not success then
            warn("[DataService] Save failed for", player.UserId, err)
            break
        end

        savedRevisions[player] = revision
        if (revisions[player] or 0) == revision then
            allSaved = true
            break
        end
    end

    saving[player] = nil
    return allSaved
end

function DataService:Release(player)
    if releasing[player] then
        while releasing[player] do task.wait(0.1) end
        return
    end
    releasing[player] = true

    local saved = false
    for attempt = 1, 3 do
        while saving[player] do task.wait(0.1) end
        if self:Save(player) then
            saved = true
            break
        end
        if attempt < 3 then task.wait(attempt) end
    end

    if saved then
        sessions[player] = nil
        revisions[player] = nil
        savedRevisions[player] = nil
    else
        warn("[DataService] Retaining unsaved session in memory for", player.UserId)
    end

    releasing[player] = nil
end

function DataService:StartAutosave()
    task.spawn(function()
        while true do
            task.wait(60)
            for player in pairs(sessions) do
                if not releasing[player] then
                    task.spawn(function()
                        self:Save(player)
                    end)
                end
            end
        end
    end)
end

return DataService
