# THROW A BAIT FOR ANIMAL

A Roblox fantasy animal-collection game built around throwing food bait with a fishing rod, attracting fantasy creatures, and catching them through a timing-and-control battle.

> **Project status:** Early source foundation. The code in this repository has not yet been imported into or tested in Roblox Studio. Features marked as planned are design targets, not completed game systems.

## Game vision

**THROW A BAIT FOR ANIMAL** combines the approachable progression loop of a throwing/collection simulator with a fishing-rod bait mechanic and an original creature-catching battle.

### Core gameplay loop

`Train → Equip Bait → Throw → Attract → Catch → Collect → Earn → Upgrade → Explore`

1. Train Throw Power to improve throwing distance.
2. Equip food bait and attach it to the rod hook.
3. Charge and release a throw, with timing affecting the result.
4. Food lands in the world and attracts nearby animals.
5. Start an original catch battle when an animal takes the bait.
6. Add the animal to the collection and Animal Index.
7. Earn currency and improve rods, bait, and training equipment.
8. Unlock new fantasy areas and discover more creatures.

## Design pillars

- **Distance matters:** actual throw distance contributes to Luck. Better Throw Power helps the player reach farther.
- **Universal bait:** every bait can attract every animal. Bait changes attraction strength/range and Luck modifiers; it never locks the player to a species or guarantees rarity.
- **Independent size rolls:** animal size is randomized independently from rarity. A Common animal can be unusually large.
- **Skill-based catching:** catching uses an original timing/control battle, not copied assets or UI from another game.
- **Long-term collection:** rarity, size records, discoveries, mutations, and special encounters support progression.
- **Fantasy-only world:** areas and creatures use a colorful, stylized fantasy direction.

## Confirmed design constraints

- No bait crafting system.
- No regular egg shop or egg-hatching gameplay loop.
- The Starter Pack Egg is a paid bundle item only.
- No mandatory teleport mechanic.
- No separate catching arena; catching happens at the bait location in the world.
- Do not guarantee rare animals through bait or monetization.
- Do not add rejected systems (such as EXP potions or reset items) without a new decision.
- Trading is deferred until robust anti-scam, duplication, and server-validation safeguards exist.

## Initial content targets

These are planning targets and may be balanced during development.

| Content | Target |
|---|---:|
| Fantasy areas | 20 |
| Base animal species | 200 |
| Bait types | 15 |
| Training equipment tiers | 10 |
| Rarity tiers | 6 |
| Proposed Apex creatures | 20 (one per area concept) |

### Rarity tiers

Common · Uncommon · Rare · Epic · Legendary · Mythical

### Working area list

1. Enchanted Meadow
2. Mystic Woodland
3. Solar Savanna
4. Crystal Dunes
5. Luminous Jungle
6. Abyssal Kingdom
7. Frostfall Realm
8. Inferno Valley
9. Thunder Isles
10. Ancient Wilds
11. Shadowveil Forest
12. Mushroom Kingdom
13. Prismatic Caverns
14. Whispering Swamp
15. Moonlight Valley
16. Celestial Paradise
17. Dragonspire Kingdom
18. Astral Dimension
19. Divine Gardens
20. Eternal Horizon

Names and content are subject to in-game world-building and balancing.

## Current repository structure

```text
default.project.json
src/
  ReplicatedStorage/
    Shared/
      GameConfig.lua
      AnimalDatabase.lua
      BaitDatabase.lua
      RodDatabase.lua
      TrainingDatabase.lua
  StarterPlayer/
    StarterPlayerScripts/
      Main.client.lua
  ServerScriptService/
    Bootstrap.server.lua
    Services/
      DataService.lua
      TrainingService.lua
      ThrowingService.lua
      EncounterService.lua
      WildAnimalService.lua
      AnimalCollectionService.lua
      EquipmentService.lua
```

## Development status

