local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage.Shared.GameConfig)
local TrainingDatabase = require(ReplicatedStorage.Shared.TrainingDatabase)
local DataService = require(ServerScriptService.Services.DataService)
local IdleFishingService = require(ServerScriptService.Services.IdleFishingService)

local TrainingService = {}
local lastTrainingAt = {}

local function expRequiredForNextPower(power)
    return GameConfig.Training.BaseEXPToNextPower + (power * GameConfig.Training.EXPPerPower)
end

local function updateLeaderstats(player, data)
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return end
    local exp = stats:FindFirstChild("EXP")
    local power = stats:FindFirstChild("ThrowPower")
    if exp then exp.Value = data.EXP end
    if power then power.Value = data.ThrowPower end
end

function TrainingService:Start()
    local remotes = ReplicatedStorage:WaitForChild("Remotes")
    local requestTrain = remotes:WaitForChild("RequestTrain")
    local resultRemote = remotes:WaitForChild("TrainingResult")

    requestTrain.OnServerEvent:Connect(function(player, equipmentId)
        if IdleFishingService:IsActive(player) then
            resultRemote:FireClient(player, false, "Stop Idle Fishing before training.")
            return
        end
        local now = os.clock()
        if lastTrainingAt[player] and now - lastTrainingAt[player] < GameConfig.Training.CooldownSeconds then
            resultRemote:FireClient(player, false, "Please wait before training again.")
            return
        end
        -- Rate-limit malformed and unknown requests too, not only successful training.
        lastTrainingAt[player] = now

        if typeof(equipmentId) ~= "string" or #equipmentId > 64 then
            resultRemote:FireClient(player, false, "Invalid training equipment.")
            return
        end

        local equipment = TrainingDatabase[equipmentId]
        local data = DataService:Get(player)
        if not equipment then
            resultRemote:FireClient(player, false, "Unknown training equipment.")
            return
        end
        if not data then
            resultRemote:FireClient(player, false, "Player data is not ready.")
            return
        end

        if data.ThrowPower < equipment.RequiredThrowPower then
            resultRemote:FireClient(player, false, "Your Throw Power is too low for this equipment.")
            return
        end

        data.EXP += equipment.EXPPerSession

        local powerIncreased = false
        while data.EXP >= expRequiredForNextPower(data.ThrowPower) do
            data.EXP -= expRequiredForNextPower(data.ThrowPower)
            data.ThrowPower += 1
            powerIncreased = true
        end

        DataService:MarkDirty(player)
        updateLeaderstats(player, data)
        resultRemote:FireClient(player, true, {
            EXP = data.EXP,
            ThrowPower = data.ThrowPower,
            PowerIncreased = powerIncreased,
        })
    end)

    Players.PlayerRemoving:Connect(function(player)
        lastTrainingAt[player] = nil
    end)
end

return TrainingService
