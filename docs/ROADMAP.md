# Development Roadmap — Launch Version

Status reflects the current source tree as reviewed on 2026-12-29. Designed, implemented in source, Studio-tested, and launch-ready are different states. A feature is not complete until its Roblox Studio acceptance tests pass.

## Launch policy

The agreed core scope is targeted for completion before public launch. Post-launch updates are for expansions and new content, not for delivering core systems that were promised for launch.

The launch target includes the complete 4-Realm / 20-area world, 200 base animal species, rarity and discovery systems, one Mythical and one Secret species per area, 10 Apex species/encounters, rods, baits, training, crafting, rod customization, complete mounts, Sanctuary, offline income, Idle Fishing, quests, NPCs, weather, social systems, economy, UI, security, and optimization.

## Roadmap

| Phase | Scope | Current source status |
|---|---|---|
| 1 | Foundation, shared data, player persistence, profile migration | Initial implementation present; Studio DataStore/concurrency tests pending |
| 2 | Throwing, charge, distance, distance Luck | Initial server validation implemented for Green Meadow; Studio map/runtime tests pending |
| 3 | Attraction AI, wildlife approach, catch battle | Initial implementation present; Studio multiplayer and lifecycle tests pending |
| 4 | Animal collection, Index, size, mutations, income | Inventory/Index, independent size/mutation rolls, mutation persistence/display/VFX, and Sanctuary offline income present; physical Sanctuary build pending |
| 5 | Player Level, Throw Power training, mastery, equipment unlocks | Throw Power and separate Player Level/catch EXP implemented; mastery and full-world EXP balance pending |
| 6 | 15 universal baits, rods, shops, prices, unlock progression | Initial bait/rod shop and equipment flow present; progression and economy balance pending |
| 7 | Complete world: 4 Realms, 20 areas, exploration, habitats, secrets | Canonical 20-area / 4-Realm metadata, Enchanted Meadow build specification, Studio-only Enchanted Meadow greybox with decorative props and subtle glimmer animation, plus startup dependency diagnostics implemented; final 3D art, Studio visual/runtime validation, weather/day-night, habitats, and multi-area routing remain pending |
| 8 | 200 animals, rarity tiers, per-area Mythical/Secret, 10 Apex, Sanctuary | Central rarity metadata and 200-base-species roster targets implemented; 12 starter species authored; remaining 188 base species, 10 Apex species, and full area encounters pending |
| 9 | Rod crafting, materials, Aura, Enchant, Mutation, complete Mount System | Design direction approved; implementation not present |
| 10 | NPC civilization, 8 quest categories, weather, events, world continuity | Design direction approved; implementation not present |
| 11 | Sanctuary Offline Income and connected Idle Fishing | Server services, profile migration, mobile panels, and automated Rojo build implemented; physical world presentation/spot setup, full economy simulation, and Studio QA pending |
| 12 | Social/multiplayer, leaderboards, cooperation, safe trading | Not implemented; trading remains gated by anti-duplication and transaction safeguards |
| 13 | Balanced monetization, cosmetics, free private servers, loyalty rewards | Design approved; implementation not present |
| 14 | Mobile/PC/tablet UI, effects, accessibility, optimization | Initial mobile-first HUD exists; full responsive and performance tests pending |
| 15 | Security, economy, persistence, multiplayer QA, release readiness | Not launch-ready; full QA and Studio acceptance tests required |

## Immediate implementation order

1. Author and validate the remaining per-area animal rosters, special encounter definitions, and unique species metadata.
2. Build Enchanted Meadow geometry and its gameplay dependencies in Studio using `docs/ENCHANTED_MEADOW_WORLD_SPEC.md`; then complete Sanctuary physical presentation and configured Idle Fishing Spots.
3. Complete Idle Fishing integration with every future area, rod, bait, and encounter type.
4. Simulate and tune collection, Sanctuary, Idle Fishing, active catch, Cash, and Player EXP as one economy.
5. Build the complete world and content against the approved 20-area structure.
6. Implement quests, NPCs, weather, social systems, monetization, and complete UI.
7. Run security, persistence, economy, multiplayer, mobile, and performance tests.
8. Public launch only after all agreed launch scope is implemented and stable.

## Balancing requirements

- Keep Player Level, Throw Power, Rod progression, Mount progression, and Collection/Research progression distinct.
- Active fishing should outperform Idle Fishing for skill-based catch throughput and rare discovery.
- Quests and exploration must provide reliable progression, so random drops cannot hard-block players.
- Sanctuary income must be capped and must not cause runaway inflation.
- Area access must not require a flying or swimming mount.
- Earlier areas remain relevant through quests, materials, discovery, weather, and special encounters.
- Paid products must not provide Luck, rare-spawn access, catch guarantees, or progression multipliers.
- Treat current source values as prototype values until economy simulation and playtesting validate them.

## Testing policy

- Source review and static checks do not replace Roblox Studio runtime tests.
- Keep all rewards, rarity rolls, catch outcomes, profile changes, and inventory changes server-authoritative.
- Every persistent schema change requires backward-compatible reconciliation/migration.
- Never use production player data for early tests.
- Do not mark a feature playable or complete until its Studio acceptance checklist passes.
- Keep release blocked until persistence, multiplayer, exploit resistance, economy, and low-end mobile performance have passed.
