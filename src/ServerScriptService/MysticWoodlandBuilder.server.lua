-- Studio-only, non-destructive first-pass blockout for Mystic Woodland.
-- Positioned beside Enchanted Meadow so both Nature Realm areas form one landmass.
-- This is exploration geometry plus a dedicated wildlife spawn volume. The area remains non-playable until its throwing and encounter gameplay dependencies are implemented and validated.
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
if not RunService:IsStudio() then return end
if Workspace:FindFirstChild("MysticWoodland_Generated") then
    warn("[WoodlandBuilder] Generated map already exists; skipping to avoid duplicates.")
    return
end

local CENTER = Vector3.new(480, 0, 0)
local root = Instance.new("Folder")
root.Name = "MysticWoodland_Generated"
root.Parent = Workspace

-- Register spatial bounds, but keep gameplay disabled until its roster and
-- per-area gameplay dependencies are implemented and validated.
local areaRuntimeRoot = Workspace:FindFirstChild("AreaRuntime")
if not areaRuntimeRoot then
    areaRuntimeRoot = Instance.new("Folder")
    areaRuntimeRoot.Name = "AreaRuntime"
    areaRuntimeRoot.Parent = Workspace
end
local woodlandRuntime = areaRuntimeRoot:FindFirstChild("MysticWoodland")
if not woodlandRuntime then
    woodlandRuntime = Instance.new("Folder")
    woodlandRuntime.Name = "MysticWoodland"
    woodlandRuntime.Parent = areaRuntimeRoot
end
woodlandRuntime:SetAttribute("Playable", false)
if not woodlandRuntime:FindFirstChild("AreaSpawn") then
    local areaSpawn = Instance.new("Part")
    areaSpawn.Name = "AreaSpawn"
    areaSpawn.Size = Vector3.new(8, 1, 8)
    areaSpawn.CFrame = CFrame.new(CENTER + Vector3.new(0, 4, 0))
    areaSpawn.Anchored = true
    areaSpawn.Transparency = 1
    areaSpawn.CanCollide = false
    areaSpawn.CanTouch = false
    areaSpawn.CanQuery = false
    areaSpawn:SetAttribute("AreaId", "MysticWoodland")
    areaSpawn.Parent = woodlandRuntime
end
if not woodlandRuntime:FindFirstChild("AreaBounds") then
    local bounds = Instance.new("Part")
    bounds.Name = "AreaBounds"
    bounds.Size = Vector3.new(560, 80, 540)
    bounds.CFrame = CFrame.new(CENTER + Vector3.new(0, 20, 0))
    bounds.Anchored = true
    bounds.Transparency = 1
    bounds.CanCollide = false
    bounds.CanTouch = false
    bounds.CanQuery = false
    bounds:SetAttribute("AreaId", "MysticWoodland")
    bounds.Parent = woodlandRuntime
end

-- Dedicated wildlife volume for this area. The approved area-specific roster
-- is enabled by WildlifeAreaDatabase; this volume is not a throwing/landing zone.
local spawnZones = Workspace:FindFirstChild("AnimalSpawnZones")
if not spawnZones then
    spawnZones = Instance.new("Folder")
    spawnZones.Name = "AnimalSpawnZones"
    spawnZones.Parent = Workspace
end
if not spawnZones:FindFirstChild("MysticWoodlandSpawnZone") then
    local spawnZone = Instance.new("Part")
    spawnZone.Name = "MysticWoodlandSpawnZone"
    spawnZone.Size = Vector3.new(500, 1, 480)
    spawnZone.CFrame = CFrame.new(CENTER + Vector3.new(0, 0.5, 0))
    spawnZone.Anchored = true
    spawnZone.Transparency = 1
    spawnZone.CanCollide = false
    spawnZone.CanTouch = false
    spawnZone.CanQuery = false
    spawnZone:SetAttribute("AreaId", "MysticWoodland")
    spawnZone.Parent = spawnZones
end

local function part(parent, name, size, position, color, material, shape, transparency, collide)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = CFrame.new(position)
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
local grove = folder("AncientTreeGrove")
local river = folder("WhisperingRiver")
local waterfall = folder("MoonlitWaterfall")
local ruins = folder("ForgottenRuins")
local cave = folder("HiddenCave")
local camp = folder("NaturalistResearchCamp")
local paths = folder("WalkablePaths")
local nature = folder("ForestDecor")

local forest = Color3.fromRGB(54, 91, 75)
local moss = Color3.fromRGB(91, 133, 91)
local deepMoss = Color3.fromRGB(39, 73, 65)
local bark = Color3.fromRGB(77, 61, 55)
local stone = Color3.fromRGB(105, 119, 116)
local paleStone = Color3.fromRGB(157, 167, 151)
local waterColor = Color3.fromRGB(87, 163, 177)
local glow = Color3.fromRGB(132, 220, 190)
local soil = Color3.fromRGB(117, 100, 76)

