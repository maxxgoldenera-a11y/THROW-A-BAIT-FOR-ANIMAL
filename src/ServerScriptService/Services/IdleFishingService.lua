local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local AnimalCollectionService = require(ServerScriptService.Services.AnimalCollectionService)
local EncounterService = require(ServerScriptService.Services.EncounterService)
local AreaService = require(ServerScriptService.Services.AreaService)

local IdleFishingService = {}
local active = {}
local lastRequestAt = {}
local REQUEST_COOLDOWN = 0.5

local function notify(player, payload)
    local remote = ReplicatedStorage.Remotes:FindFirstChild("IdleFishingUpdated")
    if remote and player.Parent then remote:FireClient(player, payload) end
end

local function findNearbySpot(root, areaId)
    local rootFolder = Workspace:FindFirstChild("IdleFishingSpots")
    local areaFolder = rootFolder and rootFolder:FindFirstChild(areaId)
    if not areaFolder and areaId == GameConfig.StartingAreaId then
        areaFolder = rootFolder and rootFolder:FindFirstChild(GameConfig.StartingArea)
    end
    if not areaFolder then return nil end
    local closest, closestDistance
    for _, item in ipairs(areaFolder:GetDescendants()) do
        -- Only explicitly named spot parts are valid; decorative BaseParts must not
        -- accidentally become unattended fishing stations.
        if item:IsA("BasePart") and item.Name == "IdleFishingSpot" then
            local distance = (root.Position - item.Position).Magnitude
            if distance <= GameConfig.IdleFishing.MaximumDistanceFromSpot
                and (not closestDistance or distance < closestDistance) then
                closest = item
                closestDistance = distance
            end
        end
    end
    return closest
end

