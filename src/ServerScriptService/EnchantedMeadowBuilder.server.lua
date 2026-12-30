-- Studio-only, non-destructive first-pass blockout for Enchanted Meadow.
-- It creates a single generated folder and never edits existing Workspace content.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
if not RunService:IsStudio() then return end
if Workspace:FindFirstChild("EnchantedMeadow_Generated") then
    warn("[MeadowBuilder] Generated map already exists; skipping to avoid duplicates.")
    return
end

local root = Instance.new("Folder")
root.Name = "EnchantedMeadow_Generated"
root.Parent = Workspace

-- Register this area's spatial bounds for the central AreaService.
local areaRuntimeRoot = Workspace:FindFirstChild("AreaRuntime")
if not areaRuntimeRoot then
    areaRuntimeRoot = Instance.new("Folder")
    areaRuntimeRoot.Name = "AreaRuntime"
    areaRuntimeRoot.Parent = Workspace
end
local meadowRuntime = areaRuntimeRoot:FindFirstChild("EnchantedMeadow")
if not meadowRuntime then
    meadowRuntime = Instance.new("Folder")
    meadowRuntime.Name = "EnchantedMeadow"
    meadowRuntime.Parent = areaRuntimeRoot
end
meadowRuntime:SetAttribute("Playable", true)
if not meadowRuntime:FindFirstChild("AreaSpawn") then
    local areaSpawn = Instance.new("Part")
    areaSpawn.Name = "AreaSpawn"
    areaSpawn.Size = Vector3.new(8, 1, 8)
    areaSpawn.CFrame = CFrame.new(0, 4, 25)
    areaSpawn.Anchored = true
    areaSpawn.Transparency = 1
    areaSpawn.CanCollide = false
    areaSpawn.CanTouch = false
    areaSpawn.CanQuery = false
    areaSpawn:SetAttribute("AreaId", "EnchantedMeadow")
    areaSpawn.Parent = meadowRuntime
end
if not meadowRuntime:FindFirstChild("AreaBounds") then
    local bounds = Instance.new("Part")
    bounds.Name = "AreaBounds"
    bounds.Size = Vector3.new(520, 80, 520)
    bounds.CFrame = CFrame.new(0, 20, 0)
    bounds.Anchored = true
    bounds.Transparency = 1
    bounds.CanCollide = false
    bounds.CanTouch = false
    bounds.CanQuery = false
    bounds:SetAttribute("AreaId", "EnchantedMeadow")
    bounds.Parent = meadowRuntime
end

local function part(parent, name, size, cf, color, material, shape, transparency, collide)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Anchored = true
    p.Color = color
    p.Material = material or Enum.Material.Grass
    p.Shape = shape or Enum.PartType.Block
    p.Transparency = transparency or 0
    p.CanCollide = collide ~= false
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    return p
end

local function folder(name)
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = root
    return f
end

local ground = folder("TerrainBlockout")
local landmarks = folder("Landmarks")
local village = folder("VillageCenter")
local paths = folder("WalkablePaths")
local water = folder("WaterFeatures")
local interactives = folder("GameplayDependencies")
local green = Color3.fromRGB(111, 164, 91)
local lightGreen = Color3.fromRGB(151, 190, 105)
local darkGreen = Color3.fromRGB(73, 125, 74)
local wood = Color3.fromRGB(119, 79, 49)
local cream = Color3.fromRGB(241, 222, 174)
local stone = Color3.fromRGB(133, 139, 126)
local blue = Color3.fromRGB(80, 166, 205)

-- Connected starter landmass and rolling meadow.
part(ground, "MainLandmass", Vector3.new(520, 18, 520), CFrame.new(0, -9, 0), green, Enum.Material.Grass)
for i, hill in ipairs({
    {Vector3.new(-165, 5, -130), Vector3.new(120, 24, 105)},
    {Vector3.new(165, 4, -145), Vector3.new(115, 22, 120)},
    {Vector3.new(-175, 3, 150), Vector3.new(130, 20, 115)},
    {Vector3.new(165, 5, 155), Vector3.new(125, 26, 110)},
    {Vector3.new(0, 1, 205), Vector3.new(175, 14, 70)},
}) do
    part(ground, "RollingHill"..i, hill[2], CFrame.new(hill[1]), lightGreen, Enum.Material.Grass, Enum.PartType.Ball)
end

