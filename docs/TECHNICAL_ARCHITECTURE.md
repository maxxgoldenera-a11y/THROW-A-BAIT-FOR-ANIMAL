# Technical Architecture

## Authority boundaries

### Server-authoritative
The server must own:
- Player data load/save and session state.
- Cash, EXP, Throw Power, purchases, and unlocks.
- Throw cooldown, allowed charge range, calculated distance, and Luck.
- Animal spawn selection, rarity rolls, size rolls, catch outcomes, and rewards.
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
- AnimalInventory, DiscoveredAnimals
- Version

New data fields must be reconciled with defaults and migrated deliberately. Do not reset player data to add fields.

## RemoteEvent contract (planned)
- RequestThrow → ThrowResult
- RequestTrain → TrainingResult
- RequestCatchAction → CatchState
- RequestEquipBait / RequestEquipRod → InventoryUpdated

Every remote must validate types, ranges, ownership, cooldowns, and player state on the server.

## Persistence
- Use a versioned DataStore key.
- Load failure must not silently create a fresh profile over inaccessible existing data.
- Saves must be protected with pcall and tested under Studio API access in a separate test experience.
- Consider session locking and retry/backoff before public release.
- Do not use production data during early testing.

## Build and test
The source tree is intended for Rojo. Roblox Studio is required for actual instance inspection, playtesting, world construction, and publishing. Static source review is not a substitute for Studio tests.
