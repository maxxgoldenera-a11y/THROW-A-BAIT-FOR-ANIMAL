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

## Release gate

Public launch remains blocked until:
1. All agreed launch-scope systems and content are implemented.
2. All 20 areas and the complete species roster are authored and connected.
3. Economy simulations and playtests pass.
4. Persistence, multiplayer, and exploit-resistance tests pass.
5. Mobile, PC, tablet, and low-end performance acceptance tests pass.
6. Roblox Studio regression tests pass and all critical defects are closed.

A successful Rojo build only confirms that the project can be serialized into a Roblox place file. It is not proof of runtime correctness or launch readiness.