-- Central lake and a connected river channel represented by shallow water basins.
part(water, "MeadowLake", Vector3.new(104, 2, 82), CFrame.new(0, 0.2, -95), blue, Enum.Material.Glass, Enum.PartType.Ball, 0.18, false)
part(water, "WhisperingRiver_North", Vector3.new(26, 2, 118), CFrame.new(62, 0.15, -15) * CFrame.Angles(0, math.rad(90), 0), blue, Enum.Material.Glass, Enum.PartType.Block, 0.2, false)
part(water, "WhisperingRiver_South", Vector3.new(26, 2, 128), CFrame.new(75, 0.15, 105) * CFrame.Angles(0, math.rad(90), 0), blue, Enum.Material.Glass, Enum.PartType.Block, 0.2, false)
-- Simple bridge across the river route.
part(paths, "RiverBridge", Vector3.new(48, 2, 18), CFrame.new(70, 3, 38), wood, Enum.Material.WoodPlanks)

-- Village Center: central plaza, simple houses, and Great Meadow Tree landmark.
part(village, "VillagePlaza", Vector3.new(92, 2, 76), CFrame.new(0, 2, 25), cream, Enum.Material.Cobblestone)
for i, pos in ipairs({Vector3.new(-36, 0, 0), Vector3.new(38, 0, 4), Vector3.new(-35, 0, 54), Vector3.new(37, 0, 55)}) do
    local house = Instance.new("Model")
    house.Name = "VillageHouse"..i
    house.Parent = village
    part(house, "Walls", Vector3.new(24, 17, 20), CFrame.new(pos + Vector3.new(0, 10, 0)), cream, Enum.Material.WoodPlanks)
    part(house, "Roof", Vector3.new(28, 5, 24), CFrame.new(pos + Vector3.new(0, 21, 0)), wood, Enum.Material.Wood)
end
part(landmarks, "GreatMeadowTree_Trunk", Vector3.new(35, 12, 12), CFrame.new(0, 20, 80) * CFrame.Angles(0, 0, math.rad(90)), wood, Enum.Material.Wood, Enum.PartType.Cylinder)
for i, offset in ipairs({Vector3.new(0, 48, 80), Vector3.new(-12, 42, 78), Vector3.new(12, 42, 82), Vector3.new(0, 42, 94)}) do
    part(landmarks, "GreatMeadowTree_Canopy"..i, Vector3.new(34, 30, 34), CFrame.new(offset), darkGreen, Enum.Material.Grass, Enum.PartType.Ball)
end

-- Old Windmill landmark, intentionally simple blockout geometry.
local windmill = Instance.new("Model")
windmill.Name = "OldWindmill"
windmill.Parent = landmarks
part(windmill, "Tower", Vector3.new(18, 38, 18), CFrame.new(-150, 20, -25), cream, Enum.Material.WoodPlanks)
part(windmill, "Roof", Vector3.new(24, 10, 24), CFrame.new(-150, 44, -25), wood, Enum.Material.Wood, Enum.PartType.Ball)
local rotor = Instance.new("Model")
rotor.Name = "WindmillRotor"
rotor.Parent = windmill
local hub = part(rotor, "Hub", Vector3.new(7, 7, 7), CFrame.new(-150, 33, -14), wood, Enum.Material.Wood, Enum.PartType.Ball)
rotor.PrimaryPart = hub
for i = 1, 4 do
    part(rotor, "Blade"..i, Vector3.new(5, 34, 2), CFrame.new(-150, 33, -10) * CFrame.Angles(0, 0, math.rad((i-1)*90)), cream, Enum.Material.Wood)
end

-- Flower Hills: scattered stylized flower stems and petals.
local flowers = folder("FlowerHills")
for i = 1, 34 do
    local x = math.random(-205, -115)
    local z = math.random(65, 190)
    part(flowers, "FlowerStem"..i, Vector3.new(5, 0.7, 0.7), CFrame.new(x, 3, z) * CFrame.Angles(0, 0, math.rad(90)), darkGreen, Enum.Material.Grass, Enum.PartType.Cylinder, 0, false)
    part(flowers, "FlowerBloom"..i, Vector3.new(4, 2, 4), CFrame.new(x, 6, z), Color3.fromRGB(235, math.random(130,220), math.random(160,230)), Enum.Material.Neon, Enum.PartType.Ball, 0, false)
end

-- Training Grounds and Sanctuary District are clearly separated starter spaces.
local training = folder("TrainingGrounds")
part(training, "TrainingPad", Vector3.new(58, 2, 48), CFrame.new(155, 2, 20), stone, Enum.Material.Slate)
for i = 1, 3 do
    part(training, "PracticePost"..i, Vector3.new(5, 12 + i*3, 5), CFrame.new(135 + i*18, 9 + i*1.5, 20), wood, Enum.Material.Wood)
