local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local DataService = {}
local sessions = {}
local saving = {}
local loading = {}
local releasing = {}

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

local function reconcile(data)
    if type(data) ~= "table" then data = {} end
    for key, defaultValue in pairs(DEFAULT_DATA) do
        if data[key] == nil then
            data[key] = clone(defaultValue)
        elseif type(defaultValue) == "table" and type(data[key]) ~= "table" then
            data[key] = clone(defaultValue)
        end
    end

    for key, defaultValue in pairs(DEFAULT_DATA) do
        if type(defaultValue) == "table" then
            for nestedKey, nestedValue in pairs(defaultValue) do
                if data[key][nestedKey] == nil then
                    data[key][nestedKey] = clone(nestedValue)
                end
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
    if sessions[player] then return sessions[player] end
    if loading[player] then return nil end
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

    local data = reconcile(result)
    sessions[player] = data
    return data
end

function DataService:Save(player)
    local data = sessions[player]
    if not data then return true end
    if saving[player] then return false end

    saving[player] = true
    local snapshot = clone(data)
    local key = "Player_" .. player.UserId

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
    if releasing[player] then return end
    releasing[player] = true

    -- Retry transient DataStore failures. Keep the session in memory if every
    -- attempt fails so the autosave/shutdown path still has a chance to save it.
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
                if player.Parent and not releasing[player] then
                    task.spawn(function()
                        self:Save(player)
                    end)
                end
            end
        end
    end)
end

return DataService
