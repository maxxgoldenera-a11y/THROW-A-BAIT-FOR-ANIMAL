-- Ten training equipment tiers. Access is gated by ThrowPower.
local TrainingDatabase = {
    WoodenBar = {DisplayName = "Wooden Training Bar", RequiredThrowPower = 1, EXPPerSession = 5},
    StoneBar = {DisplayName = "Stone Training Bar", RequiredThrowPower = 5, EXPPerSession = 8},
    IronBar = {DisplayName = "Iron Training Bar", RequiredThrowPower = 10, EXPPerSession = 12},
    SteelBar = {DisplayName = "Steel Training Bar", RequiredThrowPower = 18, EXPPerSession = 17},
    GoldBar = {DisplayName = "Golden Training Bar", RequiredThrowPower = 28, EXPPerSession = 23},
    EmeraldBar = {DisplayName = "Emerald Training Bar", RequiredThrowPower = 42, EXPPerSession = 31},
    CrystalBar = {DisplayName = "Crystal Training Bar", RequiredThrowPower = 60, EXPPerSession = 42},
    InfernoBar = {DisplayName = "Inferno Training Bar", RequiredThrowPower = 82, EXPPerSession = 56},
    CelestialBar = {DisplayName = "Celestial Training Bar", RequiredThrowPower = 110, EXPPerSession = 74},
    EternalBar = {DisplayName = "Eternal Training Bar", RequiredThrowPower = 150, EXPPerSession = 100},
}

return TrainingDatabase