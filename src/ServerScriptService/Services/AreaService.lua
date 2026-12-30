-- Central server-side area registry and spatial resolver.
-- Runtime folders follow Workspace/AreaRuntime/<AreaId>/AreaBounds.
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AreaDatabase = require(ReplicatedStorage.Shared.AreaDatabase)

local AreaService = {}
local RUNTIME_ROOT_NAME = "AreaRuntime"
local BOUNDS_NAME = "AreaBounds"

local function getRuntimeRoot()
    return Workspace:FindFirstChild(RUNTIME_ROOT_NAME)
end

local function getBounds(areaId)
    local root = getRuntimeRoot()
    local areaFolder = root and root:FindFirstChild(areaId)
    local bounds = areaFolder and areaFolder:FindFirstChild(BOUNDS_NAME)
    if bounds and bounds:IsA("BasePart") then return bounds, areaFolder end
    return nil, areaFolder
end

function AreaService:GetDefinition(areaId)
    if type(areaId) ~= "string" then return nil end
    local definition = AreaDatabase[areaId]
    return type(definition) == "table" and definition or nil
end

function AreaService:GetRuntime(areaId)
    if not self:GetDefinition(areaId) then return nil end
    local bounds, folder = getBounds(areaId)
    if not bounds then return nil end
    return {
        Id = areaId,
        Definition = AreaDatabase[areaId],
        Folder = folder,
        Bounds = bounds,
        IsPlayable = folder:GetAttribute("Playable") == true,
    }
end

function AreaService:IsPlayable(areaId)
    local runtime = self:GetRuntime(areaId)
    return runtime ~= nil and runtime.IsPlayable
end

function AreaService:GetAreaAtPosition(position)
    if typeof(position) ~= "Vector3" then return nil end
    local root = getRuntimeRoot()
    if not root then return nil end

    local bestRuntime, bestDistance
    for areaId, definition in pairs(AreaDatabase) do
        if type(definition) == "table" and type(definition.Order) == "number" then
            local bounds, folder = getBounds(areaId)
            if bounds then
                local localPosition = bounds.CFrame:PointToObjectSpace(position)
                local half = bounds.Size * 0.5
                if math.abs(localPosition.X) <= half.X
                    and math.abs(localPosition.Y) <= half.Y
                    and math.abs(localPosition.Z) <= half.Z then
                    local distance = (position - bounds.Position).Magnitude
                    if not bestDistance or distance < bestDistance
                        or (distance == bestDistance and definition.Order < bestRuntime.Definition.Order) then
                        bestDistance = distance
                        bestRuntime = {
                            Id = areaId,
                            Definition = definition,
                            Folder = folder,
                            Bounds = bounds,
                            IsPlayable = folder:GetAttribute("Playable") == true,
                        }
                    end
                end
            end
        end
    end
    return bestRuntime
end

function AreaService:GetAreaForPlayer(player)
    local character = player and player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    return self:GetAreaAtPosition(root.Position)
end

function AreaService:GetRegisteredAreas()
    local result = {}
    for areaId, definition in pairs(AreaDatabase) do
        if type(definition) == "table" and type(definition.Order) == "number" then
            local runtime = self:GetRuntime(areaId)
            table.insert(result, {
                Id = areaId,
                Name = definition.DisplayName,
                Order = definition.Order,
                Registered = runtime ~= nil,
                Playable = runtime ~= nil and runtime.IsPlayable,
            })
        end
    end
    table.sort(result, function(a, b) return a.Order < b.Order end)
    return result
end

function AreaService:Start()
    local waitUntil = os.clock() + 10
    while not getBounds("EnchantedMeadow") and os.clock() < waitUntil do
        task.wait(0.1)
    end
    local registered, playable = 0, 0
    for _, area in ipairs(self:GetRegisteredAreas()) do
        if area.Registered then registered += 1 end
        if area.Playable then playable += 1 end
    end
    print(string.format("[AreaService] Registry ready. Registered=%d/%d Playable=%d.", registered, 20, playable))
end

return AreaService
