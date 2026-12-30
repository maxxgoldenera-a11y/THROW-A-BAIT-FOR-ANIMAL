-- Canonical wildlife roster for implemented areas. Size is rolled separately from rarity.
local AnimalDatabase = {
    -- Enchanted Meadow: preserve the original starter roster and values.
    Rabbit = {DisplayName = "Meadow Rabbit", Rarity = "Common", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 15},
    Chicken = {DisplayName = "Meadow Chicken", Rarity = "Common", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 18},
    Duck = {DisplayName = "Goldenbill Duck", Rarity = "Common", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 20},
    Squirrel = {DisplayName = "Acorn Squirrel", Rarity = "Common", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 22},
    Hedgehog = {DisplayName = "Mossy Hedgehog", Rarity = "Uncommon", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 45},
    Frog = {DisplayName = "Dewdrop Frog", Rarity = "Uncommon", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 50},
    Fox = {DisplayName = "Copper Fox", Rarity = "Rare", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 110},
    Deer = {DisplayName = "Glimmer Deer", Rarity = "Rare", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 130},
    Owl = {DisplayName = "Moonfeather Owl", Rarity = "Epic", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 260},
    Bear = {DisplayName = "Bramble Bear", Rarity = "Epic", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 320},
    SpiritWolf = {DisplayName = "Meadow Spirit Wolf", Rarity = "Legendary", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 850},
    VerdantStag = {DisplayName = "Verdant Stag", Rarity = "Mythical", AreaId = "EnchantedMeadow", Area = "GreenMeadow", BaseValue = 2500},

    -- Mystic Woodland: ten ordinary species across five wildlife habitats.
    WoodlandMouse = {DisplayName = "Woodland Mouse", Rarity = "Common", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 24},
    ForestSongbird = {DisplayName = "Forest Songbird", Rarity = "Common", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 28},
    AcornChipmunk = {DisplayName = "Acorn Chipmunk", Rarity = "Common", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 32},
    RedPanda = {DisplayName = "Red Panda", Rarity = "Uncommon", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 65},
    RiverOtter = {DisplayName = "River Otter", Rarity = "Uncommon", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 72},
    ForestBadger = {DisplayName = "Forest Badger", Rarity = "Rare", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 145},
    RuinsRaccoon = {DisplayName = "Ruins Raccoon", Rarity = "Rare", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 165},
    MoonMoth = {DisplayName = "Moon Moth", Rarity = "Epic", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 310},
    ShadowLynx = {DisplayName = "Shadow Lynx", Rarity = "Epic", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 360},
    RuneboundWolf = {DisplayName = "Runebound Wolf", Rarity = "Legendary", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 920},

    -- Special entries are registered for collection/encounter integration.
    -- Secret has zero ordinary spawn weight and needs a future special encounter source.
    MoonveilStag = {DisplayName = "Moonveil Stag", Rarity = "Mythical", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 2800},
    HollowWisp = {DisplayName = "Hollow Wisp", Rarity = "Secret", AreaId = "MysticWoodland", Area = "MysticWoodland", BaseValue = 5000},
}

return AnimalDatabase