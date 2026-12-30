local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local AnimalCollectionService = require(ServerScriptService.Services.AnimalCollectionService)
local WildAnimalService = require(ServerScriptService.Services.WildAnimalService)
local AreaService = require(ServerScriptService.Services.AreaService)

local EncounterService = {}
local active = {}
local lastActionAt = {}

local ENCOUNTER_TIMEOUT = 18
local BASE_ATTRACTION_RADIUS = 30
local BASE_ATTRACTION_TIME = 3.2
local BATTLE_TIMEOUT = 35
local ACTION_COOLDOWN = 0.35
local CATCH_GAIN = 16
local MISS_LOSS = 8
local RARITY_DIFFICULTY = {
    Common = 0, Uncommon = 0.02, Unusual = 0.03, Rare = 0.04,
    Epic = 0.06, Legendary = 0.08, Mythical = 0.10,
    Exotic = 0.12, Secret = 0.15, Apex = 0.18,
}

local function getRemotes()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    return remotes:WaitForChild("RequestCatchAction"), remotes:WaitForChild("CatchState")
end

local function send(player, payload)
    local _, catchState = getRemotes()
    if player.Parent then catchState:FireClient(player, payload) end
end

local function currentTarget(session, now)
    local elapsed = now - session.BattleStartedAt
    local wave = math.sin(elapsed * (1.15 + session.Difficulty) + session.TargetPhase)
    return math.clamp(0.5 + wave * 0.34, 0.12, 0.88)
end

local function clearSession(player, caught)
    local session = active[player]
    if session and session.DiedConnection then
        session.DiedConnection:Disconnect()
        session.DiedConnection = nil
    end
    if session and session.AttractionToken then
        WildAnimalService:EndAttraction(session.AttractionToken)
    end
    if session and session.WildAnimal then
        if caught then
            WildAnimalService:Consume(session.WildAnimal)
        else
            WildAnimalService:Release(session.WildAnimal)
        end
    end
    active[player] = nil
end

local function playerEXPRequired(level)
    local progression = GameConfig.PlayerProgression
    return math.floor(progression.BaseEXPToNextLevel + level * progression.EXPPerLevel
        + level * level * progression.EXPPerLevelSquared)
end

local function awardPlayerEXP(data, rarity)
    local progression = GameConfig.PlayerProgression
    if data.PlayerLevel >= progression.MaximumLevel then return 0, false end
    local gained = progression.CatchEXP[rarity] or progression.CatchEXP.Common
    data.PlayerEXP += gained
    local levelledUp = false
    while data.PlayerLevel < progression.MaximumLevel do
        local required = playerEXPRequired(data.PlayerLevel)
        if data.PlayerEXP < required then break end
        data.PlayerEXP -= required
        data.PlayerLevel += 1
        levelledUp = true
    end
    if data.PlayerLevel >= progression.MaximumLevel then data.PlayerEXP = 0 end
    return gained, levelledUp
end

local function finishCatch(player, session)
    local data = DataService:Get(player)
    if not data then clearSession(player, false) return end
    local record = AnimalCollectionService:AddCaughtAnimal(player, session.AnimalId)
    if not record then
        send(player, {Type = "InventoryFull", Message = "Your animal inventory is full."})
        clearSession(player, false)
        return
    end

    local nominalReward = math.max(1, math.floor(session.Animal.BaseValue * 0.25))
    local reward = math.min(nominalReward, math.max(0, GameConfig.Economy.MaximumCash - data.Cash))
    data.Cash += reward
    local playerEXP, levelledUp = awardPlayerEXP(data, session.Animal.Rarity)
    DataService:MarkDirty(player)
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    local level = stats and stats:FindFirstChild("Level")
    local playerExpValue = stats and stats:FindFirstChild("PlayerEXP")
    if cash then cash.Value = data.Cash end
    if level then level.Value = data.PlayerLevel end
    if playerExpValue then playerExpValue.Value = data.PlayerEXP end

    send(player, {
        Type = "Caught", Animal = record, Reward = reward,
        PlayerEXP = playerEXP, PlayerLevel = data.PlayerLevel,
        PlayerEXPProgress = data.PlayerEXP, LevelledUp = levelledUp,
    })
    local inventoryUpdated = ReplicatedStorage.Remotes:FindFirstChild("InventoryUpdated")
    local snapshot = AnimalCollectionService:GetSnapshot(player)
    if inventoryUpdated and snapshot then inventoryUpdated:FireClient(player, {Type = "Snapshot", Data = snapshot}) end
    clearSession(player, true)
end

function EncounterService:HasActiveEncounter(player)
    return active[player] ~= nil
end