end
local sanctuary = folder("SanctuaryDistrict")
part(sanctuary, "SanctuaryCourtyard", Vector3.new(72, 2, 62), CFrame.new(155, 2, 125), cream, Enum.Material.Cobblestone)
part(sanctuary, "SanctuaryHall", Vector3.new(36, 22, 28), CFrame.new(155, 13, 125), Color3.fromRGB(207, 218, 190), Enum.Material.SmoothPlastic)
part(sanctuary, "SanctuaryRoof", Vector3.new(42, 7, 34), CFrame.new(155, 27, 125), darkGreen, Enum.Material.Wood)

-- Readable walkable paths connect the major subzones.
for i, route in ipairs({
    {Vector3.new(0, 3, 25), Vector3.new(18, 1, 130), 0},
    {Vector3.new(-80, 2.5, 15), Vector3.new(130, 1, 14), -12},
    {Vector3.new(80, 2.5, 25), Vector3.new(130, 1, 14), 8},
    {Vector3.new(0, 2.5, -45), Vector3.new(14, 1, 105), 0},
    {Vector3.new(-115, 2.5, 105), Vector3.new(115, 1, 14), -18},
}) do
    part(paths, "PathSegment"..i, route[2], CFrame.new(route[1]) * CFrame.Angles(0, math.rad(route[3]), 0), cream, Enum.Material.Ground)
end

-- Gameplay dependency folders keep legacy GreenMeadow names until services are migrated.
local spawnRoot = Instance.new("Folder")
spawnRoot.Name = "AnimalSpawnZones"
spawnRoot.Parent = Workspace
local spawnZone = part(spawnRoot, "GreenMeadowSpawnZone", Vector3.new(150, 2, 150), CFrame.new(-120, 2, 110), green, Enum.Material.Grass, Enum.PartType.Block, 1, false)
local throwRoot = Instance.new("Folder")
throwRoot.Name = "ThrowingZones"
throwRoot.Parent = Workspace
local throwArea = Instance.new("Folder")
throwArea.Name = "GreenMeadow"
throwArea.Parent = throwRoot
part(throwArea, "ThrowingPlatform", Vector3.new(32, 2, 28), CFrame.new(0, 3, 155), stone, Enum.Material.Slate)
part(throwArea, "LandingSurface", Vector3.new(120, 2, 100), CFrame.new(0, 0, 225), green, Enum.Material.Grass)
local idleRoot = Instance.new("Folder")
idleRoot.Name = "IdleFishingSpots"
idleRoot.Parent = Workspace
local idleArea = Instance.new("Folder")
idleArea.Name = "GreenMeadow"
idleArea.Parent = idleRoot
part(idleArea, "IdleFishingSpot", Vector3.new(8, 1, 8), CFrame.new(35, 2, -55), cream, Enum.Material.WoodPlanks)

-- Decorative pass: clustered trees, shrubs, stones, benches, and warm path lights.
local nature = folder("NatureDecor")
for i, tree in ipairs({
    {Vector3.new(-225, 0, -185), 1.0}, {Vector3.new(220, 0, -195), 1.1},
    {Vector3.new(-225, 0, 15), 0.85}, {Vector3.new(225, 0, 25), 1.0},
    {Vector3.new(-220, 0, 205), 1.15}, {Vector3.new(220, 0, 205), 0.9},
    {Vector3.new(-95, 0, -205), 0.8}, {Vector3.new(115, 0, -210), 0.9},
}) do
    local scale = tree[2]
    local x, z = tree[1].X, tree[1].Z
    part(nature, "MeadowTreeTrunk"..i, Vector3.new(19, 5, 5) * scale, CFrame.new(x, 9.5 * scale, z) * CFrame.Angles(0, 0, math.rad(90)), wood, Enum.Material.Wood, Enum.PartType.Cylinder)
    part(nature, "MeadowTreeCanopy"..i, Vector3.new(22, 19, 22) * scale, CFrame.new(x, 23 * scale, z), darkGreen, Enum.Material.Grass, Enum.PartType.Ball)
    part(nature, "MeadowTreeCanopyLight"..i, Vector3.new(13, 12, 13) * scale, CFrame.new(x + 4 * scale, 27 * scale, z - 3 * scale), lightGreen, Enum.Material.Grass, Enum.PartType.Ball)
end
for i = 1, 22 do
    local x = math.random(-235, 235)
    local z = math.random(-225, 225)
    if math.abs(x) > 105 and not (z > 0 and z < 65 and math.abs(x) < 190) then
        part(nature, "MeadowShrub"..i, Vector3.new(7, 4, 7), CFrame.new(x, 2, z), i % 2 == 0 and darkGreen or lightGreen, Enum.Material.Grass, Enum.PartType.Ball, 0, false)
    end
