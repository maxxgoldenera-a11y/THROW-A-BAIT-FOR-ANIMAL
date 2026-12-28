local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local AnimalCollectionService = require(ServerScriptService.Services.AnimalCollectionService)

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

local RARITY_WEIGHTS = {
    Common = 600, Uncommon = 260, Rare = 105,
    Epic = 28, Legendary = 6, Mythical = 1,
}
local RARITY_DIFFICULTY = {
    Common = 0, Uncommon = 0.02, Rare = 0.04,
    Epic = 0.06, Legendary = 0.08, Mythical = 0.10,
}
local RARITY_COLORS = {
    Common = Color3.fromRGB(190, 190, 190),
    Uncommon = Color3.fromRGB(100, 220, 120),
    Rare = Color3.fromRGB(80, 160, 255),
    Epic = Color3.fromRGB(190, 100, 255),
    Legendary = Color3.fromRGB(255, 190, 70),
    Mythical = Color3.fromRGB(255, 100, 190),
}

local function getRemotes()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    return remotes:WaitForChild("RequestCatchAction"), remotes:WaitForChild("CatchState")
end

local function send(player, payload)
    local _, catchState = getRemotes()
    if player.Parent then catchState:FireClient(player, payload) end
end

local function chooseAnimal(luck)
    local candidates, totalWeight = {}, 0
    for animalId, animal in pairs(AnimalDatabase) do
        if animal.Area == GameConfig.StartingArea then
            local baseWeight = RARITY_WEIGHTS[animal.Rarity] or 0
            local order = (GameConfig.Rarities[animal.Rarity] or {}).Order or 1
            local weight = baseWeight * (1 + math.max(0, luck) * 0.025 * order)
            if weight > 0 then
                totalWeight += weight
                table.insert(candidates, {Id = animalId, Data = animal, Weight = weight})
            end
        end
    end
    if totalWeight <= 0 then return nil end

    local roll, cursor = math.random() * totalWeight, 0
    for _, candidate in ipairs(candidates) do
        cursor += candidate.Weight
        if roll <= cursor then return candidate end
    end
    return candidates[#candidates]
end

local function rollSize()
    local roll = math.random()
    if roll <= 0.01 then return math.random(55, 150) / 100 end
    if roll <= 0.08 then return math.random(70, 130) / 100 end
    return math.random(85, 115) / 100
end

local function createAnimalMarker(candidate, landingPosition)
    local marker = Instance.new("Part")
    marker.Name = "TemporaryAnimalEncounter"
    marker.Shape = Enum.PartType.Ball
    marker.Size = Vector3.new(2.5, 2.5, 2.5)
    marker.Material = Enum.Material.SmoothPlastic
    marker.Color = RARITY_COLORS[candidate.Data.Rarity] or Color3.new(1, 1, 1)
    marker.Anchored = true
    marker.CanCollide = false
    marker.Position = landingPosition + Vector3.new(12, 1.25, 0)
    marker.Parent = workspace

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EncounterLabel"
    billboard.Size = UDim2.fromOffset(180, 48)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = marker

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0.25
    label.Text = candidate.Data.DisplayName
    label.Parent = billboard

    TweenService:Create(marker, TweenInfo.new(2.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = landingPosition + Vector3.new(0, 1.25, 0),
    }):Play()
    Debris:AddItem(marker, ENCOUNTER_TIMEOUT + BATTLE_TIMEOUT + 3)
    return marker
end

local function currentTarget(session, now)
    local elapsed = now - session.BattleStartedAt
    local wave = math.sin(elapsed * (1.15 + session.Difficulty) + session.TargetPhase)
    return math.clamp(0.5 + wave * 0.34, 0.12, 0.88)
end

local function clearSession(player)
    local session = active[player]
    if session and session.Marker and session.Marker.Parent then session.Marker:Destroy() end
    active[player] = nil
end

local function finishCatch(player, session)
    local data = DataService:Get(player)
    if not data then clearSession(player) return end

    local record = AnimalCollectionService:AddCaughtAnimal(player, session.AnimalId)
    if not record then
        send(player, {Type = "InventoryFull", Message = "Your animal inventory is full."})
        clearSession(player)
        return
    end

    local reward = math.max(1, math.floor(session.Animal.BaseValue * 0.25))
    data.Cash += reward
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash then cash.Value = data.Cash end

    send(player, {Type = "Caught", Animal = record, Reward = reward})
    local inventoryUpdated = ReplicatedStorage.Remotes:FindFirstChild("InventoryUpdated")
    local snapshot = AnimalCollectionService:GetSnapshot(player)
    if inventoryUpdated and snapshot then
        inventoryUpdated:FireClient(player, {Type = "Snapshot", Data = snapshot})
    end
    clearSession(player)
end

function EncounterService:HasActiveEncounter(player)
    return active[player] ~= nil
end

function EncounterService:StartEncounter(player, landingPosition, luck, baitId)
    if active[player] or typeof(landingPosition) ~= "Vector3" then return false end

    local data = DataService:Get(player)
    local selectedBaitId = data and data.EquippedBait
    local bait = selectedBaitId and BaitDatabase[selectedBaitId]
    if not bait or (baitId and baitId ~= selectedBaitId) then return false end

    local attractionPower = math.clamp(tonumber(bait.AttractionPower) or 1, 0.5, 5)
    local attractionRange = math.clamp(tonumber(bait.AttractionRange) or 1, 0.5, 5)
    local attractionRadius = BASE_ATTRACTION_RADIUS * attractionRange
    local attractionChance = math.clamp(
        0.80 + (attractionPower - 1) * 0.06 + (attractionRange - 1) * 0.15,
        0.80,
        0.93
    )
    local attractionDuration = math.clamp(
        BASE_ATTRACTION_TIME / math.sqrt(attractionRange),
        1.5,
        BASE_ATTRACTION_TIME
    )

    local session = {
        State = "Attracting",
        Marker = nil,
        Luck = luck,
        BaitId = selectedBaitId,
        AttractionPower = attractionPower,
        AttractionRange = attractionRange,
        AttractionRadius = attractionRadius,
        AttractionChance = attractionChance,
    }
    active[player] = session
    send(player, {
        Type = "Attracting",
        Message = "Your bait is attracting animals...",
        AttractionRadius = attractionRadius,
        AttractionDuration = attractionDuration,
    })

    task.delay(attractionDuration, function()
        if active[player] ~= session or not player.Parent then return end
        if math.random() > session.AttractionChance then
            send(player, {
                Type = "Escaped",
                Message = "No animal noticed the bait. Try bait with stronger attraction or wider range.",
            })
            clearSession(player)
            return
        end

        local candidate = chooseAnimal(session.Luck)
        if not candidate then
            send(player, {Type = "Escaped", Message = "No animals are available in this area yet."})
            clearSession(player)
            return
        end

        session.AnimalId = candidate.Id
        session.Animal = candidate.Data
        session.Marker = createAnimalMarker(candidate, landingPosition)

        local currentData = DataService:Get(player)
        local rod = currentData and RodDatabase[currentData.EquippedRod]
        if not rod then
            clearSession(player)
            return
        end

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
                clearSession(player)
            end
        end)
    end)

    task.delay(ENCOUNTER_TIMEOUT, function()
        if active[player] == session and session.State == "Attracting" then
            send(player, {Type = "Escaped", Message = "The animal wandered away."})
            clearSession(player)
        end
    end)
    return true
end

function EncounterService:Start()
    local requestCatchAction = getRemotes()
    requestCatchAction.OnServerEvent:Connect(function(player, indicatorPosition)
        local session = active[player]
        if not session or session.State ~= "Battle" then return end
        if typeof(indicatorPosition) ~= "number"
            or indicatorPosition ~= indicatorPosition
            or math.abs(indicatorPosition) == math.huge
            or indicatorPosition < 0 or indicatorPosition > 1 then
            return
        end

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
            send(player, {
                Type = "BattleUpdate",
                Progress = session.Progress,
                Target = target,
                Success = success,
                Tolerance = session.Tolerance,
            })
        end
    end)

    Players.PlayerRemoving:Connect(function(player)
        clearSession(player)
        lastActionAt[player] = nil
    end)
end

return EncounterService
