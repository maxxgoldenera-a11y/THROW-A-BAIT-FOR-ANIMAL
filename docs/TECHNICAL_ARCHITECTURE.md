# Technical Architecture

## Authority boundaries

### Server-authoritative
The server must own:
- Player data load/save and session state.
- Cash, EXP, Throw Power, purchases, and unlocks.
- Throw cooldown, allowed charge range, calculated distance, and Luck.
- Animal encounter selection, rarity rolls, size rolls, catch outcomes, and rewards.
- Inventory/equipment changes and all DataStore writes.

### Client responsibilities
The client may own:
- Input collection and camera/UI presentation.
- Local animation, sound, particles, and visual feedback.
- Sending bounded intent (for example, a normalized throw direction and charge value).
- Displaying server-confirmed results.

Never accept client-supplied cash, rarity, animal IDs, size, catch success, or reward values as authoritative.

## Source layout
- `src/ReplicatedStorage/Shared`: configuration and read-only content definitions.
- `src/ServerScriptService/Services`: server systems and validation.
- `src/ServerScriptService/Bootstrap.server.lua`: service startup and RemoteEvent creation.
- `docs/`: design, architecture, roadmap, and test plan.

## Data model (initial)
- Cash, EXP, ThrowPower
- EquippedBait, EquippedRod
- BaitInventory, RodInventory
- AnimalInventory, DiscoveredAnimals\n- Collection capacity is configured centrally; only the server creates catch records\n- Inventory snapshots expose a filtered copy of collection fields, never the live profile table
- Version

New data fields must be reconciled with defaults and migrated deliberately. Do not reset player data to add fields.

## RemoteEvent contract (planned)
- RequestThrow → ThrowResult
- RequestTrain → TrainingResult
- RequestCatchAction → CatchState (client sends normalized indicator position; server checks timing and owns progress/rewards)
- RequestEquipBait / RequestEquipRod → InventoryUpdated\n- RequestInventory → InventoryUpdated (filtered collection snapshot)

Every remote must validate types, ranges, ownership, cooldowns, and player state on the server.

## Persistence
- Use a versioned DataStore key.
- Load failure must not silently create a fresh profile over inaccessible existing data.
- Saves must be protected with pcall and tested under Studio API access in a separate test experience.
- Consider session locking and retry/backoff before public release.
- Do not use production data during early testing.

## Build and test
The source tree is intended for Rojo. Roblox Studio is required for actual instance inspection, playtesting, world construction, and publishing. Static source review is not a substitute for Studio tests.


## Encounter and catch flow
- A successful server-validated throw starts at most one active encounter per player.
- The server selects an animal from the starting area using weighted rarity; Luck modifies weights but does not guarantee a tier.
- The server owns the battle target, timing tolerance, progress, timeout, size roll, inventory record, and reward.
- The current animal is represented by a temporary placeholder marker. Final creature models and client battle presentation are not included yet.


## Wild animal lifecycle
- The server spawns placeholder wildlife only inside `Workspace/AnimalSpawnZones/GreenMeadowSpawnZone`.
- Each entity carries server-authored AnimalId, AreaId, and Rarity attributes and wanders within the zone bounds.
- A bait encounter searches the server-owned wildlife folder for eligible, unreserved entities within the bait's effective radius.
- Luck weights only the nearby candidates; bait does not filter species or guarantee rarity.
- The selected entity is reserved for one encounter. Failed/expired encounters release it; successful catches consume it.
- The spawner replenishes the population up to the configured cap. The spawn zone is a Studio-authored map part, not auto-created at an arbitrary world coordinate.
