local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local WildlifeAreaDatabase = require(ReplicatedStorage.Shared.WildlifeAreaDatabase)

local WildAnimalService = {}
local rarityColors = {}
for rarityId, rarityData in pairs(GameConfig.Rarities) do
    rarityColors[rarityId] = rarityData.Color
end
local animalMovementProfiles = {
    Rabbit = {Personality = "Quick", WalkSpeed = 7.0, ApproachSpeed = 9.0, WanderRadius = 13, IdleMin = 2, IdleMax = 4},
    Chicken = {Personality = "Cautious", WalkSpeed = 3.8, ApproachSpeed = 4.8, WanderRadius = 7, IdleMin = 4, IdleMax = 7},
    Duck = {Personality = "Leisurely", WalkSpeed = 3.5, ApproachSpeed = 4.5, WanderRadius = 6, IdleMin = 4, IdleMax = 7},
    Squirrel = {Personality = "Agile", WalkSpeed = 7.5, ApproachSpeed = 9.5, WanderRadius = 14, IdleMin = 2, IdleMax = 4},
    Hedgehog = {Personality = "Slow", WalkSpeed = 2.6, ApproachSpeed = 3.2, WanderRadius = 4, IdleMin = 5, IdleMax = 8},
    Frog = {Personality = "Bouncy", WalkSpeed = 4.8, ApproachSpeed = 6.2, WanderRadius = 8, IdleMin = 3, IdleMax = 5},
    Fox = {Personality = "Agile", WalkSpeed = 7.2, ApproachSpeed = 9.2, WanderRadius = 13, IdleMin = 2, IdleMax = 4},
    Deer = {Personality = "Graceful", WalkSpeed = 5.2, ApproachSpeed = 6.5, WanderRadius = 10, IdleMin = 3, IdleMax = 6},
    Owl = {Personality = "Calm", WalkSpeed = 2.8, ApproachSpeed = 3.6, WanderRadius = 5, IdleMin = 5, IdleMax = 8},
    Bear = {Personality = "Heavy", WalkSpeed = 2.5, ApproachSpeed = 3.0, WanderRadius = 4, IdleMin = 5, IdleMax = 8},
    SpiritWolf = {Personality = "Swift", WalkSpeed = 8.0, ApproachSpeed = 10.0, WanderRadius = 15, IdleMin = 2, IdleMax = 4},
    VerdantStag = {Personality = "Regal", WalkSpeed = 5.5, ApproachSpeed = 6.8, WanderRadius = 11, IdleMin = 3, IdleMax = 6},
    WoodlandMouse = {Personality = "Timid", WalkSpeed = 5.2, ApproachSpeed = 6.0, WanderRadius = 5, IdleMin = 3, IdleMax = 5},
    ForestSongbird = {Personality = "Lively", WalkSpeed = 6.4, ApproachSpeed = 7.2, WanderRadius = 8, IdleMin = 2, IdleMax = 4},
    AcornChipmunk = {Personality = "Playful", WalkSpeed = 7.0, ApproachSpeed = 8.2, WanderRadius = 9, IdleMin = 2, IdleMax = 4},
    RedPanda = {Personality = "Gentle", WalkSpeed = 3.7, ApproachSpeed = 4.5, WanderRadius = 6, IdleMin = 4, IdleMax = 7},
    RiverOtter = {Personality = "Curious", WalkSpeed = 5.5, ApproachSpeed = 6.8, WanderRadius = 8, IdleMin = 3, IdleMax = 5},
    ForestBadger = {Personality = "Steady", WalkSpeed = 3.0, ApproachSpeed = 3.8, WanderRadius = 4, IdleMin = 5, IdleMax = 8},
    RuinsRaccoon = {Personality = "Mischievous", WalkSpeed = 4.8, ApproachSpeed = 5.8, WanderRadius = 7, IdleMin = 3, IdleMax = 5},
    MoonMoth = {Personality = "Drifting", WalkSpeed = 2.8, ApproachSpeed = 3.4, WanderRadius = 6, IdleMin = 4, IdleMax = 7},
    ShadowLynx = {Personality = "Prowling", WalkSpeed = 6.8, ApproachSpeed = 8.4, WanderRadius = 10, IdleMin = 3, IdleMax = 5},
    RuneboundWolf = {Personality = "Swift", WalkSpeed = 7.5, ApproachSpeed = 9.0, WanderRadius = 12, IdleMin = 3, IdleMax = 5},
    MoonveilStag = {Personality = "Ethereal", WalkSpeed = 5.0, ApproachSpeed = 6.0, WanderRadius = 8, IdleMin = 4, IdleMax = 7},
    HollowWisp = {Personality = "Spectral", WalkSpeed = 3.2, ApproachSpeed = 4.0, WanderRadius = 5, IdleMin = 5, IdleMax = 8},
}

local function getMovementProfile(animal)
    local animalId = animal and animal:GetAttribute("AnimalId")
    return animalMovementProfiles[animalId] or {
        Personality = "Balanced", WalkSpeed = 4.5, ApproachSpeed = 5.5,
        WanderRadius = GameConfig.Wildlife.WanderRadius, IdleMin = 3, IdleMax = 6,
    }
end