-- The west edge overlaps the Enchanted Meadow landmass to keep Nature Realm connected.
part(ground, "ConnectedWoodlandLandmass", Vector3.new(560, 20, 540),
    CENTER + Vector3.new(0, -10, 0), forest, Enum.Material.Grass)
for i, item in ipairs({
    {Vector3.new(-185, 3, -155), Vector3.new(150, 25, 130)},
    {Vector3.new(170, 5, -170), Vector3.new(145, 32, 140)},
    {Vector3.new(-175, 4, 165), Vector3.new(155, 26, 135)},
    {Vector3.new(175, 3, 170), Vector3.new(155, 24, 145)},
}) do
    part(ground, "MossyRise"..i, item[2], CENTER + item[1], moss, Enum.Material.Grass, Enum.PartType.Ball)
end

-- Ancient Tree Grove: tall trunks and layered canopies form a recognizable skyline.
for i, offset in ipairs({
    Vector3.new(-165, 0, -90), Vector3.new(-95, 0, -155), Vector3.new(5, 0, -165),
    Vector3.new(115, 0, -130), Vector3.new(185, 0, -35), Vector3.new(-185, 0, 70),
    Vector3.new(-95, 0, 145), Vector3.new(35, 0, 155), Vector3.new(155, 0, 125),
}) do
    local x, z = CENTER.X + offset.X, offset.Z
    local height = 34 + math.random(0, 18)
    part(grove, "AncientTrunk", Vector3.new(7, height, 7),
        Vector3.new(x, height / 2, z), bark, Enum.Material.Wood, Enum.PartType.Cylinder)
    part(grove, "AncientCanopy", Vector3.new(35, 25, 35),
        Vector3.new(x, height + 7, z), deepMoss, Enum.Material.Grass, Enum.PartType.Ball)
    part(grove, "CanopyMoss", Vector3.new(23, 16, 23),
        Vector3.new(x + 5, height + 13, z - 3), moss, Enum.Material.Grass, Enum.PartType.Ball)
end

-- A shallow river visually links the woodland subzones; stepping stones preserve crossing.
part(river, "RiverNorth", Vector3.new(30, 2, 175),
    CENTER + Vector3.new(-25, 0.2, -145), waterColor, Enum.Material.Glass, Enum.PartType.Block, 0.22, false)
part(river, "RiverSouth", Vector3.new(30, 2, 175),
    CENTER + Vector3.new(-25, 0.2, 145), waterColor, Enum.Material.Glass, Enum.PartType.Block, 0.22, false)
for i = 1, 7 do
    part(river, "SteppingStone"..i, Vector3.new(11, 2, 10),
        CENTER + Vector3.new(-25 + (i % 2) * 5, 1.2, -32 + i * 10),
        paleStone, Enum.Material.Slate, Enum.PartType.Cylinder)
end

-- Moonlit Waterfall and pool.
part(waterfall, "WaterfallCliff", Vector3.new(105, 46, 24),
    CENTER + Vector3.new(170, 22, -175), stone, Enum.Material.Rock)
part(waterfall, "WaterfallSheet", Vector3.new(42, 37, 2),
    CENTER + Vector3.new(170, 24, -161), waterColor, Enum.Material.Glass, Enum.PartType.Block, 0.18, false)
part(waterfall, "MoonlitPool", Vector3.new(100, 2, 66),
    CENTER + Vector3.new(170, 0.2, -112), waterColor, Enum.Material.Glass, Enum.PartType.Ball, 0.2, false)

-- Forgotten Ruins: low walls and a broken arch, kept away from main walking paths.
local ruinBase = CENTER + Vector3.new(-165, 0, 170)
part(ruins, "RuinedFloor", Vector3.new(100, 2, 78), ruinBase + Vector3.new(0, 1, 0), paleStone, Enum.Material.Slate)
part(ruins, "ArchLeft", Vector3.new(9, 27, 9), ruinBase + Vector3.new(-28, 14, -22), stone, Enum.Material.Rock)
part(ruins, "ArchRight", Vector3.new(9, 27, 9), ruinBase + Vector3.new(28, 14, -22), stone, Enum.Material.Rock)
part(ruins, "ArchTop", Vector3.new(65, 8, 10), ruinBase + Vector3.new(0, 29, -22), paleStone, Enum.Material.Rock)
part(ruins, "BrokenWallA", Vector3.new(48, 12, 6), ruinBase + Vector3.new(-25, 6, 22), stone, Enum.Material.Rock)
part(ruins, "BrokenWallB", Vector3.new(26, 8, 6), ruinBase + Vector3.new(38, 4, 22), stone, Enum.Material.Rock)