function EncounterService:StartEncounter(player, landingPosition, luck, baitId, areaId)
    if active[player] or typeof(landingPosition) ~= "Vector3" then return false end
    if type(areaId) ~= "string" or not AreaService:IsPlayable(areaId)
        or areaId ~= GameConfig.StartingAreaId then return false end
    local data = DataService:Get(player)
    local selectedBaitId = data and data.EquippedBait
    local bait = selectedBaitId and BaitDatabase[selectedBaitId]
    if not bait or (baitId and baitId ~= selectedBaitId) then return false end

    local attractionPower = math.clamp(tonumber(bait.AttractionPower) or 1, 0.5, 5)
    local attractionRange = math.clamp(tonumber(bait.AttractionRange) or 1, 0.5, 5)
    local attractionRadius = BASE_ATTRACTION_RADIUS * attractionRange
    local attractionChance = math.clamp(0.80 + (attractionPower - 1) * 0.06 + (attractionRange - 1) * 0.15, 0.80, 0.93)
    local attractionDuration = math.clamp(BASE_ATTRACTION_TIME / math.sqrt(attractionRange), 1.5, BASE_ATTRACTION_TIME)

    local session = {
        State = "Attracting",
        Luck = math.clamp(tonumber(luck) or 0, 0, 10),
        BaitId = selectedBaitId,
        AreaId = areaId,
        AttractionRadius = attractionRadius,
        AttractionChance = attractionChance,
        AttractionToken = HttpService:GenerateGUID(false),
    }
    active[player] = session
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        session.DiedConnection = humanoid.Died:Connect(function()
            if active[player] == session then
                send(player, {Type = "Escaped", Message = "Your encounter ended because your character was defeated."})
                clearSession(player, false)
            end
        end)
    end
    WildAnimalService:BeginAttraction(
        landingPosition, attractionRadius, session.AttractionToken, session.AreaId
    )
    send(player, {
        Type = "Attracting",
        Message = "Your bait is attracting nearby animals...",
        AttractionRadius = attractionRadius,
        AttractionDuration = attractionDuration,
    })

    task.delay(attractionDuration, function()
        if active[player] ~= session or not player.Parent then return end
        if math.random() > session.AttractionChance then
            send(player, {Type = "Escaped", Message = "No animal noticed the bait. Try bait with stronger attraction or wider range."})
            clearSession(player, false)
            return
        end

        local candidate = WildAnimalService:FindAndReserveNearby(
            landingPosition, session.AttractionRadius, session.AreaId, session.Luck,
            session.AttractionToken
        )
        if not candidate then
            send(player, {Type = "Escaped", Message = "No wild animals are close enough to this bait. Try another spot."})
            clearSession(player, false)
            return
        end

        session.AnimalId = candidate.Id
        session.Animal = candidate.Data
        session.WildAnimal = candidate.Instance

        local currentData = DataService:Get(player)
        local rod = currentData and RodDatabase[currentData.EquippedRod]
        if not rod then clearSession(player, false) return end

        session.State = "Battle"
        session.BattleStartedAt = os.clock()
        session.TargetPhase = math.random() * math.pi * 2
        session.Difficulty = RARITY_DIFFICULTY[session.Animal.Rarity] or 0
        session.Progress = 0
        session.Tolerance = math.clamp(0.085 * rod.Control, 0.045, 0.14)
        session.Resilience = rod.Resilience
        session.ReelSpeed = rod.ReelSpeed

        send(player, {
            Type = "BattleStarted",
            AnimalId = session.AnimalId,
            AnimalName = session.Animal.DisplayName,
            Rarity = session.Animal.Rarity,
            Progress = 0,
            Target = currentTarget(session, os.clock()),
            Tolerance = session.Tolerance,
            Duration = BATTLE_TIMEOUT,
        })

        task.spawn(function()
            while active[player] == session and session.State == "Battle" and player.Parent do
                send(player, {Type = "TargetUpdate", Target = currentTarget(session, os.clock())})
                task.wait(0.1)
            end
        end)

        task.delay(BATTLE_TIMEOUT, function()
            if active[player] == session and session.State == "Battle" then
                send(player, {Type = "Escaped", Message = "The animal escaped!"})
                clearSession(player, false)
            end
        end)
    end)

    task.delay(ENCOUNTER_TIMEOUT, function()
        if active[player] == session and session.State == "Attracting" then
            send(player, {Type = "Escaped", Message = "The animal wandered away."})
            clearSession(player, false)
        end
    end)
    return true
end

function EncounterService:Start()
    local requestCatchAction = getRemotes()
    requestCatchAction.OnServerEvent:Connect(function(player, indicatorPosition)
        local session = active[player]
        if not session or session.State ~= "Battle" then return end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            send(player, {Type = "Escaped", Message = "Your encounter ended because your character is no longer active."})
            clearSession(player, false)
            return
        end
        if typeof(indicatorPosition) ~= "number"
            or indicatorPosition ~= indicatorPosition
            or math.abs(indicatorPosition) == math.huge
            or indicatorPosition < 0 or indicatorPosition > 1 then return end

        local now = os.clock()
        if lastActionAt[player] and now - lastActionAt[player] < ACTION_COOLDOWN then return end
        lastActionAt[player] = now

        local target = currentTarget(session, now)
        local success = math.abs(indicatorPosition - target) <= session.Tolerance
        if success then
            session.Progress = math.min(100, session.Progress + CATCH_GAIN * session.ReelSpeed)
        else
            session.Progress = math.max(0, session.Progress - MISS_LOSS / session.Resilience)
        end

        if session.Progress >= 100 then
            finishCatch(player, session)
        else
            send(player, {Type = "BattleUpdate", Progress = session.Progress, Target = target, Success = success, Tolerance = session.Tolerance})
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        clearSession(player, false)
        lastActionAt[player] = nil
    end)
end

return EncounterService