local function chooseAnimal(areaId)
    local candidates = {}
    local totalWeight = 0
    local countByRarity = {}
    for _, animal in pairs(AnimalDatabase) do
        if (animal.AreaId or animal.Area) == areaId then
            countByRarity[animal.Rarity] = (countByRarity[animal.Rarity] or 0) + 1
        end
    end

    -- Keep Idle Fishing's rarity mix independent of how many species a tier has.
    for animalId, animal in pairs(AnimalDatabase) do
        if (animal.AreaId or animal.Area) == (GameConfig.StartingAreaId or GameConfig.StartingArea) then
            local tierWeight = GameConfig.IdleFishing.EligibleRarityWeights[animal.Rarity] or 0
            local speciesCount = countByRarity[animal.Rarity] or 0
            local weight = speciesCount > 0 and tierWeight / speciesCount or 0
            if weight > 0 then
                totalWeight += weight
                table.insert(candidates, {Id = animalId, Data = animal, Weight = weight})
            end
        end
    end
    if totalWeight <= 0 then return nil end
    local roll = math.random() * totalWeight
    local cursor = 0
    for _, candidate in ipairs(candidates) do
        cursor += candidate.Weight
        if roll <= cursor then return candidate end
    end
    return candidates[#candidates]
end

local function updateStats(player, data)
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return end
    local cash = stats:FindFirstChild("Cash")
    local level = stats:FindFirstChild("Level")
    local exp = stats:FindFirstChild("PlayerEXP")
    if cash then cash.Value = data.Cash end
    if level then level.Value = data.PlayerLevel end
    if exp then exp.Value = data.PlayerEXP end
end

local function requiredEXP(level)
    local p = GameConfig.PlayerProgression
    return math.floor(p.BaseEXPToNextLevel + level * p.EXPPerLevel
        + level * level * p.EXPPerLevelSquared)
end

local function awardIdleEXP(data, rarity)
    local base = GameConfig.PlayerProgression.CatchEXP[rarity]
        or GameConfig.PlayerProgression.CatchEXP.Common
    local gained = math.max(1, math.floor(base * GameConfig.IdleFishing.EXPRewardRate))
    local progression = GameConfig.PlayerProgression
    if data.PlayerLevel >= progression.MaximumLevel then return 0, false end
    data.PlayerEXP += gained
    local levelledUp = false
    while data.PlayerLevel < progression.MaximumLevel do
        local required = requiredEXP(data.PlayerLevel)
        if data.PlayerEXP < required then break end
        data.PlayerEXP -= required
        data.PlayerLevel += 1
        levelledUp = true
    end
    if data.PlayerLevel >= progression.MaximumLevel then data.PlayerEXP = 0 end
    return gained, levelledUp
end

local function stop(player, reason)
    local session = active[player]
    if not session then return end
    active[player] = nil
    if session.DiedConnection then
        session.DiedConnection:Disconnect()
        session.DiedConnection = nil
    end
    notify(player, {Type = "Stopped", Message = reason or "Idle Fishing stopped."})
end

local function validateSession(player, session)
    local data = DataService:Get(player)
    if not data then return false, "Player data is unavailable." end
    local areaContext = AreaService:GetAreaForPlayer(player)
    if not areaContext or not areaContext.IsPlayable or areaContext.Id ~= session.AreaId then
        return false, "You left this area's playable boundary."
    end
    if AnimalCollectionService:IsFull(player) then return false, "Animal collection is full." end
    if EncounterService:HasActiveEncounter(player) then return false, "An active catch encounter has started." end
    if not data.EquippedRod or not RodDatabase[data.EquippedRod]
        or not data.EquippedBait or not BaitDatabase[data.EquippedBait] then
        return false, "Equip a valid rod and bait first."
    end
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then
        return false, "Your character is not ready."
    end
    if not session.Spot or not session.Spot.Parent
        or (root.Position - session.Spot.Position).Magnitude > GameConfig.IdleFishing.MaximumDistanceFromSpot then
        return false, "You moved too far from the Idle Fishing Spot."
    end
    return true, data
end

local function awardCycle(player, session)
    local valid, dataOrReason = validateSession(player, session)
    if not valid then stop(player, dataOrReason) return false end
    local data = dataOrReason
    local candidate = chooseAnimal(session.AreaId)
    if not candidate then stop(player, "No eligible animals are configured for this area.") return false end

    local record = AnimalCollectionService:AddCaughtAnimal(player, candidate.Id)
    if not record then stop(player, "Animal collection is full.") return false end

    local nominalCash = math.max(1, math.floor(candidate.Data.BaseValue * GameConfig.IdleFishing.CashRewardRate))
    local cash = math.min(nominalCash, math.max(0, GameConfig.Economy.MaximumCash - data.Cash))
    data.Cash += cash
    local exp, levelledUp = awardIdleEXP(data, candidate.Data.Rarity)
    DataService:MarkDirty(player)
    updateStats(player, data)

    session.Cycles += 1
    notify(player, {
        Type = "CycleResult",
        Animal = record.DisplayName,
        Rarity = record.Rarity,
        Mutation = record.Mutation,
        Cash = cash,
        EXP = exp,
        PlayerLevel = data.PlayerLevel,
        LevelledUp = levelledUp,
        CyclesRemaining = math.max(0, GameConfig.IdleFishing.MaximumCyclesPerSession - session.Cycles),
    })
    if session.Cycles >= GameConfig.IdleFishing.MaximumCyclesPerSession then
        stop(player, "Session limit reached. Take a break before starting again.")
        return false
    end
    return true
end

function IdleFishingService:IsActive(player)
    return active[player] ~= nil
end

function IdleFishingService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    remotes.RequestIdleFishing.OnServerEvent:Connect(function(player, action)
        local now = os.clock()
        if lastRequestAt[player] and now - lastRequestAt[player] < REQUEST_COOLDOWN then return end
        lastRequestAt[player] = now

        if action == "Stop" then
            stop(player, "You stopped Idle Fishing.")
            return
        end
        if action ~= "Start" or active[player] then return end

        local data = DataService:Get(player)
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not data or not root or not humanoid or humanoid.Health <= 0 then
            notify(player, {Type = "Error", Message = "Your character or player data is not ready."})
            return
        end
        if EncounterService:HasActiveEncounter(player) then
            notify(player, {Type = "Error", Message = "Finish your active catch first."})
            return
        end
        if AnimalCollectionService:IsFull(player) then
            notify(player, {Type = "Error", Message = "Animal collection is full."})
            return
        end
        if not RodDatabase[data.EquippedRod] or not BaitDatabase[data.EquippedBait] then
            notify(player, {Type = "Error", Message = "Equip a valid rod and bait first."})
            return
        end

        local areaContext = AreaService:GetAreaForPlayer(player)
        if not areaContext or not areaContext.IsPlayable then
            notify(player, {Type = "Error", Message = "This area is not available for Idle Fishing yet."})
            return
        end

        local spot = findNearbySpot(root, areaContext.Id)
        if not spot then
            notify(player, {Type = "Error", Message = "Move close to a marked Idle Fishing Spot first."})
            return
        end

        local session = {Spot = spot, Cycles = 0, AreaId = areaContext.Id}
        active[player] = session
        session.DiedConnection = humanoid.Died:Connect(function()
            if active[player] == session then
                stop(player, "Your character was defeated. Idle Fishing ended.")
            end
        end)
        notify(player, {
            Type = "Started",
            Message = "Idle Fishing started. Stay near this spot.",
            CycleSeconds = GameConfig.IdleFishing.CycleSeconds,
            MaximumCycles = GameConfig.IdleFishing.MaximumCyclesPerSession,
        })

        task.spawn(function()
            local nextCycle = os.clock() + GameConfig.IdleFishing.CycleSeconds
            while active[player] == session and player.Parent do
                task.wait(2)
                if active[player] ~= session then break end
                local ok, reason = validateSession(player, session)
                if not ok then stop(player, reason) break end
                if os.clock() >= nextCycle then
                    if not awardCycle(player, session) then break end
                    nextCycle = os.clock() + GameConfig.IdleFishing.CycleSeconds
                end
            end
        end)
    end)

    Players.PlayerRemoving:Connect(function(player)
        stop(player, "Player left the server.")
        lastRequestAt[player] = nil
    end)
end

return IdleFishingService
