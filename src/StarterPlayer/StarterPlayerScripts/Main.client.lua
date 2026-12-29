local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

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
local RequestShop = remotes:WaitForChild("RequestShop")
local ShopUpdated = remotes:WaitForChild("ShopUpdated")
local RequestBuyBait = remotes:WaitForChild("RequestBuyBait")
local RequestBuyRod = remotes:WaitForChild("RequestBuyRod")
local RequestEquipBait = remotes:WaitForChild("RequestEquipBait")
local RequestEquipRod = remotes:WaitForChild("RequestEquipRod")
local BaitDatabase = require(ReplicatedStorage.Shared.BaitDatabase)
local RodDatabase = require(ReplicatedStorage.Shared.RodDatabase)
local AnimalDatabase = require(ReplicatedStorage.Shared.AnimalDatabase)
local TrainingDatabase = require(ReplicatedStorage.Shared.TrainingDatabase)
local MutationDatabase = require(ReplicatedStorage.Shared.MutationDatabase)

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
local statsLabel = makeLabel(top, "Stats", "Cash: --   |   Lv. --   |   Power: --", UDim2.new(0.48, -8, 1, 0), UDim2.new(0.5, 0, 0, 0), 12, Color3.fromRGB(205, 220, 194))
statsLabel.TextXAlignment = Enum.TextXAlignment.Right

local inventoryButton = makeButton(gui, "InventoryButton", "COLLECTION", UDim2.fromOffset(124, 42), UDim2.new(1, -136, 0, 78))
inventoryButton.BackgroundColor3 = Color3.fromRGB(34, 43, 31)
inventoryButton.TextColor3 = Color3.fromRGB(183, 243, 107)
stroke(inventoryButton)

local trainingButton = makeButton(gui, "TrainingButton", "TRAIN", UDim2.fromOffset(96, 42), UDim2.new(1, -240, 0, 78))
trainingButton.BackgroundColor3 = Color3.fromRGB(183, 243, 107)

local shopButton = makeButton(gui, "ShopButton", "SHOP", UDim2.fromOffset(86, 42), UDim2.new(1, -336, 0, 78))
shopButton.BackgroundColor3 = Color3.fromRGB(34, 43, 31)
shopButton.TextColor3 = Color3.fromRGB(183, 243, 107)
stroke(shopButton)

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


local shopPanel = Instance.new("Frame")
shopPanel.Name = "ShopPanel"
shopPanel.Size = UDim2.new(0.9, 0, 0.68, 0)
shopPanel.Position = UDim2.new(0.05, 0, 0.16, 0)
shopPanel.BackgroundColor3 = Color3.fromRGB(22, 28, 21)
shopPanel.Visible = false
shopPanel.Parent = gui
shopPanel.ZIndex = 5
corner(shopPanel, 16)
stroke(shopPanel)
makeLabel(shopPanel, "ShopTitle", "BAIT & ROD SHOP", UDim2.new(1, -64, 0, 36), UDim2.fromOffset(16, 8), 18)
local shopClose = makeButton(shopPanel, "ShopClose", "X", UDim2.fromOffset(38, 34), UDim2.new(1, -50, 0, 8))
shopClose.BackgroundColor3 = Color3.fromRGB(57, 67, 52)
shopClose.TextColor3 = Color3.fromRGB(255, 255, 255)
local shopTabs = Instance.new("Frame")
shopTabs.BackgroundTransparency = 1
shopTabs.Size = UDim2.new(1, -24, 0, 38)
shopTabs.Position = UDim2.fromOffset(12, 48)
shopTabs.Parent = shopPanel
local baitTab = makeButton(shopTabs, "BaitTab", "BAITS", UDim2.new(0.5, -5, 1, 0), UDim2.fromOffset(0, 0))
local rodTab = makeButton(shopTabs, "RodTab", "FISHING RODS", UDim2.new(0.5, -5, 1, 0), UDim2.new(0.5, 5, 0, 0))
rodTab.BackgroundColor3 = Color3.fromRGB(48, 58, 43)
rodTab.TextColor3 = Color3.fromRGB(225, 235, 216)
local shopStatus = makeLabel(shopPanel, "ShopStatus", "Loading shop...", UDim2.new(1, -24, 0, 26), UDim2.fromOffset(14, 91), 13, Color3.fromRGB(183, 243, 107))
local shopList = Instance.new("ScrollingFrame")
shopList.Name = "ShopEntries"
shopList.Size = UDim2.new(1, -24, 1, -130)
shopList.Position = UDim2.fromOffset(12, 120)
shopList.BackgroundColor3 = Color3.fromRGB(30, 37, 28)
shopList.BorderSizePixel = 0
shopList.ScrollBarThickness = 5
shopList.AutomaticCanvasSize = Enum.AutomaticSize.Y
shopList.CanvasSize = UDim2.new()
shopList.Parent = shopPanel
corner(shopList, 10)
local shopLayout = Instance.new("UIListLayout")
shopLayout.Padding = UDim.new(0, 6)
shopLayout.SortOrder = Enum.SortOrder.LayoutOrder
shopLayout.Parent = shopList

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
local shopSnapshot = nil
local shopCategory = "Bait"
local activeTab = "Collection"
local charging = false
local chargeStartedAt = 0
local currentCharge = 0
local catchActive = false
local lastTarget = 0.5
local attractionVisuals = {}
local attractionVisualGeneration = 0