-- Environmental behavior is presentation-only: it never changes spawn odds,
-- rarity, encounter selection, catch rewards, or species eligibility.
local function getEnvironmentalBehavior(animal, zone, profile)
    local position = animal:GetPivot().Position
    local localPosition = zone.CFrame:PointToObjectSpace(position)
    local areaId = animal:GetAttribute("AreaId")
    local habitat = animal:GetAttribute("HabitatZone")
    if areaId == "EnchantedMeadow" then
        habitat = localPosition.X < 0 and "FlowerHills" or "MeadowEdge"
    end
    local hour = Lighting.ClockTime
    local isNight = hour >= 19 or hour < 5
    local isDawnOrDusk = (hour >= 5 and hour < 8) or (hour >= 17 and hour < 19)
    local weather = Lighting:GetAttribute("MeadowWeather") or "Clear"
    local animalId = animal:GetAttribute("AnimalId")
    local state = "Exploring"
    local speedScale, radiusScale, idleScale = 1, 1, 1

    if animalId == "Owl" or animalId == "Fox" then
        if isNight then
            state, speedScale, radiusScale = "Active", 1.12, 1.18
        else
            state, speedScale, radiusScale, idleScale = "Resting", 0.82, 0.72, 1.35
        end
    elseif animalId == "Deer" or animalId == "VerdantStag" then
        if isDawnOrDusk then
            state, speedScale, radiusScale = "Grazing", 1.08, 1.12
        elseif isNight then
            state, speedScale, radiusScale, idleScale = "Resting", 0.82, 0.75, 1.3
        else
            state = "Foraging"
        end
    elseif animalId == "Rabbit" or animalId == "Squirrel" then
        if isDawnOrDusk then
            state, speedScale, radiusScale = "Foraging", 1.12, 1.15
        elseif isNight then
            state, speedScale, radiusScale, idleScale = "Resting", 0.78, 0.7, 1.4
        else
            state = "Exploring"
        end
    elseif animalId == "Duck" or animalId == "Frog" then
        state = habitat == "MeadowEdge" and "Exploring" or "Foraging"
    elseif animalId == "Bear" or animalId == "Hedgehog" or animalId == "ForestBadger" then
        state, speedScale, radiusScale = "Foraging", 0.88, 0.78
    elseif animalId == "RiverOtter" then
        state = "Swimming"
        if isNight then speedScale, radiusScale = 0.9, 0.85 end
    elseif animalId == "MoonMoth" or animalId == "HollowWisp" then
        state, speedScale, radiusScale = "Drifting", 0.78, 1.1
    elseif animalId == "ShadowLynx" or animalId == "RuneboundWolf" then
        state = isNight and "Prowling" or "Resting"
        if isNight then speedScale, radiusScale = 1.12, 1.15 else speedScale, radiusScale, idleScale = 0.78, 0.75, 1.3 end
    elseif animalId == "WoodlandMouse" or animalId == "AcornChipmunk" or animalId == "RuinsRaccoon" then
        state = "Foraging"
    elseif animalId == "ForestSongbird" then
        state = isDawnOrDusk and "Singing" or "Perching"
        if state == "Perching" then speedScale, radiusScale, idleScale = 0.8, 0.7, 1.25 end
    elseif animalId == "RedPanda" then
        state, speedScale, radiusScale = "Foraging", 0.9, 0.8
    elseif animalId == "MoonveilStag" then
        state = isDawnOrDusk and "Grazing" or (isNight and "Resting" or "Wandering")
    end

    if habitat == "FlowerHills" then
        if animalId == "Rabbit" or animalId == "Squirrel" or animalId == "Chicken" then
            state = "Foraging"
            radiusScale *= 0.88
        end
    elseif habitat == "MeadowEdge" then
        if animalId == "Duck" or animalId == "Frog" then radiusScale *= 1.12 end
    elseif habitat == "WhisperingRiver" then
        if animalId == "RiverOtter" then radiusScale *= 1.18 end
    elseif habitat == "MoonlitWaterfall" then
        if animalId == "MoonMoth" then radiusScale *= 1.12 end
    elseif habitat == "ForgottenRuins" then
        if animalId == "RuinsRaccoon" or animalId == "WoodlandMouse" then radiusScale *= 0.9 end
    end

    if weather == "Misty" then
        speedScale *= 0.88
        idleScale *= 1.15
        if state ~= "Resting" then state = "Cautious" end
    elseif weather == "Cloudy" then
        speedScale *= 0.95
    end

    animal:SetAttribute("HabitatZone", habitat)
    animal:SetAttribute("ActivityState", state)
    return {
        WalkSpeed = math.max(1.5, profile.WalkSpeed * speedScale),
        WanderRadius = math.max(2, profile.WanderRadius * radiusScale),
        IdleMin = math.max(1, math.floor(profile.IdleMin * idleScale)),
        IdleMax = math.max(2, math.floor(profile.IdleMax * idleScale)),
    }
end

local animalColors = {
    Rabbit = Color3.fromRGB(224, 202, 177),
    Chicken = Color3.fromRGB(246, 226, 174),
    Duck = Color3.fromRGB(245, 204, 75),
    Squirrel = Color3.fromRGB(166, 101, 57),
    Hedgehog = Color3.fromRGB(125, 92, 69),
    Frog = Color3.fromRGB(105, 190, 105),
    Fox = Color3.fromRGB(220, 117, 55),
    Deer = Color3.fromRGB(176, 126, 78),
    Owl = Color3.fromRGB(137, 105, 78),
    Bear = Color3.fromRGB(123, 82, 58),
    SpiritWolf = Color3.fromRGB(143, 174, 196),
    VerdantStag = Color3.fromRGB(106, 180, 111),
    WoodlandMouse = Color3.fromRGB(153, 126, 104),
    ForestSongbird = Color3.fromRGB(93, 158, 132),
    AcornChipmunk = Color3.fromRGB(184, 119, 66),
    RedPanda = Color3.fromRGB(181, 91, 61),
    RiverOtter = Color3.fromRGB(119, 103, 88),
    ForestBadger = Color3.fromRGB(112, 105, 93),
    RuinsRaccoon = Color3.fromRGB(105, 111, 119),
    MoonMoth = Color3.fromRGB(174, 193, 220),
    ShadowLynx = Color3.fromRGB(76, 83, 103),
    RuneboundWolf = Color3.fromRGB(94, 131, 151),
    MoonveilStag = Color3.fromRGB(185, 205, 198),
    HollowWisp = Color3.fromRGB(135, 224, 207),
}
local cream = Color3.fromRGB(245, 230, 202)
local dark = Color3.fromRGB(48, 42, 40)
local eyeWhite = Color3.fromRGB(255, 255, 255)

