-- Per-area wildlife runtime configuration and habitat-local spawn bounds.
local AnimalHabitats = {
    Rabbit = "FlowerHills", Chicken = "FlowerHills", Squirrel = "FlowerHills",
    Hedgehog = "FlowerHills", Deer = "FlowerHills", VerdantStag = "FlowerHills",
    Duck = "MeadowEdge", Frog = "MeadowEdge", Owl = "MeadowEdge",
    Fox = "MeadowEdge", Bear = "MeadowEdge", SpiritWolf = "MeadowEdge",

    WoodlandMouse = "ForgottenRuins",
    ForestSongbird = "AncientTreeGrove",
    AcornChipmunk = "AncientTreeGrove",
    RedPanda = "AncientTreeGrove",
    RiverOtter = "WhisperingRiver",
    ForestBadger = "HiddenCave",
    RuinsRaccoon = "ForgottenRuins",
    MoonMoth = "MoonlitWaterfall",
    ShadowLynx = "AncientTreeGrove",
    RuneboundWolf = "HiddenCave",
    MoonveilStag = "AncientTreeGrove",
    HollowWisp = "ForgottenRuins",
}

local WildlifeAreaDatabase = {
    EnchantedMeadow = {
        Enabled = true,
        SpawnZoneName = "GreenMeadowSpawnZone",
        MaxAnimals = 8,
        Habitats = {
            FlowerHills = {Side = -1},
            MeadowEdge = {Side = 1},
        },
        GetHabitat = function(animalId)
            return AnimalHabitats[animalId] or "MeadowEdge"
        end,
    },
    MysticWoodland = {
        Enabled = true,
        SpawnZoneName = "MysticWoodlandSpawnZone",
        MaxAnimals = 8,
        -- Bounds are local X/Z offsets from the dedicated spawn-zone center.
        -- They follow the six blockout subzones; the research camp is not a spawn habitat.
        Habitats = {
            AncientTreeGrove = {CenterX = -135, CenterZ = -105, HalfX = 75, HalfZ = 85},
            WhisperingRiver = {CenterX = -25, CenterZ = 0, HalfX = 18, HalfZ = 220},
            MoonlitWaterfall = {CenterX = 170, CenterZ = -175, HalfX = 48, HalfZ = 42},
            ForgottenRuins = {CenterX = -165, CenterZ = 170, HalfX = 48, HalfZ = 36},
            HiddenCave = {CenterX = 190, CenterZ = 155, HalfX = 42, HalfZ = 42},
        },
        GetHabitat = function(animalId)
            return AnimalHabitats[animalId] or "AncientTreeGrove"
        end,
    },
}

return WildlifeAreaDatabase