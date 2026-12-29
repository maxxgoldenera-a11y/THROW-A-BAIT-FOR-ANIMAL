# Enchanted Meadow — World Build Specification

Status: approved direction translated into an implementation checklist. This document does not claim that the 3D map is already built.

## World identity

Enchanted Meadow is the first area of the Nature Realm and the main starter hub. Its atmosphere is welcoming, bright, cozy, and quietly magical. It should feel like a living fantasy landscape rather than a flat menu hub.

The Nature Realm is one connected landmass with natural routes, rivers, lakes, and smaller islands. Do not turn every subzone into an isolated portal destination.

## Required subzones

| Subzone | Purpose and approved identity |
|---|---|
| Village Center | Main arrival and social hub; clear navigation and starter guidance. |
| Meadow Lake | Calm open-water landmark and exploration space. |
| Whispering River | Flowing natural route that visually connects parts of the meadow. |
| Flower Hills | Open rolling terrain and colorful scenic exploration. |
| Old Windmill | Distinctive landmark for orientation and discovery. |
| Sanctuary District | Physical world presentation for the player's Sanctuary feature. |
| Training Grounds | Starter training location associated with Throw Power progression. |

These names are canonical. Exact dimensions, coordinates, path widths, building layouts, and decorative asset choices remain implementation details to validate in Studio.

## Spatial and navigation principles

- Keep the seven subzones within one readable, connected landscape.
- Use the Village Center as the clearest orientation point; the Great Meadow Tree is the major visual landmark.
- Let the lake and river form natural geographic structure, not arbitrary barriers.
- Make the Windmill and Flower Hills visible navigation landmarks from appropriate viewpoints.
- Provide walkable routes between subzones. Do not require a mount, paid item, or special movement ability to reach basic area content.
- Avoid long empty travel stretches; use vegetation, ambient wildlife, small points of interest, and environmental storytelling to make traversal feel alive.
- Keep gameplay platforms and landing surfaces clearly readable and physically separated from decorative scenery.

## Runtime gameplay dependencies

The current starter prototype still uses the legacy Workspace folder key GreenMeadow, while the canonical content ID is EnchantedMeadow.

Required instances:

- Workspace/AnimalSpawnZones/GreenMeadowSpawnZone — a BasePart at least 8×8 studs.
- Workspace/ThrowingZones/GreenMeadow/ThrowingPlatform — a BasePart where throwing is permitted.
- Workspace/ThrowingZones/GreenMeadow/LandingSurface — the BasePart that server raycasts must hit for a valid throw.
- Workspace/IdleFishingSpots/GreenMeadow/IdleFishingSpot — at least one explicitly named BasePart; decorative parts do not count.

The server's current throw and Idle Fishing services are still Green Meadow-only. This specification does not imply multi-area runtime routing.

## Living-world presentation

Use the approved “A Living Fantasy World” direction:
- Dynamic day/night lighting driven by EnvironmentService, with an 18-minute full cycle.
- Weather presets (Clear, Cloudy, Misty) that transition gradually every three minutes and preserve gameplay readability.
- Ambient wildlife supplied by WildAnimalService, with species-specific idle and wandering movement.
- Environmental animation: slowly rotating Old Windmill rotor, gentle canopy sway, and subtle water-surface shimmer.
- Spatial ambient audio: birdsong near the Great Meadow Tree, wind/leaves near the outer meadow, and flowing-water ambience near Whispering River.
- Weather gently adjusts wind ambience volume; sounds remain soft and secondary to gameplay.
- Clear mobile-friendly silhouettes and navigation landmarks.

Keep visual effects from covering important gameplay surfaces or making the map difficult to read.

## Build and acceptance checklist

- [ ] Connected landmass and seven subzones are present.
- [ ] Greybox decorative props, lantern lighting, and subtle tree-glimmer animation render correctly.
- [ ] Windmill rotor rotates around its hub without moving the tower or roof.
- [ ] Tree canopy sway remains subtle and does not detach or intersect other props.
- [ ] Water shimmer remains subtle and does not reduce surface readability.
- [ ] Birds, wind/leaves, and river ambience play at the intended spatial locations and volumes.
- [ ] Ambient audio permissions are valid for the published experience; no asset permission errors occur.
- [ ] River and lake surfaces are visually flat, correctly oriented, and do not obstruct routes.
- [ ] Village Center and Great Meadow Tree establish clear orientation.
- [ ] Lake and river read as connected natural geography.
- [ ] All subzones have walkable routes.
- [ ] ThrowingPlatform and LandingSurface are correctly named and tested.
- [ ] Spawn zone is correctly named, sized, and positioned.
- [ ] At least one explicit IdleFishingSpot is correctly named and placed.
- [ ] Wildlife spawn positions are safe and do not intersect terrain.
- [ ] Sanctuary has a physical presentation and does not block routes.
- [ ] Day/night, weather, ambient wildlife, environmental animation, and sound are tested on mobile and PC.
- [ ] No required interaction depends on a paid item or mount capability.
- [ ] Roblox Studio playtest evidence is recorded in docs/TEST_PLAN.md.

## Current limitation

EnvironmentService is started by Bootstrap and provides an 18-minute day/night cycle plus Clear/Cloudy/Misty weather transitions every three minutes. WildAnimalService supplies ambient wildlife with species-specific movement. These systems still require Roblox Studio visual and performance testing.

MeadowPresentationService is started by Bootstrap and adds windmill rotation, low-amplitude canopy sway, water shimmer, and three spatial ambience layers. The sound effects are Creator Store assets; Studio must confirm that the experience has permission to use them and that playback/looping is correct. No custom audio has been uploaded.

The repository also includes a Studio-only, non-destructive first-pass blockout generator at src/ServerScriptService/EnchantedMeadowBuilder.server.lua. On first Studio run it creates a connected landmass, rolling hills, lake/river basins, village blockout, Great Meadow Tree, Old Windmill, Flower Hills, Training Grounds, Sanctuary District, walkable paths, player spawn, and the legacy gameplay dependency parts. It skips if Workspace/EnchantedMeadow_Generated already exists and never edits existing Workspace content. The spawn zone is placed on dry Flower Hills terrain. This is greybox/blockout geometry, not final art; scale, water, path continuity, landmark composition, spawn safety, and mobile performance still require Studio review. WorldValidationService remains diagnostic only.

## Habitat-aware wildlife behavior

Wildlife now derives a lightweight ambient behavior context from its current position inside the starter spawn zone, the shared day/night clock, and the active weather preset. The starter spawn zone is divided into two simple wildlife regions: FlowerHills and MeadowEdge. Species are initially placed in their preferred half and their ambient wandering is clamped to that region, preventing them from drifting across the habitat boundary. This is a starter-area abstraction, not a claim that the full map has separate authored habitat volumes.

Each animal exposes `HabitatZone` and `ActivityState` attributes for diagnostics. Species groups receive different activity patterns across daylight, dawn/dusk, and night. Misty weather makes movement more cautious and slower; Cloudy weather slightly reduces movement speed. Habitat and environmental context adjust idle duration, wander radius, and walk speed only.

These modifiers are presentation-only. They do not alter spawn weights, rarity, animal eligibility, attraction radius, encounter selection, size, catch rewards, or progression. Attraction movement and reserved encounter behavior retain their existing server-authoritative flow. Full visual validation remains a Roblox Studio task.