local function getOrCreateFolder(parent, name)
    local folder = parent:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
    end
    return folder
end

local function getZone(areaId)
    local areaConfig = WildlifeAreaDatabase[areaId]
    if type(areaConfig) ~= "table" or type(areaConfig.SpawnZoneName) ~= "string" then return nil end
    local zones = Workspace:FindFirstChild(GameConfig.Wildlife.SpawnZonesFolderName)
    local zone = zones and zones:FindFirstChild(areaConfig.SpawnZoneName)
    if zone and zone:IsA("BasePart") and zone.Size.X >= 8 and zone.Size.Z >= 8 then return zone end
    return nil
end

local function chooseSpawnAnimal(areaId)
    local candidates, totalWeight, countByRarity = {}, 0, {}
    for _, data in pairs(AnimalDatabase) do
        if (data.AreaId or data.Area) == areaId then
            countByRarity[data.Rarity] = (countByRarity[data.Rarity] or 0) + 1
        end
    end

    -- Apply each rarity's configured weight once across the tier, then divide
    -- that tier evenly among its species. Roster size cannot distort rarity odds.
    for animalId, data in pairs(AnimalDatabase) do
        if (data.AreaId or data.Area) == areaId then
            local rarity = GameConfig.Rarities[data.Rarity]
            local tierWeight = rarity and rarity.SpawnWeight or 0
            local speciesCount = countByRarity[data.Rarity] or 0
            local weight = speciesCount > 0 and tierWeight / speciesCount or 0
            if weight > 0 then
                totalWeight += weight
                table.insert(candidates, {Id = animalId, Data = data, Weight = weight})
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

local function getPreferredHabitat(animalId, areaId)
    local areaConfig = WildlifeAreaDatabase[areaId]
    if areaConfig and type(areaConfig.GetHabitat) == "function" then
        return areaConfig.GetHabitat(animalId)
    end
    return "General"
end

local function randomPosition(zone, animalId, areaId)
    local halfX = math.max(2, zone.Size.X * 0.5 - 2)
    local halfZ = math.max(2, zone.Size.Z * 0.5 - 2)
    local areaConfig = WildlifeAreaDatabase[areaId] or {}
    local habitat = getPreferredHabitat(animalId, areaId)
    local habitatConfig = areaConfig.Habitats and areaConfig.Habitats[habitat]
    local side = habitatConfig and habitatConfig.Side or 0
    local localX, localZ
    if habitatConfig and habitatConfig.CenterX and habitatConfig.CenterZ
        and habitatConfig.HalfX and habitatConfig.HalfZ then
        localX = math.clamp(habitatConfig.CenterX + (math.random() * 2 - 1) * habitatConfig.HalfX,
            -halfX, halfX)
        localZ = math.clamp(habitatConfig.CenterZ + (math.random() * 2 - 1) * habitatConfig.HalfZ,
            -halfZ, halfZ)
    else
        localX = side < 0 and -math.random() * math.max(2, halfX - 2)
            or side > 0 and math.random() * math.max(2, halfX - 2)
            or (math.random() * 2 - 1) * halfX
        localZ = (math.random() * 2 - 1) * halfZ
    end
    if areaId == "EnchantedMeadow" and habitat == "FlowerHills" then
        localZ = math.random(-math.min(halfZ - 2, 45), math.max(2, halfZ - 2))
    end
    local localPosition = Vector3.new(
        localX,
        zone.Size.Y * 0.5 + GameConfig.Wildlife.SpawnHeight,
        localZ
    )
    return zone.CFrame:PointToWorldSpace(localPosition)
end

local function addPart(model, name, size, offset, color, shape, rotation)
    local part = Instance.new("Part")
    part.Name = name
    part.Shape = shape or Enum.PartType.Ball
    part.Size = size
    part.Material = Enum.Material.SmoothPlastic
    part.Color = color
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.CFrame = CFrame.new(offset) * (rotation or CFrame.new())
    part.Parent = model
    return part
end

local function addEyes(model, headZ, headY, spread)
    for _, side in ipairs({-1, 1}) do
        addPart(model, "EyeWhite", Vector3.new(0.19, 0.22, 0.10),
            Vector3.new(side * spread, headY + 0.08, headZ - 0.34), eyeWhite)
        addPart(model, "Eye", Vector3.new(0.09, 0.12, 0.06),
            Vector3.new(side * spread, headY + 0.08, headZ - 0.40), dark)
    end
end

local function addLegs(model, color, count)
    if count <= 0 then return end
    local positions
    if count == 2 then
        positions = {Vector3.new(-0.28, 0.34, 0.1), Vector3.new(0.28, 0.34, 0.1)}
    else
        positions = {
            Vector3.new(-0.38, 0.32, -0.35), Vector3.new(0.38, 0.32, -0.35),
            Vector3.new(-0.38, 0.32, 0.42), Vector3.new(0.38, 0.32, 0.42),
        }
    end
    for _, position in ipairs(positions) do
        addPart(model, "Leg", Vector3.new(0.22, 0.52, 0.22), position, color)
    end
end

local function addAntler(model, side, color)
    addPart(model, "AntlerStem", Vector3.new(0.14, 0.72, 0.14),
        Vector3.new(side * 0.34, 2.22, -0.58), color, Enum.PartType.Cylinder,
        CFrame.Angles(0, 0, math.rad(side * -12)))
    addPart(model, "AntlerBranch", Vector3.new(0.12, 0.48, 0.12),
        Vector3.new(side * 0.56, 2.48, -0.58), color, Enum.PartType.Cylinder,
        CFrame.Angles(0, 0, math.rad(side * 55)))
