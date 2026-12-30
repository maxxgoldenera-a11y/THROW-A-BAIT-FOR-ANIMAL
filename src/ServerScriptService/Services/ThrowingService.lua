local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local EncounterService = require(ServerScriptService.Services.EncounterService)
local IdleFishingService = require(ServerScriptService.Services.IdleFishingService)
local AreaService = require(ServerScriptService.Services.AreaService)

local ThrowingService = {}
local lastThrowAt = {}
local THROW_COOLDOWN = 2
local BAIT_LIFETIME = 18

local function getThrowingZone(root, areaId)
    local zones = workspace:FindFirstChild("ThrowingZones")
    local folderName = areaId == GameConfig.StartingAreaId and GameConfig.StartingArea or areaId
    local area = type(folderName) == "string" and zones and zones:FindFirstChild(folderName)
    local platform = area and area:FindFirstChild("ThrowingPlatform")
    local landing = area and area:FindFirstChild("LandingSurface")
    if not platform or not platform:IsA("BasePart") or not landing or not landing:IsA("BasePart") then
        return nil, nil, "This area's throwing zone is not configured yet."
    end
    local p = platform.CFrame:PointToObjectSpace(root.Position)
    local half = platform.Size * 0.5
    if math.abs(p.X) > half.X or math.abs(p.Z) > half.Z or math.abs(p.Y) > math.max(4, platform.Size.Y + 3) then
        return nil, nil, "Move onto the marked Throwing Platform first."
    end
    return platform, landing, nil
end

local function isValidLandingHit(surface, hit)
    if not hit or hit.Instance ~= surface then return false end
    local p = surface.CFrame:PointToObjectSpace(hit.Position)
    local half = surface.Size * 0.5
    return math.abs(p.X) <= half.X - 0.5
        and math.abs(p.Z) <= half.Z - 0.5
        and math.abs(p.Y) <= half.Y + 1
end

local function isFiniteNumber(value)
    return typeof(value) == "number" and value == value and math.abs(value) < math.huge
end

local function isFiniteVector(vector)
    return typeof(vector) == "Vector3"
        and isFiniteNumber(vector.X) and isFiniteNumber(vector.Y) and isFiniteNumber(vector.Z)
        and vector.Magnitude > 0.001
end

function ThrowingService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    local requestThrow = remotes:WaitForChild("RequestThrow")
    local throwResult = remotes:WaitForChild("ThrowResult")

    requestThrow.OnServerEvent:Connect(function(player, direction, charge)
        local now = os.clock()
        if lastThrowAt[player] and now - lastThrowAt[player] < THROW_COOLDOWN then
            throwResult:FireClient(player, false, "Please wait before throwing again.")
            return
        end
        -- Rate-limit every request, including malformed payloads, to prevent remote spam.
        lastThrowAt[player] = now
        if not isFiniteVector(direction) or not isFiniteNumber(charge) then
            throwResult:FireClient(player, false, "Invalid throw request.")
            return
        end

        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not humanoid or humanoid.Health <= 0 then
            throwResult:FireClient(player, false, "Your character is not ready.")
            return
        end

        local data = DataService:Get(player)
        if not data then
            throwResult:FireClient(player, false, "Player data is not ready.")
            return
        end
        if #data.AnimalInventory >= GameConfig.Collection.MaxAnimals then
            throwResult:FireClient(player, false, "Your animal inventory is full.")
            return
        end

        if IdleFishingService:IsActive(player) then
            throwResult:FireClient(player, false, "Stop Idle Fishing before throwing.")
            return
        end
        if EncounterService:HasActiveEncounter(player) then
            throwResult:FireClient(player, false, "Finish your current animal encounter first.")
            return
        end

        local areaContext = AreaService:GetAreaForPlayer(player)
        if not areaContext then
            throwResult:FireClient(player, false, "You are outside a registered area.")
            return
        end
        if not areaContext.IsPlayable then
            throwResult:FireClient(player, false, "Gameplay is not available in this area yet.")
            return
        end

        local bait = BaitDatabase[data.EquippedBait]
        local rod = RodDatabase[data.EquippedRod]
        if not bait or not rod then
            throwResult:FireClient(player, false, "Your equipped bait or rod is invalid.")
            return
        end

        local _, landingSurface, zoneError = getThrowingZone(root, areaContext.Id)
        if zoneError then
            throwResult:FireClient(player, false, zoneError)
            return
        end

        local safeCharge = math.clamp(charge, 0, 1)
        local rawDistance = GameConfig.Throwing.BaseThrowDistance
            + data.ThrowPower * GameConfig.Throwing.DistancePerThrowPower
        local distance = math.clamp(
            rawDistance * (0.5 + safeCharge * 0.5),
            GameConfig.Throwing.MinimumDistance,
            GameConfig.Throwing.MaximumDistance
        )

        local origin = root.Position + Vector3.new(0, 2, 0)
        local safeDirection = direction.Unit
        local landingPosition = nil
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = {character}
        rayParams.IgnoreWater = true
        local hit = workspace:Raycast(origin, safeDirection * distance, rayParams)
        if not isValidLandingHit(landingSurface, hit) then
            throwResult:FireClient(player, false, "Aim at the marked Landing Zone.")
            return
        end
        landingPosition = hit.Position + hit.Normal * 0.5
        distance = (landingPosition - origin).Magnitude
        if distance < GameConfig.Throwing.MinimumDistance then
            throwResult:FireClient(player, false, "That landing point is too close.")
            return
        end

        local luck = math.clamp(
            distance * GameConfig.Throwing.DistanceLuckScale + bait.LuckBonus + rod.Luck,
            0, 10
        )
        local attractionRadius = 30 * math.clamp(bait.AttractionRange or 1, 0.5, 5)

        local baitVisual = Instance.new("Part")
        baitVisual.Name = "ThrownBait"
        baitVisual.Shape = Enum.PartType.Ball
        baitVisual.Size = Vector3.new(1, 1, 1)
        baitVisual.Material = Enum.Material.SmoothPlastic
        baitVisual.Color = Color3.fromRGB(154, 205, 91)
        baitVisual.Anchored = true
        baitVisual.CanCollide = false
        baitVisual.Position = landingPosition
        baitVisual.Parent = workspace
        Debris:AddItem(baitVisual, BAIT_LIFETIME)

        local encounterStarted = EncounterService:StartEncounter(
            player, landingPosition, luck, data.EquippedBait, areaContext.Id
        )
        throwResult:FireClient(player, true, {
            Distance = distance,
            Luck = luck,
            LandingPosition = landingPosition,
            BaitId = data.EquippedBait,
            RodId = data.EquippedRod,
            EncounterStarted = encounterStarted,
            ExpiresIn = BAIT_LIFETIME,
            AttractionRadius = attractionRadius,
        })
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastThrowAt[player] = nil
    end)
end

return ThrowingService
