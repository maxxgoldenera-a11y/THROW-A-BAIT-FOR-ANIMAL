# Comprehensive Source and Launch-Scope Audit

Audit date: 2026-12-29  
Branch: `main`  
Scope: shared data, server services, client scripts, progression, economy, world data, design documentation, and launch readiness.

## Executive summary

The repository is an early playable-systems scaffold, not a complete game and not launch-ready. Core prototype systems exist in source, but Roblox Studio runtime, persistence, multiplayer, exploit-resistance, economy, map, mobile, and performance acceptance tests remain outstanding.

This audit is based on repository source and documentation. It does not claim Roblox Studio execution.

## Verified source components

- Player profile persistence, session leases, autosave, reconciliation, and bounded release retries.
- Throw Power training and separate Player Level / catch EXP.
- Server-authoritative throwing validation and designated Green Meadow throwing surfaces.
- Wildlife spawning, attraction, reservation, movement, rarity metadata, and catch battle.
- Animal collection, discovery, size, mutation, equipment, and shops.
- Sanctuary placement and capped offline income.
- Idle Fishing with an explicit named spot requirement, cycle/session limits, and restricted rarity pool.
- Mobile-oriented main HUD, Sanctuary panel, and Idle Fishing panel.
- Shared rarity metadata and a new canonical 20-area / 4-Realm metadata module.
- Starter animals now include canonical `AreaId` while retaining legacy `Area` for compatibility.
- A roster validator checks area count, configured roster totals, species area references, rarity references, display names, BaseValue, per-area Mythical / Secret counts, and the global Apex target. Roblox Studio runs it on startup and prints diagnostics; it does not fabricate placeholder species.

## Corrections made during this audit

1. Fixed literal escaped newline characters in `WildAnimalService.lua` that made two code statements syntactically invalid.
2. Corrected rarity selection in `WildAnimalService.lua` and `IdleFishingService.lua`: each configured rarity weight is now distributed evenly among the species in that rarity. Adding more species to a tier will no longer multiply that tier's total weight.
3. Added `AreaDatabase.lua` with 20 area IDs, four Realm groupings, approved names, starter-region subzones, known Nature Realm adjacency, and the target roster contract.
4. Added `AreaId = "EnchantedMeadow"` to the 12 starter animal records, preserving the existing `Area = "GreenMeadow"` field for compatibility. Added a separate canonical `StartingAreaId` while retaining the legacy Workspace folder name.
5. Fixed a critical undefined `rarityWeights` reference in nearby wildlife encounter selection. It could leave the candidate total at zero and prevent a nearby animal from being reserved. The selector now reads centralized rarity metadata and normalizes tier weight across the nearby candidates.
6. Clamped active-catch, Idle Fishing, and Sanctuary Cash rewards to the profile Cash ceiling, and made displayed rewards / pending income equal the amount that can actually be credited.
7. Centralized the maximum Cash value in `GameConfig.Economy.MaximumCash` and updated persistence reconciliation plus all three reward services to use the same limit.
8. Hardened the DataService player-departure race: `Release` now marks the Player as departing, and `Load` checks that marker both before and after waiting for an in-flight load. If departure overlaps DataStore lock acquisition, the load path removes only its own newly acquired lock and does not create a late in-memory session. The marker uses weak Player keys so departed Player instances are not retained indefinitely.

## RemoteEvent and transaction review

The following server-authoritative paths were inspected at source level:

- Throw requests validate finite direction / charge values, character health, profile readiness, inventory capacity, Idle Fishing / encounter state, equipped database entries, platform presence, and server raycast landing surface. Throw distance and Luck are calculated on the server.
- Catch actions accept only a bounded numeric input. The server calculates the moving target, tolerance, progress, and reward; the client cannot submit a success flag or reward amount.
- Training, shop purchase, and equipment requests resolve IDs against server-side databases and profile ownership. Purchases deduct server-side Cash and mark the profile dirty.
- Sanctuary place / remove requests use an InstanceId lookup in the requesting player's own profile. Claim and movement operations execute without yielding between validation and mutation, preventing ordinary duplicate-request interleaving in these handlers.
- Idle Fishing start validates profile, character health, encounter state, inventory capacity, equipped gear, and proximity to an explicitly named server-side spot. Each cycle revalidates the session before granting a server-selected animal and capped rewards.
- Collection snapshots are read-only copies; catch records and discovery state are created server-side with generated InstanceIds.