local cinematicCameraActive = false
local cameraReturnGeneration = 0
local throwCameraGeneration = 0
local currentBaitPosition = nil

local rarityColors = {
    Common = Color3.fromRGB(210, 218, 205),
    Uncommon = Color3.fromRGB(115, 225, 125),
    Rare = Color3.fromRGB(95, 165, 255),
    Epic = Color3.fromRGB(190, 115, 255),
    Legendary = Color3.fromRGB(255, 195, 75),
    Mythical = Color3.fromRGB(255, 105, 205),
}
local animalEmojis = {
    Rabbit = "🐰", Chicken = "🐔", Duck = "🦆", Squirrel = "🐿️",
    Hedgehog = "🦔", Frog = "🐸", Fox = "🦊", Deer = "🦌",
    Owl = "🦉", Bear = "🐻", SpiritWolf = "🐺", VerdantStag = "🦌",
}

local function getCamera()
    return workspace.CurrentCamera
end

local function setCameraFocus(position, distance, height, duration)
    local activeCamera = getCamera()
    if not activeCamera or typeof(position) ~= "Vector3" then return end
    cinematicCameraActive = true
    activeCamera.CameraType = Enum.CameraType.Scriptable
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local direction = root and (position - root.Position) or activeCamera.CFrame.LookVector
    if direction.Magnitude < 0.01 then direction = activeCamera.CFrame.LookVector end
    direction = direction.Unit
    local cameraPosition = position - direction * (distance or 13) + Vector3.new(0, height or 5, 0)
    local goal = CFrame.lookAt(cameraPosition, position + Vector3.new(0, 1.2, 0))
    local tween = TweenService:Create(activeCamera,
        TweenInfo.new(duration or 0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
        {CFrame = goal})
    tween:Play()
end

local function returnToPlayerCamera(delaySeconds)
    throwCameraGeneration += 1
    cameraReturnGeneration += 1
    local generation = cameraReturnGeneration
    task.delay(delaySeconds or 0, function()
        if generation ~= cameraReturnGeneration then return end
        local activeCamera = getCamera()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not activeCamera then return end
        if root then
            activeCamera.CameraType = Enum.CameraType.Scriptable
            local goal = CFrame.lookAt(
                root.Position + root.CFrame.LookVector * 11 + Vector3.new(0, 5, 0),
                root.Position + Vector3.new(0, 2, 0)
            )
            local tween = TweenService:Create(activeCamera,
                TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
                {CFrame = goal})
            tween:Play()
            tween.Completed:Once(function()
                if generation == cameraReturnGeneration and humanoid and humanoid.Parent then
                    activeCamera.CameraSubject = humanoid
                    activeCamera.CameraType = Enum.CameraType.Custom
                    cinematicCameraActive = false
                end
            end)
        elseif humanoid then
            activeCamera.CameraSubject = humanoid
            activeCamera.CameraType = Enum.CameraType.Custom
            cinematicCameraActive = false
        end
    end)
end

local function playThrowCamera(landingPosition)
    if typeof(landingPosition) ~= "Vector3" then return end
    cameraReturnGeneration += 1
    throwCameraGeneration += 1
    local generation = throwCameraGeneration
    local activeCamera = getCamera()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not activeCamera or not root then return end
    local startPosition = root.Position + Vector3.new(0, 2.2, 0)
    local direction = landingPosition - startPosition
    local duration = math.clamp(direction.Magnitude / 95, 0.55, 1.45)
    local controlPosition = (startPosition + landingPosition) * 0.5 + Vector3.new(0, math.clamp(direction.Magnitude * 0.16, 5, 18), 0)
    local projectile = Instance.new("Part")
    projectile.Name = "LocalCinematicBait"
    projectile.Shape = Enum.PartType.Ball
    projectile.Size = Vector3.new(0.65, 0.65, 0.65)
    projectile.Material = Enum.Material.Neon
    projectile.Color = Color3.fromRGB(183, 243, 107)
    projectile.Anchored = true
    projectile.CanCollide = false
    projectile.CanTouch = false
    projectile.CanQuery = false
    projectile.Position = startPosition
    projectile.Parent = workspace
    Debris:AddItem(projectile, 3)

    cinematicCameraActive = true
    activeCamera.CameraType = Enum.CameraType.Scriptable
    local startedAt = os.clock()
    while projectile.Parent and generation == throwCameraGeneration and os.clock() - startedAt < duration do
        local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
        local inverse = 1 - alpha
        local point = startPosition * (inverse * inverse)
            + controlPosition * (2 * inverse * alpha)
            + landingPosition * (alpha * alpha)
        projectile.Position = point
        local travelDirection = (landingPosition - point)
        if travelDirection.Magnitude < 0.1 then travelDirection = direction end
        local cameraPosition = point - travelDirection.Unit * 10 + Vector3.new(0, 4.5, 0)
        activeCamera.CFrame = CFrame.lookAt(cameraPosition, point)
        RunService.RenderStepped:Wait()
    end
    if projectile.Parent then projectile:Destroy() end
    if generation ~= throwCameraGeneration then return end
    currentBaitPosition = landingPosition
    setCameraFocus(landingPosition, 12, 5, 0.45)
end

local function focusBattleAnimal(animalId)
    throwCameraGeneration += 1
    local folder = workspace:FindFirstChild("WildAnimals")
    if not folder then return end
    local animal = nil
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and model:GetAttribute("AnimalId") == animalId
            and model:GetAttribute("Reserved") == true then
            animal = model
            break
        end
    end
    if animal and animal.PrimaryPart then
        local position = animal:GetPivot().Position
        setCameraFocus(position, 10, 4, 0.75)
    elseif currentBaitPosition then
        setCameraFocus(currentBaitPosition, 11, 5, 0.65)
    end
end

local function playCaptureOrb(animal)
    if type(animal) ~= "table" then return end
    local position = currentBaitPosition
    local folder = workspace:FindFirstChild("WildAnimals")
    if folder and type(animal.AnimalId) == "string" then
        for _, model in ipairs(folder:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute("AnimalId") == animal.AnimalId
                and model:GetAttribute("Reserved") == true then
                position = model:GetPivot().Position
                break
            end
        end
    end
    if typeof(position) ~= "Vector3" then
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        position = root and root.Position or Vector3.zero
    end

    local mutation = animal.Mutation and MutationDatabase[animal.Mutation]
    local color = mutation and mutation.Color or rarityColors[animal.Rarity] or Color3.fromRGB(183, 243, 107)
    local orb = Instance.new("Part")
    orb.Name = "LocalAnimalCaptureOrb"
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(0.8, 0.8, 0.8)
    orb.Material = Enum.Material.Neon
    orb.Color = color
    orb.Transparency = 0.12
    orb.Anchored = true
    orb.CanCollide = false
    orb.CanTouch = false
    orb.CanQuery = false
    orb.Position = position + Vector3.new(0, 1.5, 0)
    orb.Parent = workspace

    local light = Instance.new("PointLight")
    light.Color = color
    light.Brightness = 2
    light.Range = 14
    light.Parent = orb
    if animal.Mutation and animal.Mutation ~= "Normal" then
        local sparkles = Instance.new("Sparkles")
        sparkles.SparkleColor = color
        sparkles.Parent = orb
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(100, 100)
    billboard.StudsOffset = Vector3.new(0, 0, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = orb
    local icon = Instance.new("TextLabel")
    icon.BackgroundTransparency = 1
    icon.Size = UDim2.fromScale(1, 1)
    icon.Font = Enum.Font.GothamBold
    icon.Text = animalEmojis[animal.AnimalId] or "🐾"
    icon.TextScaled = true
    icon.TextColor3 = Color3.new(1, 1, 1)
    icon.TextStrokeTransparency = 0.25
    icon.Parent = billboard

    local rise = TweenService:Create(orb,
        TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Position = position + Vector3.new(0, 4, 0), Size = Vector3.new(3.2, 3.2, 3.2)})
    rise:Play()
    local pulse = TweenService:Create(orb,
        TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 2, true),
        {Size = Vector3.new(3.7, 3.7, 3.7)})
    pulse:Play()
    Debris:AddItem(orb, 2.8)

    local rarityColor = color
    local mutationText = animal.Mutation and animal.Mutation ~= "Normal" and ("  •  " .. animal.Mutation) or ""
    statusLabel.Text = string.format("CAUGHT: %s  •  %s%s", animal.DisplayName or animal.AnimalId, animal.Rarity or "Common", mutationText)
    statusLabel.TextColor3 = rarityColor
    task.delay(2.4, function()
        if statusLabel.Parent then
            statusLabel.TextColor3 = Color3.fromRGB(235, 241, 226)
        end
    end)
end

local function clearAttractionVisuals()
    for _, visual in ipairs(attractionVisuals) do
        if visual and visual.Parent then visual:Destroy() end
    end
    table.clear(attractionVisuals)
end

local function showAttractionVisuals(position, lifetime)
    if typeof(position) ~= "Vector3" then return end
    attractionVisualGeneration += 1
    local generation = attractionVisualGeneration
    clearAttractionVisuals()
    local marker = Instance.new("Part")
    marker.Name = "LocalBaitBeacon"
    marker.Shape = Enum.PartType.Ball
    marker.Size = Vector3.new(0.75, 0.75, 0.75)
    marker.Material = Enum.Material.Neon
    marker.Color = Color3.fromRGB(183, 243, 107)
    marker.Anchored = true
    marker.CanCollide = false
    marker.CanTouch = false
    marker.CanQuery = false
    marker.Position = position + Vector3.new(0, 0.45, 0)
    marker.Parent = workspace
    table.insert(attractionVisuals, marker)
    local light = Instance.new("PointLight")
    light.Color = marker.Color
    light.Brightness = 1.5
    light.Range = 12
    light.Parent = marker

    for index = 1, 3 do
        local ring = Instance.new("Part")
        ring.Name = "BaitAttractionPulse"
        ring.Shape = Enum.PartType.Cylinder
        ring.Size = Vector3.new(0.12, 2 + index * 1.8, 2 + index * 1.8)
        ring.Material = Enum.Material.Neon
        ring.Color = marker.Color
        ring.Transparency = 0.25 + index * 0.12
        ring.Anchored = true
        ring.CanCollide = false
        ring.CanTouch = false
        ring.CanQuery = false
        ring.CFrame = CFrame.new(position + Vector3.new(0, 0.08 + index * 0.025, 0))
            * CFrame.Angles(0, 0, math.rad(90))
        ring.Parent = workspace
        table.insert(attractionVisuals, ring)
        local tween = TweenService:Create(ring,
            TweenInfo.new(1.25 + index * 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1),
            {Size = Vector3.new(0.12, 7 + index * 2, 7 + index * 2), Transparency = 0.92})
        tween:Play()
    end

    local duration = math.clamp(tonumber(lifetime) or 18, 1, 25)
    task.delay(duration, function()
        if attractionVisualGeneration == generation then clearAttractionVisuals() end
    end)
end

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
                local mutationText = record.Mutation and record.Mutation ~= "Normal" and (record.Mutation .. "  •  ") or ""
                addEntry(index, record.DisplayName or record.AnimalId, string.format("%s%s  •  Size %.2fx", mutationText, record.Rarity or "Unknown", record.SizeMultiplier or 1), Color3.fromRGB(183, 243, 107))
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


local function clearShopEntries()
    for _, child in ipairs(shopList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local function renderShop()
    clearShopEntries()
    if not shopSnapshot then shopStatus.Text = "Waiting for shop data..." return end
    local isBait = shopCategory == "Bait"
    local equippedId = isBait and shopSnapshot.EquippedBait or shopSnapshot.EquippedRod
    local equippedData = isBait and BaitDatabase[equippedId] or RodDatabase[equippedId]
    shopStatus.Text = string.format("Cash: %d  •  Equipped: %s", shopSnapshot.Cash or 0, equippedData and equippedData.DisplayName or "None")
    local database = isBait and BaitDatabase or RodDatabase
    local owned = isBait and (shopSnapshot.BaitInventory or {}) or (shopSnapshot.RodInventory or {})
    local ids = {}
    for id in pairs(database) do table.insert(ids, id) end
    table.sort(ids, function(a,b) return (database[a].Price or 0) < (database[b].Price or 0) end)
    for index, id in ipairs(ids) do
        local item = database[id]
        local hasItem = isBait and ((owned[id] or 0) > 0) or owned[id] == true
        local equipped = equippedId == id
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 66)
        row.BackgroundColor3 = Color3.fromRGB(39, 48, 36)
        row.LayoutOrder = index
        row.Parent = shopList
        corner(row, 8)
        local detail = isBait and string.format("Power %.2fx  •  Range %.2fx  •  Luck +%.2f", item.AttractionPower or 1, item.AttractionRange or 1, item.LuckBonus or 0)
            or string.format("Luck +%.2f  •  Control %.2fx", item.Luck or 0, item.Control or 1)
        makeLabel(row, "ItemName", item.DisplayName, UDim2.new(0.62, -12, 0, 25), UDim2.fromOffset(10, 5), 14, Color3.fromRGB(183, 243, 107))
        makeLabel(row, "Details", detail, UDim2.new(0.62, -12, 0, 22), UDim2.fromOffset(10, 32), 10, Color3.fromRGB(192, 205, 184))
        local actionText = equipped and "EQUIPPED" or (hasItem and "EQUIP" or ("BUY $" .. tostring(item.Price or 0)))
        local action = makeButton(row, "Action", actionText, UDim2.new(0.34, -8, 0, 38), UDim2.new(0.66, 0, 0.5, -19))
        action.TextSize = 11
        if equipped then
            action.Active = false
            action.AutoButtonColor = false
            action.BackgroundColor3 = Color3.fromRGB(65, 76, 58)
            action.TextColor3 = Color3.fromRGB(220, 230, 212)
        else
            action.Activated:Connect(function()
                if isBait then
                    if hasItem then RequestEquipBait:FireServer(id) else RequestBuyBait:FireServer(id) end
                else
                    if hasItem then RequestEquipRod:FireServer(id) else RequestBuyRod:FireServer(id) end
                end
            end)
        end
    end
end

local function setShopCategory(category)
    shopCategory = category
    baitTab.BackgroundColor3 = category == "Bait" and Color3.fromRGB(183, 243, 107) or Color3.fromRGB(48, 58, 43)
    baitTab.TextColor3 = category == "Bait" and Color3.fromRGB(20, 27, 17) or Color3.fromRGB(225, 235, 216)
    rodTab.BackgroundColor3 = category == "Rod" and Color3.fromRGB(183, 243, 107) or Color3.fromRGB(48, 58, 43)
    rodTab.TextColor3 = category == "Rod" and Color3.fromRGB(20, 27, 17) or Color3.fromRGB(225, 235, 216)
    renderShop()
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
    if catchActive or charging or shopPanel.Visible or inventoryPanel.Visible then return end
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

shopButton.Activated:Connect(function()
    shopPanel.Visible = not shopPanel.Visible
    if shopPanel.Visible then RequestShop:FireServer() end
end)
shopClose.Activated:Connect(function() shopPanel.Visible = false end)
baitTab.Activated:Connect(function() setShopCategory("Bait") end)
rodTab.Activated:Connect(function() setShopCategory("Rod") end)

inventoryButton.Activated:Connect(function()
    inventoryPanel.Visible = not inventoryPanel.Visible
    if inventoryPanel.Visible then RequestInventory:FireServer() end
end)
closeButton.Activated:Connect(function() inventoryPanel.Visible = false end)
collectionTab.Activated:Connect(function() setTab("Collection") end)
indexTab.Activated:Connect(function() setTab("Index") end)

local chargeInput = nil

local function cancelCharge()
    charging = false
    chargeInput = nil
    currentCharge = 0
    chargeFill.Size = UDim2.new(0, 0, 1, 0)
    throwButton.Text = "HOLD TO THROW"
end

local function beginCharge(input)
    if charging or catchActive or inventoryPanel.Visible or shopPanel.Visible then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    charging = true
    chargeInput = input
    chargeStartedAt = os.clock()
    currentCharge = 0
    statusLabel.Text = "Charging throw..."
end

throwButton.InputBegan:Connect(beginCharge)

UserInputService.InputEnded:Connect(function(input)
    if not charging or input ~= chargeInput then return end
    charging = false
    chargeInput = nil
    currentCharge = math.clamp((os.clock() - chargeStartedAt) / 1.5, 0, 1)
    chargeFill.Size = UDim2.new(currentCharge, 0, 1, 0)
    local activeCamera = workspace.CurrentCamera
    if not activeCamera then
        statusLabel.Text = "Camera is not ready."
        throwButton.Text = "HOLD TO THROW"
        return
    end
    RequestThrow:FireServer(activeCamera.CFrame.LookVector, currentCharge)
    statusLabel.Text = "Bait thrown. Waiting for an animal..."
    throwButton.Text = "HOLD TO THROW"
end)

UserInputService.WindowFocusReleased:Connect(function()
    if charging then
        cancelCharge()
        statusLabel.Text = "Throw charge cancelled."
    end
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
    showAttractionVisuals(result.LandingPosition, result.ExpiresIn)
    task.spawn(playThrowCamera, result.LandingPosition)
    statusLabel.Text = string.format("Bait landed! Animals can sense it nearby.  •  %.0f studs", result.Distance or 0)
end)

CatchState.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then return end

    if payload.Type == "Attracting" then
        statusLabel.Text = payload.Message or "An animal is approaching..."
    elseif payload.Type == "BattleStarted" then
        clearAttractionVisuals()
        catchActive = true
        catchPanel.Visible = true
        catchTitle.Text = string.upper(payload.AnimalName or "ANIMAL") .. "  •  " .. string.upper(payload.Rarity or "")
        catchProgress.Text = "Progress: 0%"
        catchHint.Text = "Tap the bar where the green marker is moving."
        lastTarget = payload.Target or 0.5
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
        statusLabel.Text = "Catch battle started!"
        task.spawn(focusBattleAnimal, payload.AnimalId)
    elseif payload.Type == "TargetUpdate" then
        lastTarget = payload.Target or lastTarget
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
    elseif payload.Type == "BattleUpdate" then
        lastTarget = payload.Target or lastTarget
        targetMarker.Position = UDim2.new(lastTarget, 0, 0, 4)
        catchProgress.Text = string.format("Progress: %d%%", math.floor(payload.Progress or 0))
        catchHint.Text = payload.Success and "Nice timing!" or "Missed! Try again."
    elseif payload.Type == "Caught" then
        clearAttractionVisuals()
        catchActive = false
        catchPanel.Visible = false
        statusLabel.Text = string.format("Caught %s! +%d Cash  •  +%d EXP%s",
            payload.Animal.DisplayName, payload.Reward or 0, payload.PlayerEXP or 0,
            payload.LevelledUp and "  •  LEVEL UP!" or "")
        playCaptureOrb(payload.Animal)
        returnToPlayerCamera(2.1)
        currentBaitPosition = nil
    elseif payload.Type == "Escaped" or payload.Type == "InventoryFull" then
        clearAttractionVisuals()
        catchActive = false
        catchPanel.Visible = false
        statusLabel.Text = payload.Message or "Encounter ended."
        returnToPlayerCamera(0.25)
        currentBaitPosition = nil
    end
end)

ShopUpdated.OnClientEvent:Connect(function(payload)
    if type(payload) == "table" and payload.Type == "Snapshot" then
        shopSnapshot = payload.Data
        renderShop()
        if payload.Message then shopStatus.Text = payload.Message end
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
        local level = stats and stats:FindFirstChild("Level")
        statsLabel.Text = string.format("Cash: %s   |   Lv. %s   |   Power: %s",
            cash and tostring(cash.Value) or "--",
            level and tostring(level.Value) or "--",
            power and tostring(power.Value) or "--")
        task.wait(1)
    end
end)

setTab("Collection")
setShopCategory("Bait")
