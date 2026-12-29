# AFK Systems, World Balance, and Source Audit

Audit date: 2026-12-29  
Branch reviewed: `main`

## Executive result

The current source is an early playable-systems scaffold, not a launch-ready game. The existing code contains profile persistence, training, throwing, wildlife attraction, catch battle, collection snapshots, and bait/rod shop flows. It does **not** currently contain Sanctuary placement/income, offline-income accrual, AFK/Idle Fishing, a player-level system, catch EXP rewards, the complete world, or the agreed launch content.

This document records the first source audit and the implementation contract for the next roadmap work. Source review is not a Roblox Studio runtime test.

## Implementation progress — 2026-12-29

- [x] Data schema version raised from 1 to 2.
- [x] Existing Version 1 `EXP` value remains untouched and continues to represent Throw Power training progress.
- [x] Added separate persisted `PlayerLevel` and `PlayerEXP` fields with safe defaults and bounds.
- [x] Added server-side catch EXP awards by current rarity and a configurable Player Level curve.
- [x] Added Level and PlayerEXP leaderstats and HUD Level display.
- [x] Sanctuary profile fields, placement/removal, capacity, and server-authoritative offline income implemented in source.
- [x] Connected Idle Fishing server session, reduced reward path, mobile controls, and mutual-exclusion checks implemented in source; world spot setup and Studio tests remain.
- [ ] Full economy simulation and Roblox Studio validation.

The Player Level curve and catch EXP values are initial balancing parameters, not final values. They must be simulated against the full rarity and area roster before launch. The initial weighted Green Meadow rarity pool produces an estimated 10.934 catch EXP per active catch; the revised integer-rounded 1–100 curve requires 44,175 EXP in total, or approximately 4,041 catches at that weighted average. This is a mathematical estimate, not a measured playtime result.

### Idle Fishing implementation notes

- Explicitly starts only within `Workspace/IdleFishingSpots/GreenMeadow` near a BasePart.
- Server validates profile, health, active encounter state, equipped rod/bait, collection capacity, and distance every two seconds.
- 90-second cycle, maximum 10 cycles per session; movement, death, full inventory, missing profile, or encounter stops the session.
- Eligible rarity weights are Common 600 / Uncommon 260 / Rare 105. Epic, Legendary, Mythical, Secret, Apex, and world encounters are excluded from unattended rolls.
- Idle rewards are 8% of species BaseValue as Cash and 25% of normal rarity catch EXP. No active battle/perfect-play reward is granted.
- Server selects the species and generates the canonical collection record. Client can only request Start/Stop.
- These values are provisional. A physical spot folder must be placed in the Roblox map before the feature can be used in Studio.

### Sanctuary implementation notes

- Profile schema is now version 3; existing inventory records are reconciled against placed-animal IDs so one animal cannot exist in both places after migration.
- Fractional Sanctuary income is persisted as a remainder, so frequent claims do not discard fractions or create extra income.
- Sanctuary capacity is 5 placed animals. Income uses canonical species BaseValue and stored SizeMultiplier; no client-provided values are trusted.
- Prototype income rate is 1.5% of BaseValue per hour per size multiplier, with a 6-hour offline cap. These values are deliberately conservative and remain provisional until combined-economy simulation.
- Claiming advances a server timestamp, and placement/removal first settles accrued income to prevent retroactive duplication or loss.
- A mobile-friendly management panel is added as a separate LocalScript and registered in the Rojo project mapping.
- GitHub Actions Rojo build passed on commit `5525c4ddc8749ea9d30335d654db9074f3f15350`; the `.rbxlx` build artifact was uploaded successfully. This validates the Rojo project tree and path mapping, not Luau runtime behavior.
- Source implementation is not Studio-tested. The Sanctuary is currently a data/economy management panel; physical Sanctuary world presentation and placement slots remain to be built.

## 1. Source audit findings

### Confirmed present in source
- Versioned player profile with session lease, autosave, revision-aware saves, and release retries.
- Server-authoritative Throw Power training and EXP rollover.
- Server-side throwing validation, bait attraction, wildlife reservation, catch battle, and catch reward.
- Animal inventory/discovery snapshot and canonical profile reconciliation.
- Initial Green Meadow roster, five rods, fifteen universal baits, and ten training equipment definitions.
- Initial mobile-first HUD and collection/shop interactions.

