-- Per-area wildlife runtime configuration.
-- Species are added only after the area's roster is authored and validated.
local AnimalHabitats = {
    Rabbit = "FlowerHills", Chicken = "FlowerHills", Squirrel = "FlowerHills",
    Hedgehog = "FlowerHills", Deer = "FlowerHills", VerdantStag = "FlowerHills",
    Duck = "MeadowEdge", Frog = "MeadowEdge", Owl = "MeadowEdge",
    Fox = "MeadowEdge", Bear = "MeadowEdge", SpiritWolf = "MeadowEdge",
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
        -- Keep disabled until its approved species roster and habitat layout exist.
        Enabled = false,
        SpawnZoneName = "MysticWoodlandSpawnZone",
        MaxAnimals = 8,
        Habitats = {
            AncientTreeGrove = {Side = -1},
            WhisperingRiver = {Side = 1},
            MoonlitWaterfall = {Side = 1},
            ForgottenRuins = {Side = -1},
            HiddenCave = {Side = 1},
            NaturalistResearchCamp = {Side = 1},
        },
        GetHabitat = function()
            return "General"
        end,
    },
}

return WildlifeAreaDatabase
