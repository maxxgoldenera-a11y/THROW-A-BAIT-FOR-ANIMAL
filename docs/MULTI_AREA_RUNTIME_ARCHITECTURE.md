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

## Gameplay service integration (phase 1.1)

- ThrowingService resolves the player's area on the server and rejects requests outside a registered playable area.
- EncounterService receives and stores the same area ID; attraction and candidate selection use that captured ID rather than re-reading the global starting-area constant.
- EncounterService currently accepts only Enchanted Meadow because WildAnimalService still has one legacy spawn zone and one starter roster.
- IdleFishingService resolves the area when a session starts, selects candidates by that area's AnimalDatabase records, and stops the session if the player leaves the registered playable area.
- Idle Fishing spot lookup first checks the canonical area ID folder, then the legacy `GreenMeadow` folder for Enchanted Meadow compatibility.

These changes keep existing Meadow behavior while preventing Mystic Woodland from accidentally using Meadow gameplay. They are not yet a full multi-area gameplay rollout.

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

## Area unlock and travel (phase 2)

Files:
- `src/ServerScriptService/Services/AreaTravelService.lua`
- `src/StarterPlayer/StarterPlayerScripts/AreaTravel.client.lua`

### Saved unlock state
- Player profiles now contain `UnlockedAreas`.
- Enchanted Meadow is the only default unlocked area.
- Loaded unlocks are sanitized against canonical AreaDatabase keys; unknown IDs and non-true values are discarded.
- Existing profiles receive the default starter unlock through DataService reconciliation without deleting existing progress.
- The existing DataVersion remains unchanged because this is an additive optional field reconciled from older profiles.

### Server-side API and validation
- `GetAreaStatus(player)` returns ordered area status for the client.
- `GrantUnlock(player, areaId, reason)` is a server-only API intended for future quest/progression systems. It requires a known area, a registered runtime, a loaded profile, and a short audit reason. It does not invent a cash cost, level threshold, or quest condition.
- `Travel(player, areaId)` requires the area to be unlocked, registered, explicitly playable, and to have an `AreaSpawn` part. It validates the player's current area and living character before moving the character.
- Remote requests accept only status queries and travel requests; clients cannot grant unlocks or modify saved unlock flags.
- Requests and travel are rate-limited server-side.

### Current destination readiness
- Enchanted Meadow has an AreaSpawn and remains the only playable, unlocked destination.
- Mystic Woodland has an AreaSpawn and a registered runtime, but remains non-playable. It is displayed as unavailable even if a future progression system grants its unlock before gameplay is ready.
- Other areas remain locked and unregistered.

### UI
- A separate mobile-friendly AREAS button and scrollable area list are registered in the Rojo project.
- The interface distinguishes Current, Travel, Locked, and Unavailable states.
- Only server-confirmed Travel states send a travel request.

### Deliberately unresolved progression design
Unlock conditions are not finalized. No area cash price, player-level requirement, quest requirement, or automatic discovery rule has been added. Future quest or progression services must call the server-side `GrantUnlock` API after the approved requirement is satisfied.