No direct client-controlled reward, animal record, ownership flag, or battle-success path was found in the inspected handlers. This is a source review, not a substitute for adversarial Roblox Studio tests. Invalid catch payloads are rejected before battle-state mutation; malformed remote traffic still needs load testing under Roblox's networking limits.

## Persistence and session review

- Save and heartbeat operations verify the current DataStore session owner before writing.
- Save uses revision tracking and bounded follow-up passes to capture mutations that occur during a save.
- Release waits for an in-flight save, retries final persistence and lock removal, and retains a background retry marker after temporary failures.
- A departure marker now closes the load-versus-PlayerRemoving race. It is checked before and after waiting for another load; a load that acquires a lock after departure removes only its own lock and does not publish a late local session.
- Remaining acceptance tests: simultaneous joins across servers, forced disconnect during UpdateAsync, DataStore throttling/outage, shutdown during save, stale lease recovery, and repeated join/leave cycles. These require a separate Roblox test experience.

## Performance and lifecycle audit

Source-level performance review covered the wildlife spawn / movement / attraction lifecycle, Idle Fishing session loop, Sanctuary snapshots, and main client HUD / camera / battle loops.

- Wildlife is currently capped at 8 models in the starter zone. Models use anchored, non-colliding, non-touching, non-query parts, and their movement is driven by bounded per-animal loops and tweens. At the current cap this is a deliberately small prototype workload; the cap must not be raised without profiling on low-end mobile and a multi-player server.
- Wildlife spawn checks run every 5 seconds and only create enough models to reach the configured cap. No unbounded spawn loop was found under normal configuration.
- Attraction work is limited to animals inside the bait radius and is cleaned up by the encounter token before the selected animal is consumed or released.
- Idle Fishing uses one worker loop per active player, checks session validity every 2 seconds, and limits each session to the configured cycle maximum. It does not create a worker per cycle.
- The main client has one RenderStepped listener for the charge meter; it performs only a small conditional UI update while charging. The other RenderStepped wait is scoped to the short throw-camera animation. The HUD stat refresh is once per second.
- Sanctuary and collection UI rebuild their visible lists on snapshots / user actions rather than on a per-frame loop.
- Idle Fishing Spot lookup scans descendants on Start only, behind a server-side request cooldown. This is acceptable for the current small starter map; a large multi-area rollout should use registered spot folders or cached indexes instead of repeated world-wide scans.

No speculative performance refactor was applied: the current wildlife cap is eight and the reviewed loops are bounded. Actual frame time, memory, network replication, and server heartbeat impact cannot be established from source inspection alone. Required profiling: low-end Android, PC, tablet, 1 / 5 / 10 / 20 players, maximum wildlife, simultaneous throws, simultaneous Idle Fishing, and repeated Sanctuary / collection updates. Capture server script activity, client frame time, memory, instance counts, and network receive / send rates in Roblox Studio.

## End-to-end gameplay integrity audit

The source trace covered Throw request → bait / attraction token → wildlife reservation → catch battle → collection record / rewards → Sanctuary transfer / income claim → Idle Fishing reward → DataService persistence.

- **Throw / encounter start:** the server validates the player profile, inventory capacity, equipped items, throwing platform, and server raycast landing surface. The encounter service creates a per-player session and unique attraction token. The token limits attraction cleanup and candidate selection to the correct encounter.
- **Attraction / reservation:** only unreserved animals carrying the active token can be selected. A selected animal is marked Reserved before it is returned to the encounter service. Escape, timeout, and player departure release it; a successful catch consumes it. No duplicate reservation path was found in the reviewed single-threaded handlers.
- **Catch / collection:** battle progress and target tolerance are calculated on the server. The final catch handler and collection insertion do not yield between the inventory-capacity check and insertion, and the session is cleared after the record is created. The generated InstanceId is unique. Cash and Player EXP are applied after insertion and the profile is marked dirty. No replay path was found that can award the same encounter twice in the reviewed handler.
- **Sanctuary:** placement and removal validate the InstanceId against the correct source list, then move the same record with table.remove / table.insert without yielding. Claim updates LastClaimAt before returning; a repeated claim therefore cannot credit the same elapsed interval twice. Reconciliation removes inventory records whose InstanceIds already exist in the placed list, preventing a persisted duplicate from appearing in both locations.
- **Idle Fishing:** one session per player, one worker loop per session, bounded cycle count, and validation before each award. Each successful cycle inserts one collection record, then applies capped Cash and EXP and marks the profile dirty. It cannot start while an encounter is active, and active throwing is blocked while Idle Fishing is active.
- **Persistence:** collection insertion marks dirty; catch, Idle Fishing, Sanctuary movement, and claim mutations also mark dirty. DataService snapshots profile revisions and performs bounded follow-up saves when a mutation occurs during a save.