### Confirmed missing or incomplete
- Sanctuary ownership, animal placement/removal, Sanctuary presentation, and income calculation.
- Offline income timestamps, elapsed-time calculation, caps, and claim flow.
- AFK/Idle Fishing session lifecycle, auto-catch rules, server validation, UI, and persistence.
- Catch EXP reward and a separate player-level progression track.
- Full rarity roster beyond the six current code tiers.
- The planned 20-area world, area routing, habitat-specific spawn zones, Secret/Mythical per area, and ten Apex species/encounters.
- Complete mount, quest, NPC, weather, social, and live-world systems.
- Full launch economy and cross-system balancing.

### Important technical observations
- `GameConfig.DataVersion` is currently 1. Any new persistent fields require a deliberate, backward-compatible reconciliation/migration.
- The current catch completion awards Cash but does not award EXP.
- Training EXP is currently consumed to increase Throw Power; it is not a separate player-level EXP track.
- Current rarity definitions contain Common, Uncommon, Rare, Epic, Legendary, and Mythical only.
- Current animal records store size but do not yet persist mutation, area, or other planned creature metadata.
- Current Sanctuary/offline income cannot be enabled safely by merely adding a periodic Cash loop; ownership, placement eligibility, claim caps, duplicate prevention, and timestamps must be designed together.
- Current encounter code is built around the active fishing battle. Idle Fishing must be a separate server-controlled mode and must never let the client submit animal IDs, rarity, success, or rewards.

## 2. AFK system contract

### A. Sanctuary Offline Income
Purpose: reward long-term collection and Sanctuary building, not inventory hoarding.

Rules:
1. Only animals explicitly placed in the player's Sanctuary generate income.
2. Animals in inventory, mounts, or active AFK Fishing results do not generate Sanctuary income until placed.
3. Each placed animal contributes using its canonical server-side species value and approved income modifiers.
4. Income accrues from a saved server timestamp, not a client clock.
5. Offline accrual has a configurable cap and a maximum claimable amount.
6. Claiming is atomic: calculate elapsed eligible time, cap it, grant once, advance the timestamp, and mark the profile dirty.
7. Removing or moving an animal cannot duplicate accrued income.
8. Offline income must not be claimable repeatedly by reconnecting or changing servers.
9. The first implementation should use a conservative cap and tune it from economy simulation before launch.
10. Sanctuary placement capacity and upgrade costs must be balanced against expected income.

### B. Idle Fishing (AFK while connected)
Purpose: provide a relaxed, lower-yield activity while the player remains in the experience.

Rules:
1. The player must explicitly activate Idle Fishing at a valid Fishing Spot.
2. The server validates the spot, current area, equipped rod/bait, profile, character state, and session cooldown.
3. The server runs bounded fishing cycles; the client cannot choose a species, rarity, size, mutation, or reward.
4. Idle Fishing uses a reduced reward profile compared with active fishing and does not award active battle mastery or perfect-play bonuses.
5. It may award only the ordinary area-eligible pool. Secret, Apex, World Encounter, and other manually skill-gated rewards are excluded from unattended cycles.
6. Mythical eligibility should be separately tuned; the safe launch default is disabled for Idle Fishing until simulation proves it does not undermine discovery.
7. Each cycle has a server-side duration and a per-session limit. A session ends on leaving the spot, moving too far, dying, changing area, inventory full, profile loss, or server shutdown.
8. A session must not run while the player is in an active catch battle, training interaction, or another mutually exclusive activity.
9. Catch records are created through the same canonical collection validation as active catches.
10. All cycle results and Cash/EXP rewards are server-authoritative and idempotent.
11. No paid multiplier, gamepass, or Developer Product may increase Idle Fishing rarity or bypass its limits.
12. The client displays session status and server-confirmed results only.

### C. AFK and economy relationship
- Sanctuary Offline Income grants Cash only.
- Idle Fishing grants eligible animal records and reduced progression rewards while connected.
- Neither system should outperform active play on a per-minute basis.
- The two systems must be simulated together with animal sell/placement values, upgrade prices, collection capacity, and expected playtime.
- AFK systems are convenience/relaxation features, not substitutes for playing the core loop.

