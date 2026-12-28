local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local RequestThrow = remotes:WaitForChild("RequestThrow")
local ThrowResult = remotes:WaitForChild("ThrowResult")
local RequestCatchAction = remotes:WaitForChild("RequestCatchAction")
local CatchState = remotes:WaitForChild("CatchState")
local RequestInventory = remotes:WaitForChild("RequestInventory")
local RequestTrain = remotes:WaitForChild("RequestTrain")
local TrainingResult = remotes:WaitForChild("TrainingResult")
local InventoryUpdated = remotes:WaitForChild("InventoryUpdated")
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local TrainingDatabase = require(ReplicatedStorage.Shared.TrainingDatabase)

local gui = Instance.new("ScreenGui")
gui.Name = "ThrowABaitHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 20
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(instance, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius or 12)
    item.Parent = instance
end

local function stroke(instance, color, thickness)
    local item = Instance.new("UIStroke")
    item.Color = color or Color3.fromRGB(183, 243, 107)
    item.Thickness = thickness or 1
    item.Transparency = 0.2
    item.Parent = instance
end

local function makeLabel(parent, name, text, size, position, textSize, color)
    local item = Instance.new("TextLabel")
    item.Name = name
    item.BackgroundTransparency = 1
    item.Size = size
    item.Position = position
    item.Font = Enum.Font.GothamBold
    item.Text = text
    item.TextSize = textSize or 16
    item.TextColor3 = color or Color3.fromRGB(245, 248, 240)
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local function makeButton(parent, name, text, size, position)
    local item = Instance.new("TextButton")
    item.Name = name
    item.Size = size
    item.Position = position
    item.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
    item.TextColor3 = Color3.fromRGB(20, 27, 17)
    item.Font = Enum.Font.GothamBold
    item.TextSize = 15
    item.Text = text
    item.AutoButtonColor = true
    item.Parent = parent
    corner(item, 12)
    return item
end

local top = Instance.new("Frame")
top.Name = "TopBar"
top.Size = UDim2.new(1, -24, 0, 54)
top.Position = UDim2.fromOffset(12, 12)
top.BackgroundColor3 = Color3.fromRGB(24, 30, 23)
top.Parent = gui
corner(top, 14)
stroke(top)

makeLabel(top, "GameTitle", "THROW A BAIT", UDim2.new(0.48, 0, 1, 0), UDim2.fromOffset(14, 0), 17)
local statsLabel = makeLabel(top, "Stats", "Cash: --   |   Power: --", UDim2.new(0.48, -8, 1, 0), UDim2.new(0.5, 0, 0, 0), 13, Color3.fromRGB(205, 220, 194))
statsLabel.TextXAlignment = Enum.TextXAlignment.Right

local inventoryButton = makeButton(gui, "InventoryButton", "COLLECTION", UDim2.fromOffset(124, 42), UDim2.new(1, -136, 0, 78))
inventoryButton.BackgroundColor3 = Color3.fromRGB(34, 43, 31)
inventoryButton.TextColor3 = Color3.fromRGB(183, 243, 107)
stroke(inventoryButton)

local trainingButton = makeButton(gui, "TrainingButton", "TRAIN", UDim2.fromOffset(96, 42), UDim2.new(1, -240, 0, 78))
trainingButton.BackgroundColor3 = Color3.fromRGB(183, 243, 107)

local statusLabel = makeLabel(gui, "Status", "Hold THROW to charge, then release.", UDim2.new(1, -32, 0, 30), UDim2.new(0, 16, 1, -166), 14, Color3.fromRGB(235, 241, 226))
statusLabel.TextXAlignment = Enum.TextXAlignment.Center

local throwButton = makeButton(gui, "ThrowButton", "HOLD TO THROW", UDim2.new(0, 220, 0, 58), UDim2.new(0.5, -110, 1, -112))
throwButton.TextSize = 18

local chargeBack = Instance.new("Frame")
chargeBack.Name = "ChargeBack"
chargeBack.Size = UDim2.new(0, 220, 0, 9)
chargeBack.Position = UDim2.new(0.5, -110, 1, -48)
chargeBack.BackgroundColor3 = Color3.fromRGB(52, 61, 48)
chargeBack.Parent = gui
corner(chargeBack, 6)