### Defect fixed

A player could be defeated after an encounter began and still potentially complete the catch battle: the catch-action handler did not re-check the current Humanoid, and encounter sessions had no death cleanup. EncounterService.lua now binds the active encounter to the character's Humanoid.Died event, sends an escape result, and clears / releases the encounter immediately. The catch-action handler also checks that the current character is alive before accepting progress. Session cleanup disconnects the death listener to avoid stale connections.

### Remaining runtime acceptance tests

This is a source-level trace only. Roblox Studio multiplayer tests are still required for simultaneous requests, repeated catch-action replay, death / respawn during attraction and battle, two players attracting overlapping wildlife, disconnect during each state, full inventory during battle, simultaneous Sanctuary place / remove / claim requests, DataStore failure during each mutation, and save / leave overlap. No Studio runtime result is claimed.

## World and roster contract

**Current roster inconsistency:** the Enchanted Meadow prototype currently contains 12 records while its configured target is 10. The other 19 areas have no authored species yet. This is intentionally reported by the validator rather than silently deleting two existing prototype animals or changing the approved 200-species target. Final per-area allocation needs to be resolved when the full roster is authored.

- 4 Realms × 5 areas = 20 areas.
- 10 base species per area = 200 base species.
- Each area targets exactly one Mythical and one Secret base species.
- The remaining eight base species per area are allocated among the other approved rarity tiers; their exact composition is not yet finalized.
- 10 Apex species are additional special-encounter content, not normal spawn-pool entries. If every Apex is a distinct species, the overall unique species target becomes 210 (200 base + 10 Apex).
- Apex remains disabled in normal spawn weights and must use dedicated special encounter logic.
- Only the 12 Enchanted Meadow starter species are currently present. The other 188 base species and all 10 Apex species are not implemented.

## Balance findings

- The current rarity weights sum to 1,000 for the six currently enabled tiers. Spawn selection, Idle Fishing selection, and nearby encounter selection now preserve tier-level weights independent of species count.
- Green Meadow rarity weights are prototype values, not final global values.
- Idle Fishing only rolls configured Common, Uncommon, and Rare tiers and uses reduced rewards. It must not roll Epic, Legendary, Mythical, Secret, or Apex.
- Active catch, Idle Fishing, and Sanctuary now clamp Cash to the shared profile ceiling configured in `GameConfig.Economy.MaximumCash`. Sanctuary income is capped by the configured offline duration. Its rate, mutation multipliers, active-vs-idle throughput, and long-term Cash inflation still require simulation with the complete roster.
- Catch EXP, income, size, mutation, bait, rod, training, and area unlock curves must be evaluated together. Do not finalize values from the starter area alone.
- Existing size and mutation rolls are independent of species rarity. Mutation affects Sanctuary income; it does not change the original species or rarity.
- The current data does not yet provide a complete per-area encounter pool, so the full-world balance cannot be validated.

## High-priority implementation gaps

### World and content
- Build actual map geometry, terrain, landmarks, habitat boundaries, spawn zones, throwing platforms, landing surfaces, and safe routes for all areas.
- Implement area routing and unlock progression; current gameplay is routed to the starter area.
- Author the remaining 188 base species and 10 unique Apex species with distinct silhouettes, behavior, habitat, rarity, and encounter data.
- Add per-area spawn pools and special Mythical / Secret / Apex encounter rules.
- Configure and visually build Sanctuary locations and Idle Fishing Spots.

### Systems
- Complete quests, NPC questlines, weather, world events, materials, crafting, rod Aura / Enchant / Mutation, and the full mount system.
- Implement social/cooperative systems and safe trading only after atomic transaction, rollback, and duplication protections.
- Complete monetization strictly within the approved non-pay-to-win constraints.
- Extend Idle Fishing and Sanctuary to all relevant areas and future species while preserving rarity restrictions and economy caps.

