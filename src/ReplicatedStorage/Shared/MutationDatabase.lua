-- Animal mutations are independent of species rarity and size.
-- Weights and income multipliers are provisional balancing values.
local MutationDatabase = {
    Normal = {DisplayName = "Normal", Weight = 900, IncomeMultiplier = 1.0, Color = Color3.fromRGB(183, 243, 107)},
    Golden = {DisplayName = "Golden", Weight = 60, IncomeMultiplier = 1.5, Color = Color3.fromRGB(255, 205, 70)},
    Crystal = {DisplayName = "Crystal", Weight = 25, IncomeMultiplier = 2.0, Color = Color3.fromRGB(105, 220, 255)},
    Shadow = {DisplayName = "Shadow", Weight = 10, IncomeMultiplier = 2.5, Color = Color3.fromRGB(145, 105, 190)},
    Radiant = {DisplayName = "Radiant", Weight = 4, IncomeMultiplier = 3.0, Color = Color3.fromRGB(255, 125, 180)},
    Celestial = {DisplayName = "Celestial", Weight = 1, IncomeMultiplier = 4.0, Color = Color3.fromRGB(255, 245, 190)},
}

return MutationDatabase
