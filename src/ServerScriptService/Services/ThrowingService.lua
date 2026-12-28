local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Debris = game:GetService("Debris")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)

local ThrowingService = {}
local lastThrowAt = {}
local THROW_COOLDOWN = 2
local BAIT_LIFETIME = 12

local function isFiniteNumber(value)
    return typeof(value) == "number" and value == value and math.abs(value) < math.huge
end

local function isFiniteVector(vector)
    return typeof(vector) == "Vector3"
        and isFiniteNumber(vector.X)
        and isFiniteNumber(vector.Y)
        and isFiniteNumber(vector.Z)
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

        local bait = BaitDatabase[data.EquippedBait]
        local rod = RodDatabase[data.EquippedRod]
        if not bait or not rod then
            throwResult:FireClient(player, false, "Your equipped bait or rod is invalid.")
            return
        end

        local safeCharge = math.clamp(charge, 0, 1)
        local safeDirection = direction.Unit
        local rawDistance = GameConfig.Throwing.BaseThrowDistance
            + (data.ThrowPower * GameConfig.Throwing.DistancePerThrowPower)
        local distance = rawDistance * (0.5 + safeCharge * 0.5)
        distance = math.clamp(
            distance,
            GameConfig.Throwing.MinimumDistance,
            GameConfig.Throwing.MaximumDistance
        )

        local luck = (distance * GameConfig.Throwing.DistanceLuckScale)
            + bait.LuckBonus
            + rod.Luck
        luck = math.clamp(luck, 0, 10)

        local origin = root.Position + Vector3.new(0, 2, 0)
        local landingPosition = origin + safeDirection * distance

        -- Temporary placeholder visual. Replace with the final bait-on-hook asset later.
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

        lastThrowAt[player] = now
        throwResult:FireClient(player, true, {
            Distance = distance,
            Luck = luck,
            LandingPosition = landingPosition,
            BaitId = data.EquippedBait,
            RodId = data.EquippedRod,
            ExpiresIn = BAIT_LIFETIME,
        })
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastThrowAt[player] = nil
    end)
end

return ThrowingService