end

local function buildAnimalModel(candidate, folder, zone, areaId)
    local animalId = candidate.Id
    local color = animalColors[animalId] or rarityColors[candidate.Data.Rarity] or cream
    local model = Instance.new("Model")
    model.Name = "WildAnimal_" .. animalId

    local root = addPart(model, "Root", Vector3.new(0.3, 0.3, 0.3),
        Vector3.new(0, 1, 0), color)
    root.Transparency = 1
    model.PrimaryPart = root

    local bodySize = Vector3.new(1.35, 0.95, 1.75)
    local headSize = Vector3.new(0.88, 0.82, 0.82)
    local headY, headZ = 1.55, -0.72
    if animalId == "Bear" then
        bodySize = Vector3.new(1.65, 1.35, 1.9)
        headSize = Vector3.new(1.05, 1.0, 0.95)
        headY = 1.75
    elseif animalId == "Frog" then
        bodySize = Vector3.new(1.35, 0.72, 1.35)
        headSize = Vector3.new(1.12, 0.72, 0.92)
        headY = 1.35
    elseif animalId == "Owl" or animalId == "Chicken" or animalId == "Duck" then
        bodySize = Vector3.new(1.05, 1.25, 1.0)
        headSize = Vector3.new(0.92, 0.9, 0.85)
        headY = 1.75
    elseif animalId == "VerdantStag" or animalId == "Deer" or animalId == "MoonveilStag" then
        bodySize = Vector3.new(1.2, 1.15, 1.8)
        headSize = Vector3.new(0.72, 0.92, 0.72)
        headY = 1.9
    elseif animalId == "WoodlandMouse" then
        bodySize = Vector3.new(0.82, 0.62, 1.05)
        headSize = Vector3.new(0.62, 0.62, 0.62)
        headY = 1.3
    elseif animalId == "ForestSongbird" then
        bodySize = Vector3.new(0.9, 1.0, 0.95)
        headSize = Vector3.new(0.78, 0.78, 0.72)
        headY = 1.62
    elseif animalId == "RiverOtter" then
        bodySize = Vector3.new(1.1, 0.72, 2.15)
        headSize = Vector3.new(0.78, 0.68, 0.78)
        headY = 1.38
    elseif animalId == "MoonMoth" or animalId == "HollowWisp" then
        bodySize = Vector3.new(0.72, 0.9, 0.78)
        headSize = Vector3.new(0.64, 0.64, 0.64)
        headY = 1.48
    end

    addPart(model, "Body", bodySize, Vector3.new(0, 1.0, 0.05), color)
    addPart(model, "Belly", Vector3.new(bodySize.X * 0.72, bodySize.Y * 0.48, bodySize.Z * 0.68),
        Vector3.new(0, 0.83, -0.12), cream)
    addPart(model, "Head", headSize, Vector3.new(0, headY, headZ), color)
    addEyes(model, headZ, headY, animalId == "Frog" and 0.34 or 0.22)

    local isBird = animalId == "Chicken" or animalId == "Duck" or animalId == "Owl" or animalId == "ForestSongbird"
    local isDeer = animalId == "Deer" or animalId == "VerdantStag" or animalId == "MoonveilStag"

    if animalId == "Rabbit" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Ear", Vector3.new(0.25, 0.88, 0.22),
                Vector3.new(side * 0.25, 2.18, -0.66), color, Enum.PartType.Ball,
                CFrame.Angles(0, 0, math.rad(side * 12)))
            addPart(model, "InnerEar", Vector3.new(0.12, 0.58, 0.08),
                Vector3.new(side * 0.25, 2.18, -0.78), Color3.fromRGB(235, 155, 160))
        end
    elseif animalId == "Chicken" or animalId == "Duck" then
        addPart(model, "Beak", Vector3.new(0.34, 0.2, 0.34),
            Vector3.new(0, headY - 0.08, -1.2), Color3.fromRGB(245, 160, 55))
        addPart(model, "Comb", Vector3.new(0.25, 0.28, 0.18),
            Vector3.new(0, headY + 0.53, -0.68), Color3.fromRGB(205, 65, 65))
        addPart(model, "WingLeft", Vector3.new(0.22, 0.65, 0.75),
            Vector3.new(-0.58, 1.12, 0.05), cream)
        addPart(model, "WingRight", Vector3.new(0.22, 0.65, 0.75),
            Vector3.new(0.58, 1.12, 0.05), cream)
    elseif animalId == "Squirrel" then
        addPart(model, "Tail", Vector3.new(0.82, 1.05, 0.48),
            Vector3.new(0, 1.65, 0.88), color, Enum.PartType.Ball,
            CFrame.Angles(math.rad(-25), 0, 0))
        addPart(model, "EarLeft", Vector3.new(0.28, 0.36, 0.22),
            Vector3.new(-0.3, 2.0, -0.66), color)
        addPart(model, "EarRight", Vector3.new(0.28, 0.36, 0.22),
            Vector3.new(0.3, 2.0, -0.66), color)
    elseif animalId == "Hedgehog" then
        for index = -2, 2 do
            addPart(model, "Spine", Vector3.new(0.18, 0.58, 0.18),
                Vector3.new(index * 0.22, 1.58, 0.38), Color3.fromRGB(76, 57, 47),
                Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(28)))
        end
    elseif animalId == "Frog" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "EyeBump", Vector3.new(0.38, 0.4, 0.38),
                Vector3.new(side * 0.4, 1.88, -0.78), color)
        end
        addPart(model, "Smile", Vector3.new(0.5, 0.07, 0.05),
            Vector3.new(0, 1.18, -1.18), dark)
    elseif animalId == "Fox" or animalId == "SpiritWolf" or animalId == "Bear" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Ear", Vector3.new(0.28, 0.5, 0.24),
                Vector3.new(side * 0.29, headY + 0.55, -0.7), color,
                Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(side * 18)))
        end
        addPart(model, "Tail", Vector3.new(0.55, 0.55, 0.9),
            Vector3.new(0, 1.15, 1.0), animalId == "Fox" and cream or color)
    elseif animalId == "Deer" or animalId == "VerdantStag" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Ear", Vector3.new(0.25, 0.22, 0.62),
                Vector3.new(side * 0.5, headY + 0.15, -0.65), color,
                Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(side * 20)))
            addAntler(model, side, animalId == "VerdantStag" and Color3.fromRGB(115, 205, 125) or cream)
        end
        addPart(model, "Tail", Vector3.new(0.35, 0.42, 0.35),
            Vector3.new(0, 1.35, 0.92), cream)
    elseif animalId == "Owl" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Wing", Vector3.new(0.22, 0.9, 0.8),
                Vector3.new(side * 0.58, 1.12, 0.08), color)
            addPart(model, "EarTuft", Vector3.new(0.22, 0.42, 0.22),
                Vector3.new(side * 0.3, 2.28, -0.65), color)
        end
        addPart(model, "Beak", Vector3.new(0.2, 0.28, 0.22),
            Vector3.new(0, 1.52, -1.12), Color3.fromRGB(240, 180, 65))
    elseif animalId == "WoodlandMouse" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "RoundEar", Vector3.new(0.3, 0.34, 0.16),
                Vector3.new(side * 0.28, 1.83, -0.68), Color3.fromRGB(190, 145, 145))
        end
        addPart(model, "Tail", Vector3.new(0.12, 0.12, 0.9),
            Vector3.new(0, 0.88, 0.9), Color3.fromRGB(190, 145, 145), Enum.PartType.Cylinder,
            CFrame.Angles(math.rad(18), 0, 0))
    elseif animalId == "ForestSongbird" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Wing", Vector3.new(0.18, 0.72, 0.65),
                Vector3.new(side * 0.52, 1.08, 0.05), Color3.fromRGB(68, 119, 105))
        end
        addPart(model, "Beak", Vector3.new(0.26, 0.18, 0.28),
            Vector3.new(0, 1.55, -1.02), Color3.fromRGB(239, 183, 77))
        addPart(model, "TailFeather", Vector3.new(0.18, 0.2, 0.72),
            Vector3.new(0, 1.1, 0.78), Color3.fromRGB(68, 119, 105))
    elseif animalId == "AcornChipmunk" then
        addPart(model, "CurledTail", Vector3.new(0.78, 1.05, 0.52),
            Vector3.new(0, 1.62, 0.86), color, Enum.PartType.Ball,
            CFrame.Angles(math.rad(-25), 0, 0))
        addPart(model, "BackStripe", Vector3.new(0.12, 0.12, 1.25),
            Vector3.new(0, 1.48, 0.12), cream)
    elseif animalId == "RedPanda" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "RoundEar", Vector3.new(0.36, 0.42, 0.28),
                Vector3.new(side * 0.34, headY + 0.48, -0.68), dark)
        end
        addPart(model, "RingTail", Vector3.new(0.62, 0.62, 1.1),
            Vector3.new(0, 1.18, 1.0), Color3.fromRGB(235, 218, 190))
    elseif animalId == "RiverOtter" then
        addPart(model, "OtterTail", Vector3.new(0.38, 0.42, 1.25),
            Vector3.new(0, 0.82, 1.35), color, Enum.PartType.Ball,
            CFrame.Angles(math.rad(-12), 0, 0))
        for _, side in ipairs({-1, 1}) do
            addPart(model, "Whisker", Vector3.new(0.34, 0.04, 0.04),
                Vector3.new(side * 0.3, headY - 0.12, -1.05), cream)
        end
    elseif animalId == "ForestBadger" or animalId == "RuinsRaccoon" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "RoundedEar", Vector3.new(0.28, 0.34, 0.22),
                Vector3.new(side * 0.3, headY + 0.42, -0.68), color)
        end
        addPart(model, "FaceMask", Vector3.new(0.72, 0.26, 0.12),
            Vector3.new(0, headY + 0.02, -1.12), dark)
        addPart(model, "StripedTail", Vector3.new(0.5, 0.5, 0.9),
            Vector3.new(0, 1.12, 0.95), dark)
    elseif animalId == "MoonMoth" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "MothWing", Vector3.new(0.12, 0.95, 1.05),
                Vector3.new(side * 0.58, 1.48, 0.12), Color3.fromRGB(194, 207, 235),
                Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(side * 18)))
            addPart(model, "Antenna", Vector3.new(0.1, 0.55, 0.1),
                Vector3.new(side * 0.2, 2.12, -0.72), cream)
        end
    elseif animalId == "ShadowLynx" or animalId == "RuneboundWolf" then
        for _, side in ipairs({-1, 1}) do
            addPart(model, "PointedEar", Vector3.new(0.28, 0.62, 0.24),
                Vector3.new(side * 0.3, headY + 0.5, -0.68), color,
                Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(side * 12)))
        end
        addPart(model, "BushyTail", Vector3.new(0.48, 0.58, 1.0),
            Vector3.new(0, 1.18, 1.0), color)
        if animalId == "RuneboundWolf" then
            for _, side in ipairs({-1, 1}) do
                local rune = addPart(model, "RuneMark", Vector3.new(0.12, 0.18, 0.12),
                    Vector3.new(side * 0.5, 1.25, -0.2), Color3.fromRGB(117, 218, 224))
                rune.Material = Enum.Material.Neon
            end
        end
    elseif animalId == "MoonveilStag" then
        for _, side in ipairs({-1, 1}) do
            addAntler(model, side, Color3.fromRGB(180, 232, 220))
        end
    elseif animalId == "HollowWisp" then
        local wispBody = model:FindFirstChild("Body")
        if wispBody then
            wispBody.Shape = Enum.PartType.Ball
            wispBody.Material = Enum.Material.Neon
            wispBody.Transparency = 0.12
        end
        local aura = Instance.new("PointLight")
        aura.Color = Color3.fromRGB(135, 224, 207)
        aura.Brightness = 1.1
        aura.Range = 11
        aura.Parent = root
    end

    addLegs(model, color, isBird and 2 or (animalId == "HollowWisp" and 0 or 4))

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "WildAnimalLabel"
    billboard.Size = UDim2.fromOffset(170, 34)
    billboard.StudsOffset = Vector3.new(0, 2.8, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 100
    billboard.Parent = root

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0.2
    label.Text = candidate.Data.DisplayName
    label.Parent = billboard

    model:SetAttribute("AnimalId", animalId)
    model:SetAttribute("AreaId", candidate.Data.AreaId or candidate.Data.Area)
    model:SetAttribute("Rarity", candidate.Data.Rarity)
    model:SetAttribute("Reserved", false)
    model:SetAttribute("AnimationState", "Idle")
    model:SetAttribute("ActivityState", "Exploring")
    model:SetAttribute("HabitatZone", getPreferredHabitat(animalId, areaId))
    local movementProfile = animalMovementProfiles[animalId]
    model:SetAttribute("MovementPersonality", movementProfile and movementProfile.Personality or "Balanced")
    model.Parent = folder
    model:PivotTo(CFrame.new(randomPosition(zone, animalId, areaId)))
    return model
end

local function countZoneAnimals(folder, areaId)
    local count = 0
    for _, animal in ipairs(folder:GetChildren()) do
        if animal:IsA("Model") and animal:GetAttribute("AreaId") == areaId then count += 1 end
    end
    return count
end

local function playAttractionReaction(animal)
    if not animal.Parent or not animal.PrimaryPart then return end
    animal:SetAttribute("AnimationState", "Attracted")
    local base = animal:GetPivot()
    local driver = Instance.new("CFrameValue")
    driver.Value = base
    local connection = driver:GetPropertyChangedSignal("Value"):Connect(function()
        if animal.Parent and animal:GetAttribute("Reserved") == true then
            animal:PivotTo(driver.Value)
        end
    end)
    local up = TweenService:Create(driver,
        TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Value = base * CFrame.new(0, 0.45, 0)})
    local down = TweenService:Create(driver,
        TweenInfo.new(0.28, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out),
        {Value = base})
    up:Play()
    up.Completed:Wait()
    if animal.Parent and animal:GetAttribute("Reserved") == true then
        down:Play()
        down.Completed:Wait()
    end
    -- Do not restore the captured pivot here: the encounter cleanup may
    -- already have returned this animal to its original spawn position.
    connection:Disconnect()
    driver:Destroy()