### Quality and security
- Run Luau syntax/static analysis; Rojo project build alone does not parse or execute all Luau logic.
- Test all RemoteEvents with malformed, spammed, replayed, and out-of-order requests.
- Test DataStore migration, session lock contention, concurrent joins, disconnects, throttling, and server shutdown in a separate test experience.
- Test catch/collection/Sanctuary/Idle Fishing concurrency for duplication, lost records, and double rewards.
- Test multiple players competing for wildlife and shared encounter cleanup.
- Test mobile touch input, narrow screens, camera transitions, UI overlap, low-end device memory, and server/client performance.
- Test all map assumptions against actual Roblox instances; missing or misnamed parts must fail safely.

## Cross-system integration and test-readiness audit

### Integration contracts verified in source

- `Bootstrap.server.lua` creates the RemoteEvent folder and all remotes before starting the services. Services are started once from the bootstrap entry point; player profile loading is connected to PlayerAdded and existing players are also handled.
- Shared databases are consumed by the corresponding server services: bait / rod definitions feed shop, equipment, throwing, and encounter calculations; animal and mutation definitions feed collection creation and persistence reconciliation; GameConfig supplies shared limits and progression values.
- Throwing, encounter, collection, Sanctuary, and Idle Fishing use the same profile owned by DataService. Persistent mutations call MarkDirty, and leaderstats are updated on the relevant reward / progression paths.
- The current area contract is intentionally only partially connected: canonical area metadata names 20 areas, while runtime spawn, throwing, encounter selection, and Idle Fishing still resolve the legacy GreenMeadow Workspace folders and the EnchantedMeadow starter roster. This is a starter prototype boundary, not multi-area support.

### Readiness findings

1. **Build readiness:** GitHub Actions Rojo builds pass. This confirms project serialization and artifact generation only; it does not parse / execute every Luau path or prove that required Workspace instances exist.
2. **Runtime readiness:** not yet established. No Roblox Studio test evidence is present in this repository audit. All runtime checkboxes remain acceptance work until performed in a separate test experience.
3. **Content readiness:** not ready. The starter roster has 12 records against the configured Enchanted Meadow target of 10; the other 19 areas and all 10 Apex species are not authored. The validator intentionally reports the mismatch rather than deleting content.
4. **World readiness:** not ready. The required Green Meadow spawn zone, throwing platform, landing surface, and named Idle Fishing spot must be created and verified in Studio. `WorldValidationService` now reports missing / invalid dependencies at server startup; it is diagnostic only and does not create map geometry. `docs/ENCHANTED_MEADOW_WORLD_SPEC.md` records the approved seven-subzone layout principles and acceptance checklist. The current Sanctuary interface is profile-backed; a complete physical Sanctuary world presentation is still a content task.
5. **Release readiness:** not ready. Quests, NPCs, full world routing, complete rosters, multi-area encounter pools, full economy simulation, and the remaining approved systems are not implemented. The release gate remains closed.

### Recommended Studio acceptance order

1. **Boot / dependency smoke test:** start a clean test place; check Output for require errors and roster diagnostics; verify all expected remotes exist; verify one profile and matching leaderstats per player.
2. **Starter-world setup:** verify the spawn zone, throwing platform, landing surface, and explicit IdleFishingSpot are correctly named, positioned, and typed. Confirm missing / invalid instances fail safely.
3. **Single-player core loop:** buy / equip bait and rod → throw → attract → battle → catch → inspect collection → place / remove in Sanctuary → claim income → Idle Fishing → leave / rejoin and verify persistence.
4. **State / failure cases:** full inventory, no eligible wildlife, invalid equipment, death / respawn, encounter timeout, Idle Fishing stop / movement, and Cash ceiling.
5. **Multiplayer / adversarial:** overlapping throws, competing attraction tokens, request replay / spam, simultaneous Sanctuary actions, player departure in each state, and two-server DataStore lock contention.
6. **Device / performance:** touch, mouse, tablet layout, low-end Android, memory, frame time, server script activity, and network traffic at increasing player counts.

A stage must be recorded as passed only with a reproducible Studio test result. Rojo build success must not be substituted for a gameplay acceptance pass.

## Release gate

Public launch remains blocked until:
1. All agreed launch-scope systems and content are implemented.
2. All 20 areas and the complete species roster are authored and connected.
3. Economy simulations and playtests pass.
4. Persistence, multiplayer, and exploit-resistance tests pass.
5. Mobile, PC, tablet, and low-end performance acceptance tests pass.
6. Roblox Studio regression tests pass and all critical defects are closed.

A successful Rojo build only confirms that the project can be serialized into a Roblox place file. It is not proof of runtime correctness or launch readiness.
