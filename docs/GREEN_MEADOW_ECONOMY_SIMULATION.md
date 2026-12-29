# Green Meadow Economy Simulation — Prototype

Date: 2026-12-29  
Scope: current 12-species Green Meadow source roster only. This is a mathematical model, not measured Roblox playtime.

## Assumptions

- Active catch rarity weights per species: Common 600, Uncommon 260, Rare 105, Epic 28, Legendary 6, Mythical 1.
- Current rarity catch EXP: 8 / 12 / 18 / 28 / 45 / 70.
- Active Cash reward: 25% of species BaseValue.
- Idle Fishing: 90 seconds per cycle, Common/Uncommon/Rare only, 8% BaseValue as Cash, 25% catch EXP rounded down with minimum 1.
- Sanctuary: 5 slots, 1.5% of BaseValue per hour per size multiplier, 6-hour offline cap.
- Active catch duration is modeled at 35–60 seconds per successful catch. Real duration must be measured in Studio.

## Weighted roster results

| Metric | Active pool | Idle pool |
|---|---:|---:|
| Total species weight | 3,193 | 3,130 |
| Expected BaseValue per catch | 37.19 | 30.32 |
| Expected EXP per catch | 10.934 | 2.487 |
| Expected Cash per catch | 9.30 | 2.43 |
| Modeled catch rate | 1/min at 60s to 1.71/min at 35s | 0.667/min |
| Cash per minute | 9.30–15.94 | 1.62 |
| EXP per minute | 10.93–18.74 | 1.66 |

At a 45-second active catch cycle, the model gives approximately 12.40 Cash/min and 14.58 EXP/min. Idle Fishing gives approximately 1.62 Cash/min and 1.66 EXP/min. Active fishing therefore remains about 7.7× higher in Cash and 8.8× higher in EXP at that assumed pace.

## Sanctuary upper-bound example

Five Mythical animals at BaseValue 2,500 and size 1.0 generate 187.5 Cash/hour. At the current maximum rolled size of 1.5, the same five-slot lineup generates 281.25 Cash/hour. Even this extreme lineup is below the modeled active Cash rate at the slow 60-second catch assumption (9.30 Cash/min versus 4.69 Cash/min). It can exceed average Idle Fishing income, which is acceptable because Sanctuary income is passive and capped.

This is an upper-bound scenario, not a typical player expectation. A normal early Sanctuary with five Common animals (average BaseValue 18.75) produces about 1.41 Cash/hour before size modifiers.

## Player Level curve

The integer threshold formula is:

`RequiredEXP(level) = floor(15 + 2 × level + 0.1 × level²)`

- Level 1 → 2: 17 EXP.
- Level 50 → 51: 365 EXP.
- Level 99 → 100: 1,193 EXP.
- Total EXP from level 1 to 100: 44,175.
- At the current active-pool weighted average of 10.934 EXP/catch: approximately 4,041 successful catches.

This is a long-term progression estimate. The full 20-area roster, quests, exploration rewards, future rarity categories, and area gates will change the effective time-to-level. Do not treat the 4,041 figure as a final launch promise.

## Balance decisions for this prototype

- Keep active fishing as the strongest catch and progression route.
- Keep Idle Fishing as a low-yield convenience activity with no Epic+ or special encounter access.
- Keep Sanctuary income capped and based only on placed animals.
- Do not add paid multipliers to any of these reward paths.
- Re-run this simulation after the 200-species roster, mutations, quests, sell rules, and area progression are implemented.

## Not modeled yet

- Mutation weights are Normal 900 / Golden 60 / Crystal 25 / Shadow 10 / Radiant 4 / Celestial 1 (10% total mutation chance). The expected mutation income multiplier is 1.081×. Mutation affects Sanctuary income only; it does not change catch Cash, catch EXP, rarity, or size.
- Animal selling, storage expansion, Sanctuary upgrades, crafting/material sinks.
- Quest EXP/Cash and exploration rewards.
- Full 20-area rarity pools, Secret/Apex encounters, world events.
- Actual catch time, failure rate, player skill, server population, and mobile performance.
