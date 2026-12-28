local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local DataService = {}
local sessions = {}
local saving = {}

local DEFAULT_DATA = {
    Version = GameConfig.DataVersion,
    Cash = GameConfig.StartingCash,
    EXP = GameConfig.StartingEXP,
    ThrowPower = GameConfig.StartingThrowPower,
    EquippedBait = "BasicBerry",
    EquippedRod = "WoodenRod",
    BaitInventory = {BasicBerry = 1},
    RodInventory = {WoodenRod = true},
    AnimalInventory = {},
    DiscoveredAnimals = {},
}

local function clone(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do copy[key] = clone(item) end
    return copy
end

local function reconcile(data)
    if type(data) ~= "table" then data = {} end
    for key, value in pairs(DEFAULT_DATA) do
        if data[key] == nil then data[key] = clone(value) end
    end
    -- Reconcile nested inventories without replacing existing player progress.
    for key, value in pairs(DEFAULT_DATA) do
        if type(value) == "table" then
            if type(data[key]) ~= "table" then data[key] = {} end
            for nestedKey, nestedValue in pairs(value) do
                if data[key][nestedKey] == nil then data[key][nestedKey] = clone(nestedValue) end
            end
        end
    end
    data.Version = GameConfig.DataVersion
    return data
end

function DataService:Get(player)
    return sessions[player]
end

function DataService:Load(player)
    local key = "Player_" .. player.UserId
    local success, result = pcall(function()
        return store:GetAsync(key)
    end)

    if not success then
        warn("[DataService] Load failed for", player.UserId, result)
        player:Kick("Your data could not be loaded. Please rejoin in a moment.")
        return nil
    end

    local data = reconcile(result)
    sessions[player] = data
    return data
end

function DataService:Save(player)
    local data = sessions[player]
    if not data then return true end
    if saving[player] then return false end
    saving[player] = true

    local key = "Player_" .. player.UserId
    local snapshot = clone(data)
    local success, err = pcall(function()
        store:UpdateAsync(key, function()
            return snapshot
        end)
    end)

    saving[player] = nil
    if not success then
        warn("[DataService] Save failed for", player.UserId, err)
        return false
    end
    return true
end

function DataService:Release(player)
    self:Save(player)
    sessions[player] = nil
    saving[player] = nil
end

return DataService