end
for i, pos in ipairs({
    Vector3.new(-60, 2, -30), Vector3.new(105, 2, -95), Vector3.new(-105, 2, 65),
    Vector3.new(105, 2, 90), Vector3.new(-35, 2, 175), Vector3.new(190, 2, -75),
}) do
    part(nature, "MeadowStone"..i, Vector3.new(9, 5, 7), CFrame.new(pos), stone, Enum.Material.Slate, Enum.PartType.Ball)
end

local villageProps = folder("VillageProps")
for i, pos in ipairs({Vector3.new(-22, 3, -10), Vector3.new(22, 3, -10), Vector3.new(-22, 3, 59), Vector3.new(22, 3, 59)}) do
    part(villageProps, "MarketStallPostA"..i, Vector3.new(1.2, 8, 1.2), CFrame.new(pos + Vector3.new(-4, 4, 0)), wood, Enum.Material.Wood)
    part(villageProps, "MarketStallPostB"..i, Vector3.new(1.2, 8, 1.2), CFrame.new(pos + Vector3.new(4, 4, 0)), wood, Enum.Material.Wood)
    part(villageProps, "MarketStallCanopy"..i, Vector3.new(11, 1.2, 8), CFrame.new(pos + Vector3.new(0, 8.5, 0)), i % 2 == 0 and Color3.fromRGB(180, 100, 76) or Color3.fromRGB(224, 190, 112), Enum.Material.Fabric)
end

local lights = folder("PathLanterns")
for i, pos in ipairs({
    Vector3.new(-12, 0, -35), Vector3.new(-12, 0, 5), Vector3.new(-12, 0, 65),
    Vector3.new(12, 0, -35), Vector3.new(12, 0, 5), Vector3.new(12, 0, 65),
    Vector3.new(-80, 0, 18), Vector3.new(80, 0, 18),
}) do
    part(lights, "LanternPost"..i, Vector3.new(1.2, 9, 1.2), CFrame.new(pos + Vector3.new(0, 4.5, 0)), wood, Enum.Material.Wood)
    local lamp = part(lights, "LanternGlow"..i, Vector3.new(2.2, 2.2, 2.2), CFrame.new(pos + Vector3.new(0, 9.2, 0)), Color3.fromRGB(255, 218, 139), Enum.Material.Neon, Enum.PartType.Ball, 0, false)
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(255, 210, 140)
    light.Brightness = 0.7
    light.Range = 15
    light.Parent = lamp
end

local seating = folder("RestingSpots")
for i, pos in ipairs({Vector3.new(-48, 2, -48), Vector3.new(100, 2, -48), Vector3.new(-110, 2, 140), Vector3.new(105, 2, 145)}) do
    part(seating, "BenchSeat"..i, Vector3.new(12, 1.2, 3), CFrame.new(pos), wood, Enum.Material.WoodPlanks)
    part(seating, "BenchBack"..i, Vector3.new(12, 4, 1), CFrame.new(pos + Vector3.new(0, 2.2, 1)), wood, Enum.Material.WoodPlanks)
end

-- Small magical accents around the Great Meadow Tree; static and low-cost.
local magic = folder("TreeGlimmers")
for i = 1, 10 do
    local angle = math.rad(i * 36)
    local pos = Vector3.new(math.cos(angle) * 13, 16 + (i % 3) * 5, 80 + math.sin(angle) * 13)
    local mote = part(magic, "Glimmer"..i, Vector3.new(0.8, 0.8, 0.8), CFrame.new(pos), Color3.fromRGB(190, 255, 160), Enum.Material.Neon, Enum.PartType.Ball, 0.12, false)
    local glow = Instance.new("PointLight")
    glow.Color = Color3.fromRGB(170, 255, 145)
    glow.Brightness = 0.35
    glow.Range = 7
    glow.Parent = mote
    local drift = TweenService:Create(
        mote,
        TweenInfo.new(2.5 + (i % 4) * 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Position = mote.Position + Vector3.new(0, 1.8, 0), Transparency = 0.4}
    )
    drift:Play()
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "MeadowPlayerSpawn"
spawn.Size = Vector3.new(10, 1, 10)
spawn.CFrame = CFrame.new(0, 4, 25)
spawn.Anchored = true
spawn.Neutral = true
spawn.Parent = root

print("[MeadowBuilder] Enchanted Meadow greybox and decorative pass created. Review scale, water, paths, collisions, and gameplay zones in Studio before acceptance.")
