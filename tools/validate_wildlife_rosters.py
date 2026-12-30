#!/usr/bin/env python3
"""Static consistency checks for the implemented Mystic Woodland wildlife slice."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]

def read(path):
    return (ROOT / path).read_text(encoding="utf-8")

animal = read("src/ReplicatedStorage/Shared/AnimalDatabase.lua")
wildlife = read("src/ReplicatedStorage/Shared/WildlifeAreaDatabase.lua")
service = read("src/ServerScriptService/Services/WildAnimalService.lua")
config = read("src/ReplicatedStorage/Shared/GameConfig.lua")
area = read("src/ReplicatedStorage/Shared/AreaDatabase.lua")
builder = read("src/ServerScriptService/MysticWoodlandBuilder.server.lua")
encounter = read("src/ServerScriptService/Services/EncounterService.lua")

rows = re.findall(
    r'^\s*(\w+)\s*=\s*\{DisplayName\s*=\s*"([^"]+)",\s*Rarity\s*=\s*"([^"]+)",\s*AreaId\s*=\s*"([^"]+)"',
    animal, re.M
)
mystic = {animal_id: rarity for animal_id, _name, rarity, area_id in rows if area_id == "MysticWoodland"}
expected = {
    "WoodlandMouse": "Common", "ForestSongbird": "Common", "AcornChipmunk": "Common",
    "RedPanda": "Uncommon", "RiverOtter": "Uncommon",
    "ForestBadger": "Rare", "RuinsRaccoon": "Rare",
    "MoonMoth": "Epic", "ShadowLynx": "Epic", "RuneboundWolf": "Legendary",
    "MoonveilStag": "Mythical", "HollowWisp": "Secret",
}
assert mystic == expected, f"Mystic Woodland roster mismatch: {mystic}"
ordinary = {k: v for k, v in mystic.items() if v not in {"Mythical", "Secret"}}
assert len(ordinary) == 10, f"Expected 10 ordinary species, found {len(ordinary)}"
assert sum(v == "Mythical" for v in mystic.values()) == 1
assert sum(v == "Secret" for v in mystic.values()) == 1

habitat_block = wildlife.split("local AnimalHabitats = {", 1)[1].split("\n}", 1)[0]
habitats = dict(re.findall(r'(\w+)\s*=\s*"([^"]+)"', habitat_block))
for animal_id in mystic:
    assert animal_id in habitats, f"No habitat assigned to {animal_id}"

movement_block = service.split("local animalMovementProfiles = {", 1)[1].split("\n}", 1)[0]
colors_block = service.split("local animalColors = {", 1)[1].split("\n}", 1)[0]
all_animal_ids = {animal_id for animal_id, _name, _rarity, _area_id in rows}
for animal_id in all_animal_ids:
    assert re.search(rf'\b{re.escape(animal_id)}\s*=', movement_block), f"No movement profile for {animal_id}"
    assert re.search(rf'\b{re.escape(animal_id)}\s*=', colors_block), f"No model color for {animal_id}"

assert 'model.PrimaryPart = root' in service, "Generated wildlife models need a PrimaryPart"
assert 'model:SetAttribute("AreaId", candidate.Data.AreaId or candidate.Data.Area)' in service
assert 'if areaConfig.Enabled == true then' in service, "Per-area population loop must honor Enabled"
assert 'countZoneAnimals(folder, areaId) < maximum' in service, "Per-area population cap is missing"
assert 'if (data.AreaId or data.Area) == areaId then' in service, "Spawn candidates must be filtered by active area"
assert 'if (animal.AreaId or animal.Area) == areaId then' in read("src/ServerScriptService/Services/IdleFishingService.lua"), "Idle Fishing candidates must be filtered by active area"

assert "MysticWoodland = {" in wildlife
mystic_config = wildlife.split("MysticWoodland = {", 1)[1].split("\n    },", 1)[0]
assert "Enabled = true" in mystic_config
assert 'SpawnZoneName = "MysticWoodlandSpawnZone"' in mystic_config
assert "MaxAnimals = 8" in mystic_config
assert "NaturalistResearchCamp" not in habitats.values(), "Research camp must not be a spawn habitat"

# Verify that each habitat's configured rectangle actually covers its authored
# blockout landmark(s), rather than merely fitting inside the overall spawn zone.
habitat_bounds = {}
for habitat in {"AncientTreeGrove", "WhisperingRiver", "MoonlitWaterfall", "ForgottenRuins", "HiddenCave"}:
    match = re.search(rf'{habitat}\\s*=\\s*\\{{([^}}]+)\\}}', mystic_config)
    values = {k: float(v) for k, v in re.findall(r'(CenterX|CenterZ|HalfX|HalfZ)\\s*=\\s*(-?\\d+(?:\\.\\d+)?)', match.group(1))}
    habitat_bounds[habitat] = values

def contains(habitat, x, z):
    b = habitat_bounds[habitat]
    return abs(x - b["CenterX"]) <= b["HalfX"] and abs(z - b["CenterZ"]) <= b["HalfZ"]

grove_trees = [(-165, -90), (-95, -155), (5, -165), (115, -130), (185, -35),
               (-185, 70), (-95, 145), (35, 155), (155, 125)]
assert sum(contains("AncientTreeGrove", x, z) for x, z in grove_trees) >= 2, "Ancient Tree Grove bounds miss its authored tree cluster"
assert contains("WhisperingRiver", -25, -145) and contains("WhisperingRiver", -25, 145), "River habitat must cover both river segments"
assert contains("MoonlitWaterfall", 170, -175) and contains("MoonlitWaterfall", 170, -112), "Waterfall habitat must cover cliff and pool"
assert contains("ForgottenRuins", -165, 170), "Ruins habitat misses its authored landmark"
assert contains("HiddenCave", 190, 155), "Cave habitat misses its authored entrance"
assert not contains("MoonlitWaterfall", 150, 65), "Waterfall bounds must not overlap the research camp center"

for habitat in {"AncientTreeGrove", "WhisperingRiver", "MoonlitWaterfall", "ForgottenRuins", "HiddenCave"}:
    match = re.search(rf'{habitat}\s*=\s*\{{([^}}]+)\}}', mystic_config)
    assert match, f"Missing bounds for habitat {habitat}"
    values = {k: float(v) for k, v in re.findall(r'(CenterX|CenterZ|HalfX|HalfZ)\s*=\s*(-?\d+(?:\.\d+)?)', match.group(1))}
    assert set(values) == {"CenterX", "CenterZ", "HalfX", "HalfZ"}, f"Incomplete bounds for {habitat}"
    assert abs(values["CenterX"]) + values["HalfX"] <= 248, f"{habitat} X bounds exceed spawn volume"
    assert abs(values["CenterZ"]) + values["HalfZ"] <= 238, f"{habitat} Z bounds exceed spawn volume"

assert re.search(r'Secret\s*=\s*\{[^}]*SpawnWeight\s*=\s*0', config), "Secret must remain disabled in ordinary weighted spawns"
assert 'MysticWoodland = {' in area and 'RosterTarget = 10, MythicalTarget = 1, SecretTarget = 1' in area
assert 'SetAttribute("Playable", false)' in builder, "Mystic Woodland must remain non-playable pending full gameplay validation"
assert "areaId ~= GameConfig.StartingAreaId" not in encounter, "Encounter service must not hard-code the starting area"

print("Mystic Woodland wildlife static validation: PASS")
print("12 Mystic entries (10 ordinary + 1 Mythical + 1 Secret), all-roster movement/color coverage, habitat bounds, area isolation and gating checks passed.")

throwing_service = read("src/ServerScriptService/Services/ThrowingService.lua")
assert "getThrowingZone(root, areaContext.Id)" in throwing_service, "Throwing must resolve the active area's zone"
assert 'areaId == GameConfig.StartingAreaId and GameConfig.StartingArea or areaId' in throwing_service, "Legacy starter folder mapping is missing"
assert "if not areaContext.IsPlayable then" in throwing_service, "Throwing must retain the runtime playability gate"
assert "areaId ~= GameConfig.StartingAreaId" not in encounter, "Encounter service must not hard-code the starting area"
assert "not AreaService:IsPlayable(areaId)" in encounter, "Encounter must retain the server playability gate"
print("Multi-area throwing/encounter source guards: PASS")