end

local activeWanderLoops = {}

local function wanderAnimal(animal, zone)
    if activeWanderLoops[animal] then return end
    activeWanderLoops[animal] = true
    task.spawn(function()
        while animal.Parent and animal:GetAttribute("Reserved") ~= true
            and animal:GetAttribute("AttractionToken") == nil do
            local base = animal:GetPivot()
            animal:SetAttribute("AnimationState", "Idle")
            local profile = getMovementProfile(animal)
            local behavior = getEnvironmentalBehavior(animal, zone, profile)
            local waitDuration = math.random(behavior.IdleMin, behavior.IdleMax)
            local elapsed = 0
            while elapsed < waitDuration and animal.Parent
                and animal:GetAttribute("Reserved") ~= true do
                local step = math.min(0.12, waitDuration - elapsed)
                task.wait(step)
                elapsed += step
                if animal.Parent and animal:GetAttribute("Reserved") ~= true
                    and animal:GetAttribute("AttractionToken") == nil then
                    local bob = math.sin(os.clock() * 2.2) * 0.045
                    animal:PivotTo(base * CFrame.new(0, bob, 0))
                end
            end
            if not animal.Parent or animal:GetAttribute("Reserved") == true
                or animal:GetAttribute("AttractionToken") ~= nil then break end
            animal:PivotTo(base)

            local localPosition = zone.CFrame:PointToObjectSpace(animal:GetPivot().Position)
            local areaId = animal:GetAttribute("AreaId")
            local areaConfig = WildlifeAreaDatabase[areaId] or {}
            local habitatConfig = areaConfig.Habitats and areaConfig.Habitats[animal:GetAttribute("HabitatZone")]
            local habitatMinX, habitatMaxX = -zone.Size.X * 0.5 + 2, zone.Size.X * 0.5 - 2
            local habitatMinZ, habitatMaxZ = -zone.Size.Z * 0.5 + 2, zone.Size.Z * 0.5 - 2
            if habitatConfig and habitatConfig.CenterX and habitatConfig.CenterZ
                and habitatConfig.HalfX and habitatConfig.HalfZ then
                habitatMinX = math.clamp(habitatConfig.CenterX - habitatConfig.HalfX, -zone.Size.X * 0.5 + 2, zone.Size.X * 0.5 - 2)
                habitatMaxX = math.clamp(habitatConfig.CenterX + habitatConfig.HalfX, -zone.Size.X * 0.5 + 2, zone.Size.X * 0.5 - 2)
                habitatMinZ = math.clamp(habitatConfig.CenterZ - habitatConfig.HalfZ, -zone.Size.Z * 0.5 + 2, zone.Size.Z * 0.5 - 2)
                habitatMaxZ = math.clamp(habitatConfig.CenterZ + habitatConfig.HalfZ, -zone.Size.Z * 0.5 + 2, zone.Size.Z * 0.5 - 2)
            elseif areaId == "EnchantedMeadow" then
                if animal:GetAttribute("HabitatZone") == "FlowerHills" then habitatMaxX = -2
                else habitatMinX = 2 end
            end
            local targetLocal = Vector3.new(
                math.clamp(localPosition.X + (math.random() * 2 - 1) * behavior.WanderRadius, habitatMinX, habitatMaxX),
                localPosition.Y,
                math.clamp(localPosition.Z + (math.random() * 2 - 1) * behavior.WanderRadius, habitatMinZ, habitatMaxZ)
            )
            local target = zone.CFrame:PointToWorldSpace(targetLocal)
            local current = animal:GetPivot()
            local direction = Vector3.new(target.X - current.Position.X, 0, target.Z - current.Position.Z)
            if direction.Magnitude > 0.05 then
                animal:SetAttribute("AnimationState", "Walking")
                local targetCFrame = CFrame.lookAt(target, target + direction.Unit)
                local driver = Instance.new("CFrameValue")
                driver.Value = current
                local startedAt = os.clock()
                local connection = driver:GetPropertyChangedSignal("Value"):Connect(function()
                    if animal.Parent and animal:GetAttribute("Reserved") ~= true
                        and animal:GetAttribute("AttractionToken") == nil then
                        local bob = math.abs(math.sin((os.clock() - startedAt) * 7)) * 0.10
                        animal:PivotTo(driver.Value * CFrame.new(0, bob, 0))
                    end
                end)
                local travelDuration = math.clamp(direction.Magnitude / behavior.WalkSpeed, 0.7, 4.5)
                local tween = TweenService:Create(driver,
                    TweenInfo.new(travelDuration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Value = targetCFrame})
                tween:Play()
                tween.Completed:Wait()
                connection:Disconnect()
                driver:Destroy()
                if animal.Parent and animal:GetAttribute("Reserved") ~= true
                    and animal:GetAttribute("AttractionToken") == nil then
                    animal:PivotTo(targetCFrame)
                end
            end
        end
        if animal.Parent and animal:GetAttribute("Reserved") ~= true
            and animal:GetAttribute("AttractionToken") == nil then
            animal:SetAttribute("AnimationState", "Idle")
        end
        activeWanderLoops[animal] = nil

        -- Attraction can end while this loop is still unwinding. Restart only
        -- after releasing the loop guard so the animal never gets stranded idle.
        if animal.Parent and animal:GetAttribute("Reserved") ~= true
            and animal:GetAttribute("AttractionToken") == nil then
            local currentZone = getZone(animal:GetAttribute("AreaId"))
            if currentZone then
                task.defer(wanderAnimal, animal, currentZone)
            end
        end
    end)
