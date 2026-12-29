-- Lightweight environmental motion and spatial ambience for the generated Enchanted Meadow.
-- Audio uses Creator Store sound effects; verify experience permission and playback in Studio.
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local MeadowPresentationService = {}
local started = false

local AUDIO = {
    Birds = {Id = "9116970949", Volume = 0.16, Looped = true, MaxDistance = 125},
    WindLeaves = {Id = "9116258071", Volume = 0.10, Looped = true, MaxDistance = 145},
    Stream = {Id = "9120552550", Volume = 0.12, Looped = true, MaxDistance = 85},
}

local function findGeneratedMap()
    local existing = Workspace:FindFirstChild("EnchantedMeadow_Generated")
    if existing then return existing end
    return Workspace:WaitForChild("EnchantedMeadow_Generated", 30)
end

local function addSpatialSound(parent, name, config)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = "rbxassetid://" .. config.Id
    sound.Volume = config.Volume
    sound.Looped = config.Looped
    sound.RollOffMode = Enum.RollOffMode.InverseTapered
    sound.RollOffMinDistance = 12
    sound.RollOffMaxDistance = config.MaxDistance
    sound.Parent = parent
    sound:Play()
    return sound
end

local function makeEmitter(parent, name, position)
    local anchor = Instance.new("Part")
    anchor.Name = name
    anchor.Size = Vector3.new(1, 1, 1)
    anchor.CFrame = CFrame.new(position)
    anchor.Anchored = true
    anchor.Transparency = 1
    anchor.CanCollide = false
    anchor.CanTouch = false
    anchor.CanQuery = false
    anchor.Parent = parent
    local attachment = Instance.new("Attachment")
    attachment.Name = "SoundEmitter"
    attachment.Parent = anchor
    return attachment
end

local function animateWindmill(map)
    local rotor = map:FindFirstChild("OldWindmill", true)
        and map.OldWindmill:FindFirstChild("WindmillRotor")
    if not rotor or not rotor.PrimaryPart then
        warn("[MeadowPresentation] WindmillRotor or PrimaryPart missing; rotor animation skipped.")
        return
    end

    local basePivot = rotor:GetPivot()
    task.spawn(function()
        local angle = 0
        while rotor.Parent do
            local dt = task.wait(0.04)
            angle = (angle + dt * math.rad(8)) % (math.pi * 2)
            rotor:PivotTo(basePivot * CFrame.Angles(0, 0, angle))
        end
    end)
end

local function animateFoliage(map)
    local nature = map:FindFirstChild("NatureDecor")
    if not nature then return end

    local animated = 0
    for _, item in ipairs(nature:GetChildren()) do
        if item:IsA("BasePart") and item.Name:match("^MeadowTreeCanopyLight") then
            animated += 1
            local base = item.CFrame
            local sway = TweenService:Create(
                item,
                TweenInfo.new(3.5 + (animated % 4) * 0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                {CFrame = base * CFrame.Angles(math.rad(2.2), 0, math.rad(3.5))}
            )
            sway:Play()
        end
    end
end

local function animateWater(map)
    local water = map:FindFirstChild("WaterFeatures")
    if not water then return end

    for _, surface in ipairs(water:GetChildren()) do
        if surface:IsA("BasePart") then
            local baseTransparency = surface.Transparency
            TweenService:Create(
                surface,
                TweenInfo.new(4.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                {Transparency = math.clamp(baseTransparency + 0.07, 0, 0.45)}
            ):Play()
        end
    end
end

local function startAmbientAudio(map)
    local audioFolder = map:FindFirstChild("AmbientAudio")
    if not audioFolder then
        audioFolder = Instance.new("Folder")
        audioFolder.Name = "AmbientAudio"
        audioFolder.Parent = map
    end

    local treeEmitter = makeEmitter(audioFolder, "BirdsongEmitter", Vector3.new(0, 24, 80))
    local windEmitter = makeEmitter(audioFolder, "WindEmitter", Vector3.new(-85, 14, 0))
    local streamEmitter = makeEmitter(audioFolder, "StreamEmitter", Vector3.new(68, 5, 55))

    addSpatialSound(treeEmitter, "MeadowBirdsong", AUDIO.Birds)
    addSpatialSound(windEmitter, "MeadowWindAndLeaves", AUDIO.WindLeaves)
    addSpatialSound(streamEmitter, "WhisperingRiverFlow", AUDIO.Stream)

    local weatherConnection
    local function updateWeather()
        local weather = game:GetService("Lighting"):GetAttribute("MeadowWeather")
        local wind = windEmitter:FindFirstChild("MeadowWindAndLeaves")
        if wind then
            local target = weather == "Misty" and 0.07 or weather == "Cloudy" and 0.12 or 0.10
            TweenService:Create(wind, TweenInfo.new(8, Enum.EasingStyle.Sine), {Volume = target}):Play()
        end
    end
    updateWeather()
    weatherConnection = game:GetService("Lighting"):GetAttributeChangedSignal("MeadowWeather"):Connect(updateWeather)
end

function MeadowPresentationService:Start()
    if started then return end
    started = true

    task.spawn(function()
        local map = findGeneratedMap()
        if not map then
            warn("[MeadowPresentation] Generated Enchanted Meadow not found; presentation setup skipped.")
            return
        end

        animateWindmill(map)
        animateFoliage(map)
        animateWater(map)
        startAmbientAudio(map)
        print("[MeadowPresentation] Windmill, foliage, water shimmer, and ambient audio started.")
    end)
end

return MeadowPresentationService