-- Hidden Cave: dark entrance facade with a clearly readable open mouth.
local caveBase = CENTER + Vector3.new(190, 0, 155)
part(cave, "CaveRockLeft", Vector3.new(32, 32, 38), caveBase + Vector3.new(-24, 16, 0), stone, Enum.Material.Rock, Enum.PartType.Ball)
part(cave, "CaveRockRight", Vector3.new(32, 32, 38), caveBase + Vector3.new(24, 16, 0), stone, Enum.Material.Rock, Enum.PartType.Ball)
part(cave, "CaveLintel", Vector3.new(66, 12, 38), caveBase + Vector3.new(0, 31, 0), stone, Enum.Material.Rock)
part(cave, "CaveInteriorDarkness", Vector3.new(34, 28, 2), caveBase + Vector3.new(0, 14, -19),
    Color3.fromRGB(20, 27, 30), Enum.Material.SmoothPlastic, Enum.PartType.Block, 0, false)

-- Naturalist camp: small tents, supply crates and a research board.
local campBase = CENTER + Vector3.new(150, 0, 65)
part(camp, "CampGround", Vector3.new(94, 2, 70), campBase + Vector3.new(0, 1, 0), soil, Enum.Material.Ground)
for i, offset in ipairs({Vector3.new(-24, 0, -10), Vector3.new(24, 0, -10)}) do
    part(camp, "ResearchTent"..i, Vector3.new(25, 16, 22), campBase + offset + Vector3.new(0, 10, 0),
        Color3.fromRGB(174, 147, 103), Enum.Material.Fabric)
    part(camp, "TentRoof"..i, Vector3.new(29, 7, 26), campBase + offset + Vector3.new(0, 21, 0),
        Color3.fromRGB(92, 119, 95), Enum.Material.Fabric, Enum.PartType.Wedge)
end
part(camp, "ResearchBoard", Vector3.new(18, 12, 2), campBase + Vector3.new(0, 7, 27),
    paleStone, Enum.Material.WoodPlanks)
for i = 1, 4 do
    part(camp, "SupplyCrate"..i, Vector3.new(6, 5, 6),
        campBase + Vector3.new(-34 + i * 12, 3.5, 25), bark, Enum.Material.Wood)
end

-- Broad dirt paths connect all six named subzones without forcing cave/ruin entry.
for i, route in ipairs({
    {Vector3.new(-20, 2.5, 0), Vector3.new(16, 1, 390), 0},
    {Vector3.new(-100, 2.5, -100), Vector3.new(190, 1, 14), -25},
    {Vector3.new(95, 2.5, -120), Vector3.new(170, 1, 14), 15},
    {Vector3.new(-120, 2.5, 125), Vector3.new(170, 1, 14), 20},
    {Vector3.new(125, 2.5, 70), Vector3.new(150, 1, 14), -15},
}) do
    part(paths, "ForestPath"..i, route[2], CENTER + route[1], soil, Enum.Material.Ground)
end

-- Low-cost forest floor accents and bioluminescent mushrooms.
for i = 1, 28 do
    local x = math.random(-245, 245)
    local z = math.random(-235, 235)
    if math.abs(x + 25) > 35 then
        part(nature, "ForestStone"..i, Vector3.new(7, 4, 8),
            CENTER + Vector3.new(x, 2, z), stone, Enum.Material.Rock, Enum.PartType.Ball)
    end
end
for i = 1, 22 do
    local x = math.random(-220, 220)
    local z = math.random(-220, 220)
    local stem = part(nature, "GlowMushroomStem"..i, Vector3.new(1.2, 4, 1.2),
        CENTER + Vector3.new(x, 2, z), paleStone, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, 0, false)
    local cap = part(nature, "GlowMushroomCap"..i, Vector3.new(5, 2, 5),
        CENTER + Vector3.new(x, 5, z), glow, Enum.Material.Neon, Enum.PartType.Ball, 0.12, false)
    local light = Instance.new("PointLight")
    light.Color = glow
    light.Brightness = 0.35
    light.Range = 9
    light.Parent = cap
    local pulse = TweenService:Create(cap,
        TweenInfo.new(2 + (i % 4) * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Transparency = 0.42})
    pulse:Play()
end

-- Soft firefly lights provide atmosphere without a heavy particle system.
local fireflies = folder("FireflyLights")
for i = 1, 12 do
    local angle = math.rad(i * 30)
    local position = CENTER + Vector3.new(math.cos(angle) * 105, 8 + (i % 3) * 3, math.sin(angle) * 105)
    local mote = part(fireflies, "Firefly"..i, Vector3.new(0.7, 0.7, 0.7),
        position, glow, Enum.Material.Neon, Enum.PartType.Ball, 0.15, false)
    local light = Instance.new("PointLight")
    light.Color = glow
    light.Brightness = 0.25
    light.Range = 7
    light.Parent = mote
    TweenService:Create(mote,
        TweenInfo.new(2.4 + (i % 3) * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {Position = position + Vector3.new(0, 2, 0), Transparency = 0.5}):Play()
end

print("[WoodlandBuilder] Mystic Woodland exploration blockout created. Review routes, collisions, waterfall, cave readability and mobile performance in Studio.")