end

local activeAttractionMoves = {}
local attractionOrigins = {}

local function stopAttractionMove(animal, restoreOrigin)
    local move = activeAttractionMoves[animal]
    if move then
        activeAttractionMoves[animal] = nil
        move.Tween:Cancel()
        move.Connection:Disconnect()
        move.Driver:Destroy()
    end

    local origin = attractionOrigins[animal]
    attractionOrigins[animal] = nil
    if restoreOrigin and origin and animal.Parent then
        animal:PivotTo(origin.CFrame)
    end
end

function WildAnimalService:BeginAttraction(landingPosition, radius, token, areaId)
    local folder = Workspace:FindFirstChild(GameConfig.Wildlife.FolderName)
    if not folder or typeof(landingPosition) ~= "Vector3"
        or type(token) ~= "string" or type(areaId) ~= "string"
        or not (typeof(radius) == "number" and radius > 0 and radius < math.huge) then
        return
    end

    for _, animal in ipairs(folder:GetChildren()) do
        local zone = getZone(animal:GetAttribute("AreaId"))
        if zone then
            local baitLocal = zone.CFrame:PointToObjectSpace(landingPosition)
        if animal:IsA("Model") and animal.PrimaryPart and animal.Parent
            and animal:GetAttribute("AreaId") == areaId
            and animal:GetAttribute("Reserved") ~= true
            and animal:GetAttribute("AttractionToken") == nil
            and (animal:GetPivot().Position - landingPosition).Magnitude <= radius then
            local origin = animal:GetPivot()
            attractionOrigins[animal] = {Token = token, CFrame = origin}
            animal:SetAttribute("AttractionToken", token)
            animal:SetAttribute("AnimationState", "Approaching")

            local highlight = Instance.new("Highlight")
            highlight.Name = "AttractionHighlight"
            highlight.Adornee = animal
            local highlightColor = rarityColors[animal:GetAttribute("Rarity")] or Color3.fromRGB(183, 243, 107)
            highlight.FillColor = highlightColor
            highlight.OutlineColor = highlightColor:Lerp(Color3.new(1, 1, 1), 0.35)
            highlight.FillTransparency = 0.78
            highlight.OutlineTransparency = 0.12
            highlight.DepthMode = Enum.HighlightDepthMode.Occluded
            highlight.Parent = animal

            local targetLocal = Vector3.new(
                math.clamp(baitLocal.X, -zone.Size.X * 0.5 + 2, zone.Size.X * 0.5 - 2),
                zone.CFrame:PointToObjectSpace(origin.Position).Y,
                math.clamp(baitLocal.Z, -zone.Size.Z * 0.5 + 2, zone.Size.Z * 0.5 - 2)
            )
            local targetPosition = zone.CFrame:PointToWorldSpace(targetLocal)
            local offset = Vector3.new(
                targetPosition.X - origin.Position.X, 0,
                targetPosition.Z - origin.Position.Z
            )
            if offset.Magnitude > 0.75 then
                local facing = CFrame.lookAt(targetPosition, targetPosition + offset.Unit)
                local driver = Instance.new("CFrameValue")
                driver.Value = origin
                local connection = driver:GetPropertyChangedSignal("Value"):Connect(function()
                    if animal.Parent and animal:GetAttribute("AttractionToken") == token then
                        local bob = math.abs(math.sin(os.clock() * 7)) * 0.07
                        animal:PivotTo(driver.Value * CFrame.new(0, bob, 0))
                    end
                end)
                local profile = getMovementProfile(animal)
                local duration = math.clamp(offset.Magnitude / profile.ApproachSpeed, 0.8, 4)
                local tween = TweenService:Create(driver,
                    TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                    {Value = facing})
                activeAttractionMoves[animal] = {
                    Origin = origin, Driver = driver, Connection = connection, Tween = tween,
                }
                tween:Play()
                task.spawn(function()
                    tween.Completed:Wait()
                    local move = activeAttractionMoves[animal]
                    if move and move.Driver == driver then
                        connection:Disconnect()
                        driver:Destroy()
                        activeAttractionMoves[animal] = nil
                        if animal.Parent and animal:GetAttribute("AttractionToken") == token then
                            animal:PivotTo(facing)
                        end
                    end
                end)
            end
        end
        end
    end
