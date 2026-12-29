local GameConfig = {}

GameConfig.GameName = "THROW A BAIT FOR ANIMAL"
GameConfig.DataStoreName = "ThrowABait_PlayerData_v1"
GameConfig.DataVersion = 3

GameConfig.StartingArea = "GreenMeadow"
GameConfig.StartingCash = 250
GameConfig.StartingEXP = 0
GameConfig.StartingThrowPower = 1
GameConfig.StartingPlayerLevel = 1
GameConfig.StartingPlayerEXP = 0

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

GameConfig.Rarities = {
    Common = {Order = 1},
    Uncommon = {Order = 2},
    Rare = {Order = 3},
    Epic = {Order = 4},
    Legendary = {Order = 5},
    Mythical = {Order = 6},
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