## 3. World and progression balancing contract

### Progression tracks must remain distinct
- Player Level: broad adventure progression, quest/area eligibility, and long-term milestones.
- Throw Power: trained throwing capability and maximum reachable distance.
- Rod: fishing-control statistics and equipment identity.
- Mount: travel statistics and mount-specific progression.
- Collection/Research: discovery completion and knowledge rewards.

Do not consume the same EXP pool for unrelated tracks without a deliberate reason. Training EXP currently belongs to Throw Power progression; Player Level requires a separate persisted field and reward curve.

### World gating
- Area access should combine Player Level, Throw Power, and where appropriate Rod Tier.
- Do not require a flying/swimming mount to enter an area.
- Every area must have a reachable route for the player's available travel capabilities.
- Earlier areas must remain relevant through discoveries, quests, materials, weather, and special encounters.
- A higher area must not invalidate all lower-area equipment immediately.

### Reward hierarchy
- Active fishing is the best route for skill-based catch throughput and rare discovery.
- Quests and exploration provide reliable progression so players are not blocked by random drops.
- Idle Fishing is lower-yield and excludes special encounter rewards.
- Sanctuary income is predictable, capped, and lower-impact than active progression.
- Cosmetic monetization must not alter these reward rates.

### Balancing process
For each area and system, record:
- Expected player level and Throw Power range.
- Expected rod and bait progression.
- Eligible animal rarity pool and weights.
- Catch difficulty and average attempt duration.
- Cash and EXP per minute for active play, quests, Idle Fishing, and Sanctuary.
- Material and upgrade costs.
- Estimated time to next meaningful milestone.
- Mobile performance budget and maximum concurrent wildlife/FX.

Run economy simulations across new, average, and highly active players before locking final numbers. Initial numbers in code are prototype values, not validated balance.

## 4. Required implementation sequence

1. Complete the source audit and correct roadmap status.
2. Define separate Player Level EXP and Throw Power EXP contracts, then migrate profiles safely.
3. Complete Animal metadata and catch reward pipeline, including canonical size/mutation/area data.
4. Implement Sanctuary ownership, placement, capacity, and safe income accrual.
5. Implement Idle Fishing as a separate server-authoritative session service.
6. Add UI and mobile/PC controls for both systems.
7. Simulate combined economy and adjust values.
8. Add automated/source-level regression checks and complete Roblox Studio tests.
9. Only then mark these systems complete.

## 5. Launch acceptance checklist

- [ ] Legacy profile loads without losing Cash, EXP, Throw Power, inventory, or discoveries.
- [ ] New Player Level fields migrate safely and do not overwrite Throw Power progression.
- [ ] Catch EXP is awarded exactly once and synchronizes to the profile/UI.
- [x] Sanctuary income is generated only by placed animals.
- [x] Offline income cap and timestamps are server-authoritative in source.
- [ ] Rejoin/reconnect/server hopping cannot duplicate offline claims (requires Studio multi-server verification).
- [ ] Sanctuary animal move/remove operations cannot duplicate or erase valid accrued income.
- [x] Idle Fishing only starts at configured area spot parts.
- [x] Idle Fishing cannot overlap active encounters or invalid player states in server validation.
- [x] Idle Fishing cycle limits and reward reductions are enforced on the server.
- [x] Idle Fishing rarity allowlist excludes Mythical and all special encounter categories.
- [ ] Inventory-full, death, movement, area change, disconnect, and server shutdown clean up sessions safely.
- [ ] Remote spam and malformed requests do not create extra cycles or rewards.
- [ ] Combined active, idle, quest, and Sanctuary economy simulations pass.
- [ ] Roblox Studio single-player and multiplayer tests pass.
- [ ] Low-end mobile performance is acceptable.

## 6. Completion policy

A feature is not complete because its design document or source code exists. It is complete only after implementation, migration review, regression checks, and Roblox Studio runtime tests pass. Public launch remains blocked until the agreed Launch Version scope is complete and stable.
