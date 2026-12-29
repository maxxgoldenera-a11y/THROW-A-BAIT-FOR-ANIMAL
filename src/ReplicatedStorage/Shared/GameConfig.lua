local GameConfig = {}

GameConfig.GameName = "THROW A BAIT FOR ANIMAL"
GameConfig.DataStoreName = "ThrowABait_PlayerData_v1"
GameConfig.DataVersion = 4

GameConfig.StartingArea = "GreenMeadow" -- Legacy Workspace folder name.
GameConfig.StartingAreaId = "EnchantedMeadow" -- Canonical AreaDatabase / animal ID.
GameConfig.StartingCash = 250
GameConfig.StartingEXP = 0
GameConfig.StartingThrowPower = 1
GameConfig.StartingPlayerLevel = 1
GameConfig.StartingPlayerEXP = 0

GameConfig.Economy = {
    MaximumCash = 2000000000,
}

-- Player Level is separate from Throw Power training EXP.
GameConfig.PlayerProgression = {
    MaximumLevel = 100,
    BaseEXPToNextLevel = 15,
    EXPPerLevel = 2,
    EXPPerLevelSquared = 0.1,
    CatchEXP = {
        Common = 8,
        Uncommon = 12,
        Rare = 18,
        Epic = 28,
        Legendary = 45,
        Mythical = 70,
    },
}

-- Spawn weights are intentionally enabled only for the current Green Meadow
-- prototype pool. New/special tiers stay disabled until their area roster and
-- encounter rules are implemented and economy-tested.
GameConfig.Rarities = {
    Common = {Order = 1, SpawnWeight = 600, Color = Color3.fromRGB(190, 190, 190)},
    Uncommon = {Order = 2, SpawnWeight = 260, Color = Color3.fromRGB(100, 220, 120)},
    Unusual = {Order = 3, SpawnWeight = 0, Color = Color3.fromRGB(90, 205, 170)},
    Rare = {Order = 4, SpawnWeight = 105, Color = Color3.fromRGB(80, 160, 255)},
    Epic = {Order = 5, SpawnWeight = 28, Color = Color3.fromRGB(190, 100, 255)},
    Legendary = {Order = 6, SpawnWeight = 6, Color = Color3.fromRGB(255, 190, 70)},
    Mythical = {Order = 7, SpawnWeight = 1, Color = Color3.fromRGB(255, 100, 190)},
    Exotic = {Order = 8, SpawnWeight = 0, Color = Color3.fromRGB(255, 115, 65)},
    Secret = {Order = 9, SpawnWeight = 0, Color = Color3.fromRGB(45, 45, 65)},
    Apex = {Order = 10, SpawnWeight = 0, Color = Color3.fromRGB(255, 235, 145), SpecialEncounter = true},
}

GameConfig.Throwing = {
    MinimumDistance = 5,
    MaximumDistance = 500,
    DistanceLuckScale = 0.01,
    BaseThrowDistance = 20,
    DistancePerThrowPower = 3,
}

GameConfig.Wildlife = {
    FolderName = "WildAnimals",
    SpawnZonesFolderName = "AnimalSpawnZones",
    SpawnZoneName = "GreenMeadowSpawnZone",
    MaxAnimalsPerZone = 8,
    SpawnCheckInterval = 5,
    WanderIntervalMin = 3,
    WanderIntervalMax = 7,
    WanderRadius = 12,
    SpawnHeight = 0.95,
}

GameConfig.Collection = {
    MaxAnimals = 250,
}

-- Conservative prototype values; validate against the full launch economy.
GameConfig.Sanctuary = {
    MaximumPlacedAnimals = 5,
    IncomeRatePerHour = 0.015,
    OfflineCapHours = 6,
}

GameConfig.IdleFishing = {
    CycleSeconds = 90,
    MaximumCyclesPerSession = 10,
    MaximumDistanceFromSpot = 14,
    CashRewardRate = 0.08,
    EXPRewardRate = 0.25,
    EligibleRarityWeights = {Common = 600, Uncommon = 260, Rare = 105},
}

GameConfig.Training = {
    CooldownSeconds = 2,
    BaseEXPToNextPower = 25,
    EXPPerPower = 15,
}

return GameConfig
