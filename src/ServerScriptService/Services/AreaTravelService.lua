-- Server-authoritative area unlock and travel flow.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AreaDatabase = require(ReplicatedStorage.Shared.AreaDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local AreaService = require(ServerScriptService.Services.AreaService)

local AreaTravelService = {}
local lastRequest = {}
local lastTravel = {}
local REQUEST_COOLDOWN = 0.75
local TRAVEL_COOLDOWN = 3

local requestRemote
local updateRemote

local function isAreaDefinition(areaId)
    local definition = type(areaId) == "string" and AreaDatabase[areaId]
    return type(definition) == "table" and type(definition.Order) == "number"
        and definition or nil
end

local function getSpawn(areaId)
    local runtime = AreaService:GetRuntime(areaId)
    local spawn = runtime and runtime.Folder:FindFirstChild("AreaSpawn")
    if spawn and spawn:IsA("BasePart") then return spawn end
    return nil
end

function AreaTravelService:GetAreaStatus(player)
    local data = DataService:Get(player)
    if not data then return {} end

    local current = AreaService:GetAreaForPlayer(player)
    local result = {}
    for areaId, definition in pairs(AreaDatabase) do
        if type(definition) == "table" and type(definition.Order) == "number" then
            local unlocked = data.UnlockedAreas and data.UnlockedAreas[areaId] == true
            local runtime = AreaService:GetRuntime(areaId)
            local playable = runtime ~= nil and runtime.IsPlayable
            local currentHere = current ~= nil and current.Id == areaId
            local status
            if currentHere then
                status = "Current"
            elseif not unlocked then
                status = "Locked"
            elseif not playable or not getSpawn(areaId) then
                status = "Unavailable"
            else
                status = "Travel"
            end
            table.insert(result, {
                Id = areaId,
                Name = definition.DisplayName or areaId,
                Realm = definition.Realm or "Unknown",
                Order = definition.Order,
                Unlocked = unlocked,
                Playable = playable,
                Current = currentHere,
                Status = status,
            })
        end
    end
    table.sort(result, function(a, b) return a.Order < b.Order end)
    return result
end

function AreaTravelService:GrantUnlock(player, areaId, reason)
    local definition = isAreaDefinition(areaId)
    if not definition then return false, "Unknown area." end
    if type(reason) ~= "string" or #reason < 3 or #reason > 120 then
        return false, "A valid server-side unlock reason is required."
    end
    if not AreaService:GetRuntime(areaId) then
        return false, "This area has not been registered in the world yet."
    end
    local data = DataService:Get(player)
    if not data then return false, "Player data is unavailable." end
    data.UnlockedAreas = data.UnlockedAreas or {EnchantedMeadow = true}
    if data.UnlockedAreas[areaId] then return true, "Area already unlocked." end
    data.UnlockedAreas[areaId] = true
    DataService:MarkDirty(player)
    updateRemote:FireClient(player, {
        Type = "Areas",
        Areas = self:GetAreaStatus(player),
        Message = definition.DisplayName .. " unlocked.",
    })
    return true
end

function AreaTravelService:Travel(player, areaId)
    local definition = isAreaDefinition(areaId)
    if not definition then return false, "Unknown destination." end
    local data = DataService:Get(player)
    if not data then return false, "Player data is unavailable." end
    if not data.UnlockedAreas or data.UnlockedAreas[areaId] ~= true then
        return false, "This area is still locked."
    end
    local runtime = AreaService:GetRuntime(areaId)
    if not runtime or not runtime.IsPlayable then
        return false, "This area is not ready for travel yet."
    end
    local spawn = getSpawn(areaId)
    if not spawn then return false, "This area's travel point is not ready." end

    local current = AreaService:GetAreaForPlayer(player)
    if not current or not current.IsPlayable then
        return false, "You must be inside a playable area to travel."
    end
    if current.Id == areaId then return true, "You are already here." end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or humanoid.Health <= 0 or not root then
        return false, "Your character is not ready."
    end

    local now = os.clock()
    if now - (lastTravel[player] or 0) < TRAVEL_COOLDOWN then
        return false, "Please wait before travelling again."
    end
    lastTravel[player] = now

    character:PivotTo(spawn.CFrame + Vector3.new(0, 3, 0))
    return true, "Travelled to " .. (definition.DisplayName or areaId) .. "."
end

local function onRequest(player, action, areaId)
    local now = os.clock()
    if now - (lastRequest[player] or 0) < REQUEST_COOLDOWN then return end
    lastRequest[player] = now

    if action == "GetAreas" then
        updateRemote:FireClient(player, {
            Type = "Areas",
            Areas = AreaTravelService:GetAreaStatus(player),
        })
        return
    end
    if action == "Travel" then
        local success, message = AreaTravelService:Travel(player, areaId)
        updateRemote:FireClient(player, {
            Type = "Result",
            Success = success,
            Message = message,
            Areas = AreaTravelService:GetAreaStatus(player),
        })
    end
end

function AreaTravelService:Start()
    -- Bootstrap requires services before it creates runtime remotes, so resolve
    -- these only when Start is called after the remote setup phase.
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    requestRemote = remotes:WaitForChild("RequestAreaTravel")
    updateRemote = remotes:WaitForChild("AreaTravelUpdated")
    requestRemote.OnServerEvent:Connect(onRequest)
    Players.PlayerRemoving:Connect(function(player)
        lastRequest[player] = nil
        lastTravel[player] = nil
    end)
    print("[AreaTravelService] Server-authoritative unlock and travel service ready.")
end

return AreaTravelService