local chargeFill = Instance.new("Frame")
chargeFill.Name = "ChargeFill"
chargeFill.Size = UDim2.new(0, 0, 1, 0)
chargeFill.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
chargeFill.Parent = chargeBack
corner(chargeFill, 6)

local inventoryPanel = Instance.new("Frame")
inventoryPanel.Name = "CollectionPanel"
inventoryPanel.Size = UDim2.new(0.9, 0, 0.68, 0)
inventoryPanel.Position = UDim2.new(0.05, 0, 0.16, 0)
inventoryPanel.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
inventoryPanel.Visible = false
inventoryPanel.Parent = gui
corner(inventoryPanel, 16)
stroke(inventoryPanel)

makeLabel(inventoryPanel, "PanelTitle", "YOUR COLLECTION", UDim2.new(1, -64, 0, 36), UDim2.fromOffset(16, 8), 18)
local closeButton = makeButton(inventoryPanel, "Close", "X", UDim2.fromOffset(38, 34), UDim2.new(1, -50, 0, 8))
closeButton.BackgroundColor3 = Color3.fromRGB(57, 67, 52)
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)

local tabRow = Instance.new("Frame")
tabRow.BackgroundTransparency = 1
tabRow.Size = UDim2.new(1, -24, 0, 38)
tabRow.Position = UDim2.fromOffset(12, 48)
tabRow.Parent = inventoryPanel

local collectionTab = makeButton(tabRow, "CollectionTab", "ANIMALS", UDim2.new(0.5, -5, 1, 0), UDim2.fromOffset(0, 0))
local indexTab = makeButton(tabRow, "IndexTab", "ANIMAL INDEX", UDim2.new(0.5, -5, 1, 0), UDim2.new(0.5, 5, 0, 0))
indexTab.BackgroundColor3 = Color3.fromRGB(48, 58, 43)
indexTab.TextColor3 = Color3.fromRGB(225, 235, 216)

local countLabel = makeLabel(inventoryPanel, "Count", "Loading collection...", UDim2.new(1, -24, 0, 26), UDim2.fromOffset(14, 91), 13, Color3.fromRGB(183, 243, 107))

local list = Instance.new("ScrollingFrame")
list.Name = "Entries"
list.Size = UDim2.new(1, -24, 1, -130)
list.Position = UDim2.fromOffset(12, 120)
list.BackgroundColor3 = Color3.fromRGB(30, 37, 28)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = inventoryPanel
corner(list, 10)

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

local catchPanel = Instance.new("Frame")
catchPanel.Name = "CatchPanel"
catchPanel.Size = UDim2.new(0.88, 0, 0, 170)
catchPanel.Position = UDim2.new(0.06, 0, 0.5, -85)
catchPanel.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
catchPanel.Visible = false
catchPanel.Parent = gui
corner(catchPanel, 16)
stroke(catchPanel)

local catchTitle = makeLabel(catchPanel, "CatchTitle", "CATCH THE ANIMAL", UDim2.new(1, -24, 0, 28), UDim2.fromOffset(12, 8), 17)
catchTitle.TextXAlignment = Enum.TextXAlignment.Center
local catchProgress = makeLabel(catchPanel, "Progress", "Progress: 0%", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(12, 39), 13, Color3.fromRGB(183, 243, 107))
catchProgress.TextXAlignment = Enum.TextXAlignment.Center

local catchBar = Instance.new("Frame")
catchBar.Name = "CatchBar"
catchBar.Size = UDim2.new(1, -32, 0, 54)
catchBar.Position = UDim2.fromOffset(16, 72)
catchBar.BackgroundColor3 = Color3.fromRGB(47, 58, 42)
catchBar.Active = true
catchBar.Parent = catchPanel
corner(catchBar, 10)

local targetMarker = Instance.new("Frame")
targetMarker.Name = "Target"
targetMarker.AnchorPoint = Vector2.new(0.5, 0)
targetMarker.Size = UDim2.new(0, 12, 1, -8)
targetMarker.Position = UDim2.new(0.5, 0, 0, 4)
targetMarker.BackgroundColor3 = Color3.fromRGB(183, 243, 107)
targetMarker.Parent = catchBar
corner(targetMarker, 6)

local catchHint = makeLabel(catchPanel, "Hint", "Tap the bar where the marker is moving.", UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 132), 12, Color3.fromRGB(210, 220, 202))
catchHint.TextXAlignment = Enum.TextXAlignment.Center

