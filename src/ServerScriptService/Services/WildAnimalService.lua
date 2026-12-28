local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)

local WildAnimalService = {}
local rarityWeights = {
    Common = 600, Uncommon = 260, Rare = 105,
    Epic = 28, Legendary = 6, Mythical = 1,
}
local rarityColors = {
    Common = Color3.fromRGB(190, 190, 190),
    Uncommon = Color3.fromRGB(100, 220, 120),
    Rare = Color3.fromRGB(80, 160, 255),
    Epic = Color3.fromRGB(190, 100, 255),
    Legendary = Color3.fromRGB(255, 190, 70),
    Mythical = Color3.fromRGB(255, 100, 190),
}

local function getOrCreateFolder(parent, name)
    local folder = parent:FindFirstChild(name)
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = name
        folder.Parent = parent
    end
    return folder
end

local function getZone()
    local zones = Workspace:FindFirstChild(GameConfig.Wildlife.SpawnZonesFolderName)
    local zone = zones and zones:FindFirstChild(GameConfig.Wildlife.SpawnZoneName)
    if zone and zone:IsA("BasePart") then return zone end
    return nil
end

local function chooseSpawnAnimal()
    local candidates, totalWeight = {}, 0
    for animalId, data in pairs(AnimalDatabase) do
        if data.Area == GameConfig.StartingArea then
            local weight = rarityWeights[data.Rarity] or 0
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

local function randomPosition(zone)
    local halfX = math.max(2, zone.Size.X * 0.5 - 2)
    local halfZ = math.max(2, zone.Size.Z * 0.5 - 2)
    return Vector3.new(
        zone.Position.X + (math.random() * 2 - 1) * halfX,
        zone.Position.Y + zone.Size.Y * 0.5 + GameConfig.Wildlife.SpawnHeight,
        zone.Position.Z + (math.random() * 2 - 1) * halfZ
    )
end

local function countZoneAnimals(folder)
    local count = 0
    for _, animal in ipairs(folder:GetChildren()) do
        if animal:IsA("BasePart") and animal:GetAttribute("AreaId") == GameConfig.StartingArea then
            count += 1
        end
    end
    return count
end

local function createWildAnimal(folder, zone)
    local candidate = chooseSpawnAnimal()
    if not candidate then return end

    local animal = Instance.new("Part")
    animal.Name = "WildAnimal_" .. candidate.Id
    animal.Shape = Enum.PartType.Ball
    animal.Size = Vector3.new(2.4, 2.4, 2.4)
    animal.Material = Enum.Material.SmoothPlastic
    animal.Color = rarityColors[candidate.Data.Rarity] or Color3.new(1, 1, 1)
    animal.Anchored = true
    animal.CanCollide = false
    animal.Position = randomPosition(zone)
    animal:SetAttribute("AnimalId", candidate.Id)
    animal:SetAttribute("AreaId", GameConfig.StartingArea)
    animal:SetAttribute("Rarity", candidate.Data.Rarity)
    animal:SetAttribute("Reserved", false)
    animal.Parent = folder

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "WildAnimalLabel"
    billboard.Size = UDim2.fromOffset(160, 36)
    billboard.StudsOffset = Vector3.new(0, 2, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = animal

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextStrokeTransparency = 0.25
    label.Text = candidate.Data.DisplayName
    label.Parent = billboard

    task.spawn(function()
        while animal.Parent and animal:GetAttribute("Reserved") ~= true do
            task.wait(math.random(GameConfig.Wildlife.WanderIntervalMin, GameConfig.Wildlife.WanderIntervalMax))
            if not animal.Parent or animal:GetAttribute("Reserved") == true then break end
            local offset = Vector3.new(
                (math.random() * 2 - 1) * GameConfig.Wildlife.WanderRadius,
                0,
                (math.random() * 2 - 1) * GameConfig.Wildlife.WanderRadius
            )
            local target = animal.Position + offset
            target = Vector3.new(
                math.clamp(target.X, zone.Position.X - zone.Size.X * 0.5 + 2, zone.Position.X + zone.Size.X * 0.5 - 2),
                animal.Position.Y,
                math.clamp(target.Z, zone.Position.Z - zone.Size.Z * 0.5 + 2, zone.Position.Z + zone.Size.Z * 0.5 - 2)
            )
            local tween = TweenService:Create(animal, TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {Position = target})
            tween:Play()
            tween.Completed:Wait()
        end
    end)
end

function WildAnimalService:FindAndReserveNearby(landingPosition, radius, areaId, luck)
    local folder = Workspace:FindFirstChild(GameConfig.Wildlife.FolderName)
    if not folder then return nil end
    local candidates, totalWeight = {}, 0
    for _, animal in ipairs(folder:GetChildren()) do
        if animal:IsA("BasePart") and animal.Parent
            and animal:GetAttribute("AreaId") == areaId
            and animal:GetAttribute("Reserved") ~= true
            and (animal.Position - landingPosition).Magnitude <= radius then
            local animalId = animal:GetAttribute("AnimalId")
            local data = type(animalId) == "string" and AnimalDatabase[animalId]
            if data and data.Area == areaId then
                local baseWeight = rarityWeights[data.Rarity] or 0
                local order = (GameConfig.Rarities[data.Rarity] or {}).Order or 1
                local weight = baseWeight * (1 + math.max(0, luck or 0) * 0.025 * order)
                if weight > 0 then
                    totalWeight += weight
                    table.insert(candidates, {Id = animalId, Data = data, Instance = animal, Weight = weight})
                end
            end
        end
    end
    if totalWeight <= 0 then return nil end

    local roll, cursor = math.random() * totalWeight, 0
    for _, candidate in ipairs(candidates) do
        cursor += candidate.Weight
        if roll <= cursor then
            candidate.Instance:SetAttribute("Reserved", true)
            return candidate
        end
    end
    local candidate = candidates[#candidates]
    candidate.Instance:SetAttribute("Reserved", true)
    return candidate
end

function WildAnimalService:Release(animal)
    if animal and animal.Parent then animal:SetAttribute("Reserved", false) end
end

function WildAnimalService:Consume(animal)
    if animal and animal.Parent then animal:Destroy() end
end

function WildAnimalService:Start()
    local folder = getOrCreateFolder(Workspace, GameConfig.Wildlife.FolderName)
    task.spawn(function()
        while true do
            local zone = getZone()
            if zone then
                while countZoneAnimals(folder) < GameConfig.Wildlife.MaxAnimalsPerZone do
                    createWildAnimal(folder, zone)
                    if countZoneAnimals(folder) >= GameConfig.Wildlife.MaxAnimalsPerZone then break end
                    task.wait(0.1)
                end
            end
            task.wait(GameConfig.Wildlife.SpawnCheckInterval)
        end
    end)
end

return WildAnimalService
