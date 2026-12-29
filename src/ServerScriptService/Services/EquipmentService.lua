local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local EquipmentService = {}
local lastRequestAt = {}
local REQUEST_COOLDOWN = 0.25

local function getSnapshot(data)
    return {
        Cash = data.Cash,
        BaitInventory = table.clone(data.BaitInventory),
        RodInventory = table.clone(data.RodInventory),
        EquippedBait = data.EquippedBait,
        EquippedRod = data.EquippedRod,
    }
end

local function sendSnapshot(player, data, message)
    ReplicatedStorage.Remotes.ShopUpdated:FireClient(player, {Type = "Snapshot", Data = getSnapshot(data), Message = message})
end

local function updateCash(player, data)
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Cash")
    if cash then cash.Value = data.Cash end
end

local function canRequest(player)
    local now = os.clock()
    if lastRequestAt[player] and now - lastRequestAt[player] < REQUEST_COOLDOWN then return false end
    lastRequestAt[player] = now
    return true
end

function EquipmentService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    local requestShop = remotes:WaitForChild("RequestShop")
    local buyBait = remotes:WaitForChild("RequestBuyBait")
    local buyRod = remotes:WaitForChild("RequestBuyRod")
    local equipBait = remotes:WaitForChild("RequestEquipBait")
    local equipRod = remotes:WaitForChild("RequestEquipRod")

    requestShop.OnServerEvent:Connect(function(player)
        if not canRequest(player) then return end
        local data = DataService:Get(player)
        if data then sendSnapshot(player, data) end
    end)

    local function purchase(player, itemId, database, isBait)
        if not canRequest(player) then return end
        if typeof(itemId) ~= "string" or #itemId > 64 then return end
        local data = DataService:Get(player)
        local item = database[itemId]
        if not data or not item then return end
        if isBait then
            if (data.BaitInventory[itemId] or 0) > 0 then sendSnapshot(player, data, "You already own this bait.") return end
        elseif data.RodInventory[itemId] == true then
            sendSnapshot(player, data, "You already own this rod.")
            return
        end
        local price = item.Price
        if typeof(price) ~= "number" or price < 0 or price ~= price or math.abs(price) == math.huge then
            sendSnapshot(player, data, "This item cannot be purchased.")
            return
        end
        if data.Cash < price then sendSnapshot(player, data, "Not enough Cash.") return end
        data.Cash -= price
        if isBait then data.BaitInventory[itemId] = 1 else data.RodInventory[itemId] = true end
        DataService:MarkDirty(player)
        updateCash(player, data)
        sendSnapshot(player, data, (isBait and "Bait" or "Rod") .. " purchased successfully.")
    end

    buyBait.OnServerEvent:Connect(function(player, id) purchase(player, id, BaitDatabase, true) end)
    buyRod.OnServerEvent:Connect(function(player, id) purchase(player, id, RodDatabase, false) end)

    equipBait.OnServerEvent:Connect(function(player, id)
        if not canRequest(player) then return end
        if typeof(id) ~= "string" or #id > 64 then return end
        local data = DataService:Get(player)
        if not data then return end
        if not BaitDatabase[id] or (data.BaitInventory[id] or 0) < 1 then sendSnapshot(player, data, "You do not own that bait.") return end
        data.EquippedBait = id
        DataService:MarkDirty(player)
        sendSnapshot(player, data, "Bait equipped.")
    end)

    equipRod.OnServerEvent:Connect(function(player, id)
        if not canRequest(player) then return end
        if typeof(id) ~= "string" or #id > 64 then return end
        local data = DataService:Get(player)
        if not data then return end
        if not RodDatabase[id] or data.RodInventory[id] ~= true then sendSnapshot(player, data, "You do not own that rod.") return end
        data.EquippedRod = id
        DataService:MarkDirty(player)
        sendSnapshot(player, data, "Fishing rod equipped.")
    end)

    Players.PlayerRemoving:Connect(function(player) lastRequestAt[player] = nil end)
end
return EquipmentService
