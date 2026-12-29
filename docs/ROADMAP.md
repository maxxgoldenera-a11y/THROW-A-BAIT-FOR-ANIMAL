# Development Roadmap

Status reflects the current source tree. **Implemented in source** does not mean Studio-tested or production-ready.

| Phase | Scope | Current status |
|---|---|---|
| 1 | Foundation, shared data, player persistence, training | Initial implementation present; DataStore and lifecycle audit still require Studio tests |
| 2 | Rod + bait throwing, charge, distance, distance Luck | Server-side dynamic range and designated platform/landing-surface validation implemented for the starting area; Studio map parts and runtime tests pending |
| 3 | Attraction AI, animal approach, catch battle, discovery reveal | Initial server-side encounter lifecycle, wildlife spawning, attraction movement, catch battle, and discovery flow implemented in source; Studio tests pending |
| 4 | Animal inventory, Index, random size, mutations, income | Inventory, Index snapshot, independent size rolls, canonical profile reconciliation, and basic catch Cash reward implemented; mutations, player-facing inventory management, and passive income not implemented |
| 5 | Training depth, levels, mastery, equipment unlocks | Basic server-validated training and equipment progression present; mastery system not implemented |
| 6 | 15 universal baits, shop, prices, unlock progression | All 15 universal bait definitions and initial server-validated shop/equip flow implemented; unlock progression and economy balancing still pending |
| 7 | 20 fantasy areas, exploration, secrets | Area concepts listed; world construction and exploration not implemented |
| 8 | Evolution, Massive, Apex, Sanctuary, Trophy Room | Design targets only; systems not implemented |
| 9 | Events, quests, group play, leaderboards, safe trading | Not implemented; trading remains deferred until anti-duplication and exploit safeguards are tested |
| 10 | Balanced gamepasses and paid Starter Pack Egg bundle | Not implemented |
| 11 | Mobile/PC/tablet UI, effects, accessibility, optimization | Initial mobile-first HUD, shop, collection/Index UI, and bait/attraction visuals present; responsive and performance tests pending |
| 12 | Security, economy, persistence, multiplayer QA, release | Not started; requires Studio test experience and full QA |

## Next implementation order

1. **Source audit:** continue reviewing service lifecycle, remote validation, data consistency, cleanup, and cross-service assumptions. Recent fixes include malformed Training/shop request rate limits and canonical animal-record reconciliation; this audit is not yet complete.
2. **Studio verification:** import through Rojo and test the current foundation, including DataStore behavior, spawn zone setup, and multiplayer encounters. This cannot be completed from Android alone.
3. **Collection and economy:** finish inventory management and define a balanced animal-value/economy progression before adding more monetized systems.
4. **Training and bait progression:** complete unlock progression and expand the universal bait roster without introducing species restrictions or rarity guarantees.
5. **World content:** build the Green Meadow experience, then expand areas and species in controlled batches.
6. **Advanced systems:** define mutations, evolution, Massive/Apex encounters, and sanctuary behavior before implementation.
7. **Release QA:** security, persistence, economy, multiplayer, mobile/PC/tablet compatibility, optimization, and beta testing.

## Testing policy

- Source checks and code review are useful but do not replace Roblox Studio runtime tests.
- Keep all economy rewards, rarity rolls, catch outcomes, and inventory changes server-authoritative.
- Do not mark a feature playable or complete until its Studio test checklist has passed.
- Use a separate test experience for DataStore and multiplayer tests.