local snapshot = nil
local activeTab = "Collection"
local charging = false
local chargeStartedAt = 0
local currentCharge = 0
local catchActive = false
local lastTarget = 0.5

local function clearEntries()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local function addEntry(order, title, detail, color)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 54)
    row.BackgroundColor3 = Color3.fromRGB(39, 48, 36)
    row.LayoutOrder = order
    row.Parent = list
    corner(row, 8)

    local titleLabel = makeLabel(row, "Name", title, UDim2.new(1, -16, 0, 25), UDim2.fromOffset(10, 4), 14, color)
    local detailLabel = makeLabel(row, "Detail", detail, UDim2.new(1, -16, 0, 20), UDim2.fromOffset(10, 28), 11, Color3.fromRGB(192, 205, 184))
    detailLabel.Font = Enum.Font.Gotham
end

local function renderSnapshot()
    clearEntries()
    if not snapshot then
        countLabel.Text = "Waiting for collection data..."
        return
    end

    if activeTab == "Collection" then
        countLabel.Text = string.format("%d / %d animals", snapshot.InventoryCount or 0, snapshot.InventoryCapacity or 250)
        local inventory = table.clone(snapshot.Inventory or {})
        table.sort(inventory, function(a, b)
            return (a.CaughtAt or 0) > (b.CaughtAt or 0)
        end)
        if #inventory == 0 then
            addEntry(1, "No animals yet", "Throw your bait to attract your first animal.", Color3.fromRGB(183, 243, 107))
        else
            for index, record in ipairs(inventory) do
                addEntry(index, record.DisplayName or record.AnimalId, string.format("%s  •  Size %.2fx", record.Rarity or "Unknown", record.SizeMultiplier or 1), Color3.fromRGB(183, 243, 107))
            end
        end
    else
        countLabel.Text = string.format("Discovered %d / %d species", snapshot.DiscoveredCount or 0, snapshot.TotalSpecies or 0)
        local entries = {}
        for animalId, animal in pairs(AnimalDatabase) do
            table.insert(entries, {Id = animalId, Data = animal})
        end
        table.sort(entries, function(a, b)
            return a.Data.DisplayName < b.Data.DisplayName
        end)
        for index, entry in ipairs(entries) do
            local found = snapshot.DiscoveredAnimals and snapshot.DiscoveredAnimals[entry.Id] == true
            addEntry(index, found and entry.Data.DisplayName or "???", found and (entry.Data.Rarity .. "  •  Discovered") or "Not discovered", found and Color3.fromRGB(183, 243, 107) or Color3.fromRGB(135, 145, 128))
        end
    end
end

local function setTab(tab)
    activeTab = tab
    collectionTab.BackgroundColor3 = tab == "Collection" and Color3.fromRGB(183, 243, 107) or Color3.fromRGB(48, 58, 43)
    collectionTab.TextColor3 = tab == "Collection" and Color3.fromRGB(20, 27, 17) or Color3.fromRGB(225, 235, 216)
    indexTab.BackgroundColor3 = tab == "Index" and Color3.fromRGB(183, 243, 107) or Color3.fromRGB(48, 58, 43)
    indexTab.TextColor3 = tab == "Index" and Color3.fromRGB(20, 27, 17) or Color3.fromRGB(225, 235, 216)
    renderSnapshot()
end

trainingButton.Activated:Connect(function()
    if catchActive or charging then return end
    local stats = player:FindFirstChild("leaderstats")
    local powerValue = stats and stats:FindFirstChild("ThrowPower")
    local power = powerValue and powerValue.Value or 1
    local selectedId, selectedPower = nil, -1
    for equipmentId, equipment in pairs(TrainingDatabase) do
        if equipment.RequiredThrowPower <= power and equipment.RequiredThrowPower > selectedPower then
            selectedId = equipmentId
            selectedPower = equipment.RequiredThrowPower
        end
    end
    if selectedId then
        RequestTrain:FireServer(selectedId)
        statusLabel.Text = "Training..."
    else
        statusLabel.Text = "No training equipment unlocked yet."
    end
end)

inventoryButton.Activated:Connect(function()
    inventoryPanel.Visible = not inventoryPanel.Visible
    if inventoryPanel.Visible then RequestInventory:FireServer() end
end)
closeButton.Activated:Connect(function() inventoryPanel.Visible = false end)
collectionTab.Activated:Connect(function() setTab("Collection") end)
indexTab.Activated:Connect(function() setTab("Index") end)

