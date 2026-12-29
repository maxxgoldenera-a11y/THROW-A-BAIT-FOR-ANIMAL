-- Canonical launch-world structure.
-- This module defines approved world metadata only; it does not imply that
-- geometry, spawn zones, routes, NPCs, or animal rosters are implemented.
local AreaDatabase = {
    EnchantedMeadow = {
        Order = 1, DisplayName = "Enchanted Meadow", Realm = "NatureRealm",
        RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1,
        Connections = {"MysticWoodland", "SolarSavanna"},
        Subzones = {"Village Center", "Meadow Lake", "Whispering River", "Flower Hills", "Old Windmill", "Sanctuary District", "Training Grounds"},
    },
    MysticWoodland = {
        Order = 2, DisplayName = "Mystic Woodland", Realm = "NatureRealm",
        RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1,
        Connections = {"EnchantedMeadow", "CrystalDunes", "LuminousJungle"},
        Subzones = {"Ancient Tree Grove", "Whispering River", "Moonlit Waterfall", "Forgotten Ruins", "Hidden Cave", "Naturalist Research Camp"},
    },
    SolarSavanna = {
        Order = 3, DisplayName = "Solar Savanna", Realm = "NatureRealm",
        RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1,
        Connections = {"EnchantedMeadow", "CrystalDunes"},
        Subzones = {"Golden Plains", "Sunstone Oasis", "Ancient Rock Formation", "Wind Canyon", "Savannah River", "Merchant Camp"},
    },
    CrystalDunes = {
        Order = 4, DisplayName = "Crystal Dunes", Realm = "NatureRealm",
        RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1,
        Connections = {"MysticWoodland", "SolarSavanna", "LuminousJungle"},
        Subzones = {"Shimmering Dunes", "Crystal Canyon", "Buried Temple", "Glassstone Cave", "Mirage Oasis", "Ancient Observatory"},
    },
    LuminousJungle = {
        Order = 5, DisplayName = "Luminous Jungle", Realm = "NatureRealm",
        RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1,
        Connections = {"MysticWoodland", "CrystalDunes", "ElementalGateway"},
        Subzones = {"Emerald Canopy", "Luminous River", "Giant Root Valley", "Hidden Lagoon", "Overgrown Temple", "Jungle Research Station"},
    },

    AbyssalKingdom = {Order = 6, DisplayName = "Abyssal Kingdom", Realm = "ElementalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    FrostfallRealm = {Order = 7, DisplayName = "Frostfall Realm", Realm = "ElementalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    InfernoValley = {Order = 8, DisplayName = "Inferno Valley", Realm = "ElementalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    ThunderIsles = {Order = 9, DisplayName = "Thunder Isles", Realm = "ElementalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    AncientWilds = {Order = 10, DisplayName = "Ancient Wilds", Realm = "ElementalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},

    ShadowveilForest = {Order = 11, DisplayName = "Shadowveil Forest", Realm = "MysticalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    MushroomKingdom = {Order = 12, DisplayName = "Mushroom Kingdom", Realm = "MysticalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    PrismaticCaverns = {Order = 13, DisplayName = "Prismatic Caverns", Realm = "MysticalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    WhisperingSwamp = {Order = 14, DisplayName = "Whispering Swamp", Realm = "MysticalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    MoonlightValley = {Order = 15, DisplayName = "Moonlight Valley", Realm = "MysticalRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},

    CelestialParadise = {Order = 16, DisplayName = "Celestial Paradise", Realm = "DivineRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    DragonspireKingdom = {Order = 17, DisplayName = "Dragonspire Kingdom", Realm = "DivineRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    AstralDimension = {Order = 18, DisplayName = "Astral Dimension", Realm = "DivineRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    DivineGardens = {Order = 19, DisplayName = "Divine Gardens", Realm = "DivineRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
    EternalHorizon = {Order = 20, DisplayName = "Eternal Horizon", Realm = "DivineRealm", RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1},
}

AreaDatabase.Realms = {
    NatureRealm = {Order = 1, DisplayName = "Nature Realm", FirstArea = 1, LastArea = 5},
    ElementalRealm = {Order = 2, DisplayName = "Elemental Realm", FirstArea = 6, LastArea = 10},
    MysticalRealm = {Order = 3, DisplayName = "Mystical Realm", FirstArea = 11, LastArea = 15},
    DivineRealm = {Order = 4, DisplayName = "Divine Realm", FirstArea = 16, LastArea = 20},
}

AreaDatabase.SpecialRoster = {
    BaseSpeciesTarget = 200,
    ApexSpeciesTarget = 10,
    ApexUsesNormalAreaRosterSlot = false,
}

return AreaDatabase
