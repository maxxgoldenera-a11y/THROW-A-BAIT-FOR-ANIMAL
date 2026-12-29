-- Animal mutations are independent of species rarity and size.
-- Weights and income multipliers are provisional balancing values.
local MutationDatabase = {
    Normal = {DisplayName = "Normal", Weight = 900, IncomeMultiplier = 1.0},
    Golden = {DisplayName = "Golden", Weight = 60, IncomeMultiplier = 1.5},
    Crystal = {DisplayName = "Crystal", Weight = 25, IncomeMultiplier = 2.0},
    Shadow = {DisplayName = "Shadow", Weight = 10, IncomeMultiplier = 2.5},
    Radiant = {DisplayName = "Radiant", Weight = 4, IncomeMultiplier = 3.0},
    Celestial = {DisplayName = "Celestial", Weight = 1, IncomeMultiplier = 4.0},
}

return MutationDatabase