local function beginCharge(input)
    if charging or catchActive or inventoryPanel.Visible then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    charging = true
    chargeStartedAt = os.clock()
    currentCharge = 0
    statusLabel.Text = "Charging throw..."
end

throwButton.InputBegan:Connect(beginCharge)

UserInputService.InputEnded:Connect(function(input)
    if not charging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    charging = false
    currentCharge = math.clamp((os.clock() - chargeStartedAt) / 1.5, 0, 1)
    chargeFill.Size = UDim2.new(currentCharge, 0, 1, 0)
    local activeCamera = workspace.CurrentCamera
    if not activeCamera then
        statusLabel.Text = "Camera is not ready."
        return
    end
    RequestThrow:FireServer(activeCamera.CFrame.LookVector, currentCharge)
    statusLabel.Text = "Bait thrown. Waiting for an animal..."
    throwButton.Text = "HOLD TO THROW"
end)

RunService.RenderStepped:Connect(function()
    if charging then
        currentCharge = math.clamp((os.clock() - chargeStartedAt) / 1.5, 0, 1)
        chargeFill.Size = UDim2.new(currentCharge, 0, 1, 0)
        throwButton.Text = string.format("THROW  %d%%", math.floor(currentCharge * 100))
    end
end)

catchBar.InputBegan:Connect(function(input)
    if not catchActive then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local width = catchBar.AbsoluteSize.X
    if width <= 0 then return end
    local position = math.clamp((input.Position.X - catchBar.AbsolutePosition.X) / width, 0, 1)
    RequestCatchAction:FireServer(position)
end)

TrainingResult.OnClientEvent:Connect(function(success, result)
    if not success then
        statusLabel.Text = tostring(result)
        return
    end
    statusLabel.Text = result.PowerIncreased and "Training complete! Throw Power increased." or "Training complete! EXP gained."
end)

ThrowResult.OnClientEvent:Connect(function(success, result)
    if not success then
        statusLabel.Text = tostring(result)
        return
    end
    statusLabel.Text = string.format("Throw: %.0f studs  •  Luck %.2f", result.Distance or 0, result.Luck or 0)
end)

CatchState.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then return end

    if payload.Type == "Attracting" then
        statusLabel.Text = payload.Message or "An animal is approaching..."
    elseif payload.Type == "BattleStarted" then
        catchActive = true
        catchPanel.Visible = true
        catchTitle.Text = string.upper(payload.AnimalName or "ANIMAL") .. "  •  " .. string.upper(payload.Rarity or "")
        catchProgress.Text = "Progress: 0%"
        catchHint.Text = "Tap the bar where the green marker is moving."
        lastTarget = payload.Target or 0.5
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
        statusLabel.Text = "Catch battle started!"
    elseif payload.Type == "TargetUpdate" then
        lastTarget = payload.Target or lastTarget
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
    elseif payload.Type == "BattleUpdate" then
        lastTarget = payload.Target or lastTarget
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
        catchProgress.Text = string.format("Progress: %d%%", math.floor(payload.Progress or 0))
        catchHint.Text = payload.Success and "Nice timing!" or "Missed! Try again."
    elseif payload.Type == "Caught" then
        catchActive = false
        catchPanel.Visible = false
        statusLabel.Text = string.format("Caught %s! +%d Cash", payload.Animal.DisplayName, payload.Reward or 0)
    elseif payload.Type == "Escaped" or payload.Type == "InventoryFull" then
        catchActive = false
        catchPanel.Visible = false
        statusLabel.Text = payload.Message or "Encounter ended."
    end
end)

InventoryUpdated.OnClientEvent:Connect(function(payload)
    if type(payload) == "table" and payload.Type == "Snapshot" then
        snapshot = payload.Data
        renderSnapshot()
    end
end)

task.spawn(function()
    while gui.Parent do
        local stats = player:FindFirstChild("leaderstats")
        local cash = stats and stats:FindFirstChild("Cash")
        local power = stats and stats:FindFirstChild("ThrowPower")
        statsLabel.Text = string.format("Cash: %s   |   Power: %s", cash and tostring(cash.Value) or "--", power and tostring(power.Value) or "--")
        task.wait(1)
    end
end)

setTab("Collection")
