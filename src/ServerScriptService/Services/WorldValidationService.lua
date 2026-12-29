-- Validates the authored starter-world instances used by current gameplay services.
-- This is diagnostic only: it never creates, moves, or edits map geometry.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local WorldValidationService = {}

local function findBasePart(parent, name)
    local item = parent and parent:FindFirstChild(name)
    if item and item:IsA("BasePart") then return item end
    return nil
end

local function validate()
    local issues = {}
    local spawnRoot = Workspace:FindFirstChild(GameConfig.Wildlife.SpawnZonesFolderName)
    local spawnZone = findBasePart(spawnRoot, GameConfig.Wildlife.SpawnZoneName)
    if not spawnZone then
        table.insert(issues, "Missing BasePart Workspace/" .. GameConfig.Wildlife.SpawnZonesFolderName .. "/" .. GameConfig.Wildlife.SpawnZoneName)
    elseif spawnZone.Size.X < 8 or spawnZone.Size.Z < 8 then
        table.insert(issues, GameConfig.Wildlife.SpawnZoneName .. " must be at least 8x8 studs.")
    end

    local throwingRoot = Workspace:FindFirstChild("ThrowingZones")
    local areaFolder = throwingRoot and throwingRoot:FindFirstChild(GameConfig.StartingArea)
    if not findBasePart(areaFolder, "ThrowingPlatform") then
        table.insert(issues, "Missing BasePart Workspace/ThrowingZones/" .. GameConfig.StartingArea .. "/ThrowingPlatform")
    end
    if not findBasePart(areaFolder, "LandingSurface") then
        table.insert(issues, "Missing BasePart Workspace/ThrowingZones/" .. GameConfig.StartingArea .. "/LandingSurface")
    end

    local idleRoot = Workspace:FindFirstChild("IdleFishingSpots")
    local idleArea = idleRoot and idleRoot:FindFirstChild(GameConfig.StartingArea)
    local validSpotCount = 0
    if idleArea then
        for _, item in ipairs(idleArea:GetDescendants()) do
            if item:IsA("BasePart") and item.Name == "IdleFishingSpot" then validSpotCount += 1 end
        end
    end
    if validSpotCount == 0 then
        table.insert(issues, "Missing explicitly named BasePart Workspace/IdleFishingSpots/" .. GameConfig.StartingArea .. "/IdleFishingSpot")
    end
    return issues, validSpotCount
end

function WorldValidationService:Start()
    local issues, idleSpotCount = validate()
    if #issues == 0 then
        print(string.format("[WorldAudit] %s dependencies ready; IdleFishingSpots=%d.", GameConfig.StartingAreaId, idleSpotCount))
        return
    end
    warn(string.format("[WorldAudit] %s has %d missing or invalid gameplay dependencies.", GameConfig.StartingAreaId, #issues))
    for _, issue in ipairs(issues) do warn("[WorldAudit] " .. issue) end
    warn("[WorldAudit] Gameplay requiring these instances will remain unavailable until the map is authored in Studio.")
end

return WorldValidationService
