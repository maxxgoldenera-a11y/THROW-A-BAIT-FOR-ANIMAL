local GameConfig = {}

GameConfig.GameName = "THROW A BAIT FOR ANIMAL"
GameConfig.DataStoreName = "ThrowABait_PlayerData_v1"
GameConfig.DataVersion = 1

GameConfig.StartingArea = "GreenMeadow"
GameConfig.StartingCash = 250
GameConfig.StartingEXP = 0
GameConfig.StartingThrowPower = 1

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

GameConfig.Training = {
    CooldownSeconds = 2,
    BaseEXPToNextPower = 25,
    EXPPerPower = 15,
}

return GameConfig