end

function WildAnimalService:EndAttraction(token)
    if type(token) ~= "string" then return end
    local folder = Workspace:FindFirstChild(GameConfig.Wildlife.FolderName)
    if not folder then return end

    for _, animal in ipairs(folder:GetChildren()) do
        if animal:IsA("Model") and animal:GetAttribute("AttractionToken") == token then
            stopAttractionMove(animal, true)
            animal:SetAttribute("AttractionToken", nil)
            local highlight = animal:FindFirstChild("AttractionHighlight")
            if highlight then highlight:Destroy() end
            if animal:GetAttribute("Reserved") ~= true then
                animal:SetAttribute("AnimationState", "Idle")
                local zone = getZone(animal:GetAttribute("AreaId"))
                if zone then
                    wanderAnimal(animal, zone)
                end
            end
        end
    end
end

function WildAnimalService:FindAndReserveNearby(landingPosition, radius, areaId, luck, token)
    local folder = Workspace:FindFirstChild(GameConfig.Wildlife.FolderName)
    if not folder then return nil end

    local candidates, countByRarity = {}, {}
    for _, animal in ipairs(folder:GetChildren()) do
        if animal:IsA("Model") and animal.PrimaryPart and animal.Parent
            and animal:GetAttribute("AreaId") == areaId
            and animal:GetAttribute("Reserved") ~= true
            and animal:GetAttribute("AttractionToken") == token
            and (animal:GetPivot().Position - landingPosition).Magnitude <= radius then
            local animalId = animal:GetAttribute("AnimalId")
            local data = type(animalId) == "string" and AnimalDatabase[animalId]
            if data and (data.AreaId or data.Area) == areaId then
                table.insert(candidates, {Id = animalId, Data = data, Instance = animal})
                countByRarity[data.Rarity] = (countByRarity[data.Rarity] or 0) + 1
            end
        end
    end

    local totalWeight = 0
    for _, candidate in ipairs(candidates) do
        local rarity = GameConfig.Rarities[candidate.Data.Rarity]
        local tierWeight = rarity and rarity.SpawnWeight or 0
        local speciesCount = countByRarity[candidate.Data.Rarity] or 0
        local order = rarity and rarity.Order or 1
        local normalizedTierWeight = speciesCount > 0 and tierWeight / speciesCount or 0
        candidate.Weight = normalizedTierWeight
            * (1 + math.max(0, luck or 0) * 0.025 * order)
        totalWeight += candidate.Weight
    end
    if totalWeight <= 0 then return nil end

    local roll, cursor = math.random() * totalWeight, 0
    for _, candidate in ipairs(candidates) do
        cursor += candidate.Weight
        if roll <= cursor then
            candidate.Instance:SetAttribute("Reserved", true)
            task.spawn(playAttractionReaction, candidate.Instance)
            return candidate
        end
    end
    local candidate = candidates[#candidates]
    candidate.Instance:SetAttribute("Reserved", true)
    task.spawn(playAttractionReaction, candidate.Instance)
    return candidate
end

function WildAnimalService:Release(animal)
    if animal and animal.Parent then
        animal:SetAttribute("Reserved", false)
        animal:SetAttribute("AnimationState", "Idle")
        task.delay(0.55, function()
            local zone = getZone(animal:GetAttribute("AreaId"))
            if animal.Parent and animal:GetAttribute("Reserved") ~= true and zone then
                wanderAnimal(animal, zone)
            end
        end)
    end
end

function WildAnimalService:Consume(animal)
    if animal and animal.Parent then animal:Destroy() end
end

function WildAnimalService:Start()
    local folder = getOrCreateFolder(Workspace, GameConfig.Wildlife.FolderName)
    task.spawn(function()
        while true do
            for areaId, areaConfig in pairs(WildlifeAreaDatabase) do
                if areaConfig.Enabled == true then
                    local zone = getZone(areaId)
                    local maximum = areaConfig.MaxAnimals or GameConfig.Wildlife.MaxAnimalsPerZone
                    if zone then
                        while countZoneAnimals(folder, areaId) < maximum do
                            local candidate = chooseSpawnAnimal(areaId)
                            if not candidate then break end
                            local animal = buildAnimalModel(candidate, folder, zone, areaId)
                            if not animal then break end
                            wanderAnimal(animal, zone)
                            task.wait(0.1)
                        end
                    end
                end
            end
            task.wait(GameConfig.Wildlife.SpawnCheckInterval)
        end
    end)
end

return WildAnimalService