| System | Status |
|---|---|
| Rojo project structure | Starter configuration added |
| Shared configuration | Starter data added |
| Starter animal roster | 12 Green Meadow entries |
| Bait definitions | 8 starter universal baits |
| Rod definitions | 5 starter rods |
| Bait and rod shop/equipment | Initial server-validated purchase and equip flow with mobile UI; Studio test pending |
| Training equipment | 10 starter tiers |
| Player data persistence | Profile validation, revision-aware autosave, atomic cross-server session lease, heartbeat, ownership-checked saves, and background retry of failed disconnect saves/lease removal; Studio/DataStore test pending |
| Training progression | Initial server-validated implementation with multi-level EXP handling |
| Throwing and distance-based Luck | Initial server-side scaffold added; Studio test pending |
| Wild animal models, spawning, and attraction | Procedural multi-part models for the 12 starter species, bounded wandering, and server-side radius detection/reservation; Studio test pending |
| Wildlife animation and attraction movement | Lightweight idle/walk motion, rarity-colored attraction highlight, bounded approach movement, and per-species movement personalities; Studio visual and performance tests pending |
| Bait attraction effects | Client-only neon beacon and expanding pulse rings at the confirmed landing position; Studio/mobile visual tests pending |
| Catch battle | Initial server-authoritative timing challenge; client UI and Studio test pending |
| Animal inventory and Index | Server-owned collection records, discovery snapshot, capacity checks, and initial client collection/Index UI; Studio test pending |
| Random size and mutations | Independent random size rolls implemented; mutations planned |
| Economy and sanctuary income | Planned |
| Evolution and Apex encounters | Planned |
| Mobile-first gameplay HUD, throwing control, catch UI, collection and Index | Initial client UI scaffold added; Studio test pending |
| World, effects, and audio | Planned |
| Monetization | Planned; requires careful balancing |
| QA and release | Not started |

## Roadmap

1. **Foundation:** project structure, player data, shared definitions, server validation.
2. **Throwing:** bait-on-hook presentation, charge/timing, throw distance, distance-based Luck.
3. **Attraction and catching:** animal attraction, creature movement, rarity roll, catch battle, discovery presentation.
4. **Collection and economy:** inventory, Animal Index, independent size rolls, animal value and income.
5. **Training and progression:** Throw Power, EXP, equipment progression, levels and mastery.
6. **Bait system:** expand to 15 baits, shop progression, universal attraction modifiers and unlock requirements.
7. **Fantasy world:** build and connect 20 areas with unique creatures and secrets.
8. **Advanced animals:** evolution, mutations, Massive and Apex encounters, sanctuary and trophy features.
9. **Events and social:** world events, quests, leaderboards, group play; trading only after security safeguards.
10. **Monetization:** balanced gamepasses and bundles, including the paid Starter Pack Egg.
11. **UI and optimization:** mobile-first controls plus PC/tablet support, accessibility, performance and polish.
12. **Testing and release:** exploit resistance, persistence, economy, multiplayer, device compatibility, beta and launch.

## Technical direction

- Roblox Luau.
- Server-authoritative validation for throws, catch outcomes, inventory changes, currency, and progression.
- Client handles input, presentation, and responsive UI; it must not decide rewards or rarity.
- DataStore access must be tested in a published test experience with API access enabled.
- Use Rojo to sync the source tree into Roblox Studio.
- Keep gameplay tuning in shared configuration/data modules where practical.

## Working with this repository

This project currently uses a Rojo-style source tree.

1. Install Roblox Studio on a supported desktop computer when one is available.
2. Install Rojo and connect its Studio plugin.
3. From the project root, run:

   ```bash
   rojo serve default.project.json
   ```

4. Connect the Rojo plugin and sync the project.
5. Test in a separate test experience before enabling production DataStores.

Roblox Studio's full editor workflow is not available on Android. Source files and documentation can still be maintained from a phone, but 3D world editing, Studio playtests, and publishing require Studio on a supported computer.

## Important testing notice

This repository is an early implementation foundation, **not a complete playable game**. The server-side throwing calculation and temporary bait marker have been scaffolded. Player data lifecycle and startup handling have received an initial hardening pass. The wildlife service assembles 12 stylized multi-part placeholder animal models from Roblox Parts and spawns rarity-weighted wildlife inside an explicitly configured Green Meadow spawn zone. Animals wander within that zone; a thrown bait can reserve a nearby wild animal using the server-calculated attraction radius, and a successful catch consumes that entity. These procedural models are a visual prototype, not final art assets. The spawn zone must be added in Studio as `Workspace/AnimalSpawnZones/GreenMeadowSpawnZone` (a BasePart at least 8×8 studs); without it, no wild animals spawn and throws cannot start a catch battle. Server-side collection snapshots and discovery updates are now available; full animal models, deeper economy progression, world, and monetization systems are still pending. Initial training and bait/rod shop controls are scaffolded in the client HUD, but are not Studio-tested. The first mobile-first client HUD and collection/Index screens have been scaffolded but are not Studio-tested. The code still requires a full security and persistence audit plus Roblox Studio playtesting. Review and test every script in Studio before using it in a live experience.

## License

No license has been selected yet. All rights reserved by the repository owner unless a license is added.


Profile release now retries failed final saves and lease removal in the background after a player disconnects. If the server detects that another server owns the profile, it discards its stale local copy without writing. This is implemented in source and still requires DataStore/Studio verification.


Wildlife attraction cleanup includes a deferred wander-loop restart so animals do not remain idle if attraction ends while their previous movement coroutine is still unwinding. Studio timing and multiplayer verification remain pending.
