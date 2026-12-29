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
- Use a versioned DataStore schema and reconcile defaults without resetting existing progress.
- Load failure must not silently create a fresh profile over inaccessible existing data.
- Saves use cloned snapshots, protected DataStore operations, and per-profile mutation revisions. Up to three bounded passes capture mutations that occur while a save is yielding.
- Profile loading atomically acquires `_SessionLock` through `UpdateAsync`. The lock contains a unique owner token and expiry timestamp; a 30-second heartbeat refreshes its 120-second lease.
- Every save verifies the owner token and refreshes the lease in the same atomic update. Ownership mismatch prevents the write and marks the local session lost. Release saves the latest revision before atomically removing its own lock. If final save or lock removal cannot be confirmed, the disconnected profile is retained in a retry queue and `Release` is retried by a 15-second background worker. If ownership has been lost, the old server clears its local copy without writing.
- This lease design is implemented in source but remains unverified under live DataStore contention, throttling, and shutdown. Test it in a separate experience before production use.
- Validate numeric ranges, inventory identifiers/counts, equipped-item ownership, and collection record shapes when loading persisted data.
- Shutdown saving has a bounded wait and must be tested under slow/failing DataStore conditions.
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


## Procedural wildlife presentation
- Wild animals are assembled as server-created Roblox Models from simple Parts; no external mesh assets are required for the prototype.
- The starter roster has species-specific silhouettes and color palettes (for example rabbit ears, bird beaks/wings, hedgehog spines, and deer antlers).
- Every visual part is anchored and non-collidable. The model PrimaryPart is the pivot used for bounded wandering and attraction-radius checks.
- A valid spawn zone must be a BasePart at least 8×8 studs. Its local CFrame is used for spawn placement and wandering bounds, including rotated zones.
- These are temporary prototype visuals. A lightweight server-side procedural presentation adds subtle idle bobbing, a walking bounce, and a brief attraction hop; the model exposes an `AnimationState` attribute (`Idle`, `Walking`, or `Attracted`). These are pivot-based visual motions, not skeletal animations. Final meshes, rigs, animation assets, and Studio performance tests remain future work.


## Bait attraction presentation
- The client creates a local neon bait beacon and expanding pulse rings from the server-confirmed landing position.
- These effects are presentation-only: they do not determine attraction range, animal eligibility, rarity, or catch results.
- Visuals are cleared on battle start, encounter end, or their bounded lifetime; generation checks prevent stale cleanup timers from clearing a newer throw's effects.


## Wildlife approach behavior
- When bait lands, eligible unreserved wildlife inside its server-calculated radius receives a per-encounter attraction token and a rarity-colored highlight (gray, green, blue, purple, gold, or pink across the six rarity tiers).
- Tagged wildlife pauses its wander loop and approaches a destination clamped to the configured spawn-zone bounds.
- Candidate selection only considers animals tagged by that encounter token, preventing another player's attraction from reserving the same animal.
- Ending the encounter cancels approach tweens, restores tagged animals to their saved pivots, removes highlights, and allows wandering to resume.


## Animal movement personalities
- Each species receives a small server-side movement profile defining personality label, wander speed, approach speed, wander radius, and idle duration.
- Profiles create recognizable movement differences (for example quick rabbits and agile foxes versus slower bears and hedgehogs) without changing rarity, attraction eligibility, size, or rewards.
- Unknown species use a balanced fallback profile so new content does not break wildlife movement.


## Attraction reaction cleanup
The short reserved-animal attraction reaction must not restore a captured pivot after encounter cleanup. Encounter cleanup owns the authoritative return-to-origin step; the reaction only animates while the animal remains reserved. This prevents a delayed reaction task from moving a released animal back to an outdated position.


## Profile validation on load
- Loaded numeric progression values are normalized to finite bounded integers before use by gameplay services.
- Bait and rod inventories accept only IDs present in their shared databases; equipped items must be owned.
- Collection records are structurally validated and capped by the configured collection capacity. Discovery flags are restricted to known species and reconciled with owned records.
- A profile declaring a newer DataVersion is rejected to prevent an older server from downgrading and overwriting it. Schema changes still require deliberate migration code.


## Profile revision and save consistency

`DataService` maintains a per-player mutation revision and last successfully saved revision. Services must call `DataService:MarkDirty(player)` immediately after each successful mutation to persistent profile data. `Save` snapshots the current profile and revision, writes through `UpdateAsync`, and makes up to three bounded passes if the revision changes while the DataStore request is in flight. It only reports a fully saved result when the saved revision equals the current revision. `Release` retains its retry behavior and only clears the in-memory session after a fully saved result. Any future service that mutates profile fields must participate in this dirty-marking contract.

The revision mechanism handles in-server mutations racing with autosave. The lease mechanism provides cross-server ownership checks at load, heartbeat, save, and release. Both require Studio testing; future profile mutations must continue to call `MarkDirty`.


## Disconnect and lease cleanup retries

A failed disconnect save or lease-removal confirmation must not silently discard the in-memory profile. `DataService` retains the session and schedules another `Release` attempt every 15 seconds while the Player is no longer parented to Players. Once another owner is detected, the stale server clears only its local state and never writes that profile again. This retry worker is best-effort and remains subject to server shutdown limits and DataStore availability; it does not replace live outage and two-server tests.


## Wildlife wander-loop recovery

Attraction cleanup may occur while a wildlife wander coroutine is still unwinding from an idle wait or movement tween. The loop now clears its per-animal guard before scheduling a deferred restart, and restarts only when the animal remains parented, unreserved, and has no attraction token. This prevents a cleanup request from being dropped merely because the previous loop has not finished yet.

## Throwing zone map contract
Each playable area must author this structure in Workspace:
- `ThrowingZones/<AreaId>/ThrowingPlatform`: a BasePart marking where the player is allowed to stand and throw.
- `ThrowingZones/<AreaId>/LandingSurface`: a BasePart representing the valid bait landing surface.

ThrowingService validates that the character is inside the current area's platform, computes range from server-owned Throw Power and bounded charge, raycasts along the submitted aim direction, and accepts the throw only if the first raycast hit is the configured LandingSurface. The final landing point and distance come from the server raycast. The client cannot submit a landing position or Luck value. Missing or invalid map parts reject the throw rather than falling back to arbitrary world positions. The current implementation resolves the configured starting area; area-specific routing must be added with the area progression system.
