# Multi-Area Runtime Architecture — Phase 1

Status: central area registry and spatial lookup implemented. Full multi-area gameplay is not yet enabled.

## Goals

Provide one authoritative server-side definition of where an area exists, what metadata it uses, and whether its gameplay is enabled. This prevents individual gameplay services from independently guessing an area based on hard-coded starter-world names.

## Runtime contract

Generated or authored areas register under:

```
Workspace
└── AreaRuntime
    ├── EnchantedMeadow
    │   ├── AreaBounds (BasePart)
    │   └── Attributes: Playable = true
    └── MysticWoodland
        ├── AreaBounds (BasePart)
        └── Attributes: Playable = false
```

- Folder name must match an `AreaDatabase` key.
- `AreaBounds` is an invisible, anchored, non-collidable BasePart defining the spatial volume.
- The `Playable` attribute is an explicit server-side gate. Missing or false means gameplay is disabled.
- If bounds overlap, the resolver chooses the containing area's nearest bounds center; exact ties resolve to the lower configured area order.
- Area definitions without a runtime folder and valid bounds are not spatially registered.

## AreaService API

File: `src/ServerScriptService/Services/AreaService.lua`

- `GetDefinition(areaId)`: returns canonical metadata for a known area.
- `GetRuntime(areaId)`: returns definition, bounds, folder, and Playable state when registered.
- `IsPlayable(areaId)`: true only when runtime registration exists and Playable is explicitly true.
- `GetAreaAtPosition(Vector3)`: resolves the containing area using registered bounds.
- `GetAreaForPlayer(player)`: resolves the area containing the player's HumanoidRootPart.
- `GetRegisteredAreas()`: ordered status list for all configured areas.
- `Start()`: emits a registry summary after waiting briefly for Studio builders.

## Current registration

- Enchanted Meadow: registered, marked playable; current gameplay services still use their legacy GreenMeadow dependency names.
- Mystic Woodland: registered for spatial recognition, explicitly not playable.
- Other 18 areas: metadata exists, but no runtime bounds have been registered.

## Important non-goals in this phase

This phase does not yet migrate ThrowingService, EncounterService, WildAnimalService, or IdleFishingService to multi-area operation. It does not add area travel, unlocks, save-data location, per-area rosters, or per-area reward tables. Mystic Woodland must remain non-playable until those dependencies are implemented and tested. Existing starter gameplay is intentionally unchanged.

## Next dependencies

1. Add an explicit player area travel/unlock service with server-validated destinations.
2. Migrate throwing and encounter sessions to capture and validate a single area ID from server-side spatial context.
3. Give wildlife spawn/attraction/reservation services area-scoped folders and spawn caps.
4. Add per-area animal pools and rarity/economy validation.
5. Add per-area Idle Fishing spots and reward selection.
6. Persist safe player location and restore only to validated, playable destinations.
7. Add multi-area multiplayer, exploit, disconnect, and transition tests before enabling Mystic Woodland.
