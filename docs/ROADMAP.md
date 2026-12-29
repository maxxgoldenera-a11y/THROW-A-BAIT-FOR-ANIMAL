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
| 4 | Animal collection, Index, size, mutations, income | Inventory/Index and size roll present; mutations and Sanctuary income not implemented |
| 5 | Player Level, Throw Power training, mastery, equipment unlocks | Throw Power training present; separate Player Level, mastery, and full EXP balance not implemented |
| 6 | 15 universal baits, rods, shops, prices, unlock progression | Initial bait/rod shop and equipment flow present; progression and economy balance pending |
| 7 | Complete world: 4 Realms, 20 areas, exploration, habitats, secrets | Concepts approved; world construction and area routing not implemented |
| 8 | 200 animals, rarity tiers, per-area Mythical/Secret, 10 Apex, Sanctuary | Initial 12-animal Green Meadow roster only; remaining content and systems not implemented |
| 9 | Rod crafting, materials, Aura, Enchant, Mutation, complete Mount System | Design direction approved; implementation not present |
| 10 | NPC civilization, 8 quest categories, weather, events, world continuity | Design direction approved; implementation not present |
| 11 | Sanctuary Offline Income and connected Idle Fishing | Not implemented; specification and audit in docs/AFK_WORLD_BALANCING_AUDIT.md |
| 12 | Social/multiplayer, leaderboards, cooperation, safe trading | Not implemented; trading remains gated by anti-duplication and transaction safeguards |
| 13 | Balanced monetization, cosmetics, free private servers, loyalty rewards | Design approved; implementation not present |
| 14 | Mobile/PC/tablet UI, effects, accessibility, optimization | Initial mobile-first HUD exists; full responsive and performance tests pending |
| 15 | Security, economy, persistence, multiplayer QA, release readiness | Not launch-ready; full QA and Studio acceptance tests required |

## Immediate implementation order

1. Finish source audit and maintain an accurate gap register.
2. Separate Player Level progression from Throw Power training; design and migrate the profile schema without resetting existing data.
3. Complete the canonical animal reward record, including area, size, mutation, and discovery metadata.
4. Implement Sanctuary ownership, animal placement, capacity, and server-authoritative offline income.
5. Implement connected Idle Fishing as a separate server-authoritative session, with reduced rewards and no unattended Secret/Apex/World Encounter rewards.
6. Complete collection, economy, EXP, area, rod, bait, and mount balancing through simulation.
7. Build the complete world and content against the approved 20-area structure.
8. Implement quests, NPCs, weather, social systems, monetization, and complete UI.
9. Run security, persistence, economy, multiplayer, mobile, and performance tests.
10. Public launch only after all agreed launch scope is implemented and stable.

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
