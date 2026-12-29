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
    Moonberry = {DisplayName = "Moonberry", Tier = 5, Price = 90000, AttractionPower = 2.25, LuckBonus = 0.16, AttractionRange = 1.40},
    AuroraPearl = {DisplayName = "Aurora Pearl", Tier = 5, Price = 150000, AttractionPower = 2.40, LuckBonus = 0.18, AttractionRange = 1.45},
    Dragonfruit = {DisplayName = "Dragonfruit", Tier = 6, Price = 250000, AttractionPower = 2.60, LuckBonus = 0.20, AttractionRange = 1.50},
    PhoenixNectar = {DisplayName = "Phoenix Nectar", Tier = 6, Price = 400000, AttractionPower = 2.80, LuckBonus = 0.22, AttractionRange = 1.55},
    StarfallCandy = {DisplayName = "Starfall Candy", Tier = 6, Price = 650000, AttractionPower = 3.00, LuckBonus = 0.24, AttractionRange = 1.60},
    EternalFeast = {DisplayName = "Eternal Feast", Tier = 7, Price = 1000000, AttractionPower = 3.25, LuckBonus = 0.27, AttractionRange = 1.70},
    InfinityNectar = {DisplayName = "Infinity Nectar", Tier = 7, Price = 1500000, AttractionPower = 3.50, LuckBonus = 0.30, AttractionRange = 1.80},
}

return BaitDatabase