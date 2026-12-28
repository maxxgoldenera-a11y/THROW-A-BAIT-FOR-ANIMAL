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

-- Luck will be calculated by the server from measured throw distance
-- and equipped rod/bait modifiers. These values are tuning limits only.
GameConfig.Throwing = {
    MinimumDistance = 5,
    MaximumDistance = 500,
    DistanceLuckScale = 0.01,
    BaseThrowDistance = 20,
    DistancePerThrowPower = 3,
}

GameConfig.Collection = {\n    MaxAnimals = 250,\n}\n\nGameConfig.Training = {
    CooldownSeconds = 2,
    BaseEXPToNextPower = 25,
    EXPPerPower = 15,
}

return GameConfig