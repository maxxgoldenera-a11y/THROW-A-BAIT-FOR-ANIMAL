local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local MutationDatabase = require(ReplicatedStorage.Shared.MutationDatabase)
local AreaDatabase = require(ReplicatedStorage.Shared.AreaDatabase)
local store = DataStoreService:GetDataStore(GameConfig.DataStoreName)

local DataService = {}
local sessions = {}
local saving = {}
local loading = {}
local releasing = {}
local revisions = {}
local savedRevisions = {}
local lockOwners = {}
local lostSessions = {}
local pendingReleaseRetries = {}
local departing = setmetatable({}, {__mode = "k"})

local SESSION_LEASE_SECONDS = 120
local SESSION_HEARTBEAT_SECONDS = 30
local serverId = game.JobId ~= "" and game.JobId or game:GetService("HttpService"):GenerateGUID(false)

local MAX_STAT_VALUE = GameConfig.Economy.MaximumCash
local MAX_THROW_POWER = 100000
local MAX_ANIMAL_RECORDS = GameConfig.Collection.MaxAnimals
local DEFAULT_DATA = {
    Version = GameConfig.DataVersion,
    Cash = GameConfig.StartingCash,
    EXP = GameConfig.StartingEXP,
    ThrowPower = GameConfig.StartingThrowPower,
    PlayerLevel = GameConfig.StartingPlayerLevel,
    PlayerEXP = GameConfig.StartingPlayerEXP,
    EquippedBait = "BasicBerry",
    EquippedRod = "WoodenRod",
    BaitInventory = { BasicBerry = 1 },
    RodInventory = { WoodenRod = true },
    AnimalInventory = {},
    Sanctuary = {PlacedAnimals = {}, LastClaimAt = 0, IncomeRemainder = 0},
    DiscoveredAnimals = {},
    UnlockedAreas = {EnchantedMeadow = true},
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
            and AnimalDatabase[record.AnimalId] ~= nil then
            local animal = AnimalDatabase[record.AnimalId]
            local size = record.SizeMultiplier
            local caughtAt = record.CaughtAt

            if isFiniteNumber(size) and size >= 0.1 and size <= 10
                and isFiniteNumber(caughtAt) and caughtAt >= 0 then
                seenIds[record.InstanceId] = true
                local mutationId = type(record.Mutation) == "string" and MutationDatabase[record.Mutation] and record.Mutation or "Normal"
                local mutation = MutationDatabase[mutationId]
                table.insert(inventory, {
                    InstanceId = record.InstanceId,
                    AnimalId = record.AnimalId,
                    DisplayName = animal.DisplayName,
                    Rarity = animal.Rarity,
                    SizeMultiplier = size,
                    Mutation = mutationId,
                    MutationMultiplier = mutation.IncomeMultiplier,
                    BaseValue = math.floor(animal.BaseValue),
                    CaughtAt = math.floor(caughtAt),
                })
            end
        end
    end
    return inventory
end

local function sanitizePlacedAnimals(source)
    local placed = sanitizeAnimalInventory(source)
    local unique = {}
    local result = {}
    for _, record in ipairs(placed) do
        if #result >= GameConfig.Sanctuary.MaximumPlacedAnimals then break end
        if not unique[record.InstanceId] then
            unique[record.InstanceId] = true
            table.insert(result, record)
        end
    end
    return result, unique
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

local function sanitizeUnlockedAreas(source)
    local unlocked = {EnchantedMeadow = true}
    if type(source) ~= "table" then return unlocked end
    for areaId, isUnlocked in pairs(source) do
        local definition = AreaDatabase[areaId]
        if type(areaId) == "string" and type(definition) == "table"
            and type(definition.Order) == "number" and isUnlocked == true then
            unlocked[areaId] = true
        end
    end
    return unlocked
end

local function reconcile(data)
    if type(data) ~= "table" then data = {} end

    local sanitized = clone(DEFAULT_DATA)
    sanitized.Cash = safeInteger(data.Cash, DEFAULT_DATA.Cash, 0, MAX_STAT_VALUE)
    sanitized.EXP = safeInteger(data.EXP, DEFAULT_DATA.EXP, 0, MAX_STAT_VALUE)
    sanitized.ThrowPower = safeInteger(data.ThrowPower, DEFAULT_DATA.ThrowPower, 1, MAX_THROW_POWER)
    -- Version 1 EXP belongs to Throw Power training; preserve it unchanged.
    sanitized.PlayerLevel = safeInteger(data.PlayerLevel, DEFAULT_DATA.PlayerLevel, 1, GameConfig.PlayerProgression.MaximumLevel)
    sanitized.PlayerEXP = safeInteger(data.PlayerEXP, DEFAULT_DATA.PlayerEXP, 0, MAX_STAT_VALUE)
    if sanitized.PlayerLevel >= GameConfig.PlayerProgression.MaximumLevel then
        sanitized.PlayerEXP = 0
    end
    sanitized.BaitInventory = sanitizeBaitInventory(data.BaitInventory)
    sanitized.RodInventory = sanitizeRodInventory(data.RodInventory)
    sanitized.AnimalInventory = sanitizeAnimalInventory(data.AnimalInventory)
    local sanctuarySource = type(data.Sanctuary) == "table" and data.Sanctuary or {}
    local placed, placedIds = sanitizePlacedAnimals(sanctuarySource.PlacedAnimals)
    sanitized.Sanctuary = {
        PlacedAnimals = placed,
        LastClaimAt = safeInteger(sanctuarySource.LastClaimAt, os.time(), 0, os.time()),
        IncomeRemainder = isFiniteNumber(sanctuarySource.IncomeRemainder)
            and math.clamp(sanctuarySource.IncomeRemainder, 0, 0.999999) or 0,
    }
    local availableInventory = {}
    for _, record in ipairs(sanitized.AnimalInventory) do
        if not placedIds[record.InstanceId] then
            table.insert(availableInventory, record)
        end
    end
    sanitized.AnimalInventory = availableInventory
    sanitized.DiscoveredAnimals = sanitizeDiscoveredAnimals(data.DiscoveredAnimals)
    sanitized.UnlockedAreas = sanitizeUnlockedAreas(data.UnlockedAreas)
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
    if departing[player] then return nil end
    while loading[player] do
        task.wait(0.1)
    end
    if departing[player] then return nil end
    if sessions[player] then return sessions[player] end
    loading[player] = true

    local key = "Player_" .. player.UserId
    local owner = serverId .. ":" .. game:GetService("HttpService"):GenerateGUID(false)
    local blockedBySession = false
    local futureVersion = false
    local success, result = pcall(function()
        return store:UpdateAsync(key, function(current)
            blockedBySession = false
            futureVersion = false
            if type(current) ~= "table" then current = {} end

            if isFiniteNumber(current.Version) and current.Version > GameConfig.DataVersion then
                futureVersion = true
                return nil
            end

            local lock = current._SessionLock
            if type(lock) == "table"
                and isFiniteNumber(lock.ExpiresAt)
                and lock.ExpiresAt > os.time()
                and lock.Owner ~= owner then
                blockedBySession = true
                return nil
            end

            local updated = clone(current)
            updated._SessionLock = {
                Owner = owner,
                ExpiresAt = os.time() + SESSION_LEASE_SECONDS,
            }
            return updated
        end)
    end)

    loading[player] = nil

    if not success then
        warn("[DataService] Load/session-lock acquisition failed for", player.UserId, result)
        if player.Parent then player:Kick("Your data could not be loaded. Please rejoin in a moment.") end
        return nil
    end

    if departing[player] or not player.Parent then
        if type(result) == "table" then
            pcall(function()
                store:UpdateAsync(key, function(current)
                    if type(current) == "table" and type(current._SessionLock) == "table"
                        and current._SessionLock.Owner == owner then
                        local updated = clone(current)
                        updated._SessionLock = nil
                        return updated
                    end
                    return nil
                end)
            end)
        end
        return nil
    end

    if futureVersion then
        warn("[DataService] Profile version is newer than this server for", player.UserId)
        player:Kick("Your saved data requires a newer game version. Please update and rejoin.")
        return nil
    end

    if blockedBySession or type(result) ~= "table"
        or type(result._SessionLock) ~= "table"
        or result._SessionLock.Owner ~= owner then
        if player.Parent then
            player:Kick("Your data is already active in another server. Please try again shortly.")
        end
        return nil
    end

    local data = reconcile(result)
    sessions[player] = data
    revisions[player] = 1
    savedRevisions[player] = 0
    lockOwners[player] = owner
    lostSessions[player] = nil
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

        if lostSessions[player] then break end
        local owner = lockOwners[player]
        if not owner then break end
        local snapshot = clone(data)
        local updatedProfile
        local success, err = pcall(function()
            updatedProfile = store:UpdateAsync(key, function(current)
                if type(current) ~= "table"
                    or type(current._SessionLock) ~= "table"
                    or current._SessionLock.Owner ~= owner then
                    return nil
                end
                snapshot._SessionLock = {
                    Owner = owner,
                    ExpiresAt = os.time() + SESSION_LEASE_SECONDS,
                }
                return snapshot
            end)
        end)

        if not success then
            warn("[DataService] Save failed for", player.UserId, err)
            break
        end
        if type(updatedProfile) ~= "table"
            or type(updatedProfile._SessionLock) ~= "table"
            or updatedProfile._SessionLock.Owner ~= owner then
            lostSessions[player] = true
            warn("[DataService] Session lock ownership lost for", player.UserId)
            if player.Parent then
                player:Kick("Your data session is no longer active. Please rejoin to protect your progress.")
            end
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

local function clearLocalSession(player)
    sessions[player] = nil
    revisions[player] = nil
    savedRevisions[player] = nil
    lockOwners[player] = nil
    lostSessions[player] = nil
    pendingReleaseRetries[player] = nil
end

function DataService:Release(player)
    departing[player] = true
    if releasing[player] then
        while releasing[player] do task.wait(0.1) end
        return
    end
    releasing[player] = true
    pendingReleaseRetries[player] = nil

    -- PlayerRemoving may run before an asynchronous profile load has completed.
    -- In that case Load owns cleanup of any lock it acquires after this point.
    if not sessions[player] then
        clearLocalSession(player)
        releasing[player] = nil
        -- A profile load may still be in flight. Keep the departure marker until
        -- Load finishes and removes any lock it acquired; otherwise a late load
        -- could create an orphaned in-memory session after PlayerRemoving.
        -- The weak-key departure marker remains until the Player instance is collected.
        return
    end

    -- If another server owns the profile now, this server must never write it again.
    if lostSessions[player] then
        clearLocalSession(player)
        releasing[player] = nil
        return
    end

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
        local owner = lockOwners[player]
        local released = false
        if owner then
            for attempt = 1, 3 do
                local success, result = pcall(function()
                    return store:UpdateAsync("Player_" .. player.UserId, function(current)
                        if type(current) ~= "table"
                            or type(current._SessionLock) ~= "table"
                            or current._SessionLock.Owner ~= owner then
                            return nil
                        end
                        local updated = clone(current)
                        updated._SessionLock = nil
                        return updated
                    end)
                end)
                released = success and type(result) == "table"
                    and (result._SessionLock == nil or result._SessionLock.Owner ~= owner)
                if released then break end
                if attempt < 3 then task.wait(attempt) end
            end
        end

        if released then
            clearLocalSession(player)
        else
            saved = false
            warn("[DataService] Saved profile but could not confirm session-lock release for", player.UserId)
        end
    end

    if not saved then
        warn("[DataService] Retaining session for background save/release retry", player.UserId)
        pendingReleaseRetries[player] = true
    end

    releasing[player] = nil
end

function DataService:StartAutosave()
    task.spawn(function()
        while true do
            task.wait(60)
            for player in pairs(sessions) do
                if not releasing[player] then
                    task.spawn(function() self:Save(player) end)
                end
            end
        end
    end)

    -- A disconnect can coincide with a temporary DataStore outage. Keep retrying
    -- the final save and lease removal instead of leaving a disconnected profile locked.
    task.spawn(function()
        while true do
            task.wait(15)
            for player in pairs(pendingReleaseRetries) do
                if not player.Parent and not releasing[player] then
                    task.spawn(function() self:Release(player) end)
                end
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(SESSION_HEARTBEAT_SECONDS)
            for player in pairs(sessions) do
                local owner = lockOwners[player]
                if owner and not lostSessions[player] and not releasing[player] then
                    task.spawn(function()
                        local success, result = pcall(function()
                            return store:UpdateAsync("Player_" .. player.UserId, function(current)
                                if type(current) ~= "table"
                                    or type(current._SessionLock) ~= "table"
                                    or current._SessionLock.Owner ~= owner then
                                    return nil
                                end
                                local updated = clone(current)
                                updated._SessionLock.ExpiresAt = os.time() + SESSION_LEASE_SECONDS
                                return updated
                            end)
                        end)

                        if success then
                            if sessions[player] and not releasing[player]
                                and (type(result) ~= "table"
                                    or type(result._SessionLock) ~= "table"
                                    or result._SessionLock.Owner ~= owner) then
                                lostSessions[player] = true
                                warn("[DataService] Session heartbeat lost ownership for", player.UserId)
                                if player.Parent then
                                    player:Kick("Your data session expired. Please rejoin to protect your progress.")
                                end
                            end
                        else
                            warn("[DataService] Session heartbeat failed for", player.UserId, result)
                        end
                    end)
                end
            end
        end
    end)
end

return DataService
