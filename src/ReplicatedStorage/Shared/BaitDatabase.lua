-- Universal attraction: every bait can attract every animal.
-- Bait modifies attraction and Luck; it never guarantees a rarity or species.
local BaitDatabase = {
    BasicBerry = {DisplayName = "Basic Berry", Tier = 1, Price = 0, AttractionPower = 1.00, LuckBonus = 0.00, AttractionRange = 1.00},
    SweetApple = {DisplayName = "Sweet Apple", Tier = 1, Price = 100, AttractionPower = 1.05, LuckBonus = 0.01, AttractionRange = 1.00},
    HoneyDrop = {DisplayName = "Honey Drop", Tier = 2, Price = 350, AttractionPower = 1.15, LuckBonus = 0.02, AttractionRange = 1.05},
    GoldenCorn = {DisplayName = "Golden Corn", Tier = 2, Price = 900, AttractionPower = 1.25, LuckBonus = 0.03, AttractionRange = 1.10},
    MysticMushroom = {DisplayName = "Mystic Mushroom", Tier = 3, Price = 2500, AttractionPower = 1.40, LuckBonus = 0.05, AttractionRange = 1.15},
    CrystalFruit = {DisplayName = "Crystal Fruit", Tier = 3, Price = 7000, AttractionPower = 1.60, LuckBonus = 0.07, AttractionRange = 1.20},
    StarTreat = {DisplayName = "Star Treat", Tier = 4, Price = 18000, AttractionPower = 1.85, LuckBonus = 0.10, AttractionRange = 1.25},
    CelestialBait = {DisplayName = "Celestial Bait", Tier = 5, Price = 50000, AttractionPower = 2.10, LuckBonus = 0.14, AttractionRange = 1.35},
}

return BaitDatabase