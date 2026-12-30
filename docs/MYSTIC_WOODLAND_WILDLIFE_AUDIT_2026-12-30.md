# Mystic Woodland Wildlife Implementation Audit — 2026-12-30

## Scope
Source-level review of the approved Mystic Woodland wildlife roster, habitat placement, procedural model setup, area spawn configuration, and current gameplay gates. This is not a Roblox Studio runtime test.

## Verified
- Canonical roster contains exactly 12 Mystic Woodland entries: 10 ordinary species, one Mythical, and one Secret.
- Rarity allocation matches the approved roster.
- Every roster entry has a habitat assignment, movement profile, and model color.
- Five habitat-local spawn regions are within the 500x480 Mystic Woodland wildlife volume and align with the corresponding blockout subzones.
- Naturalist Research Camp is not used as a wildlife spawn habitat.
- Mystic Woodland has its own spawn-zone name and population cap of eight.
- Spawn candidate selection filters by canonical AreaId, preventing Enchanted Meadow species from entering the Mystic Woodland pool.
- Secret has zero ordinary spawn weight; Hollow Wisp is registered but cannot appear through ordinary weighted spawning.
- Mystic Woodland's ambient wildlife roster is enabled in its own spawn volume for exploration/presentation, but the area remains non-playable; throwing, encounters, Idle Fishing, and travel stay blocked by server-side playability checks.
- The existing Enchanted Meadow roster and its habitat mapping were not changed by the Mystic Woodland roster work.
- GitHub Actions runs the new source-level wildlife validator and Rojo build successfully.

## Integration blockers before Mystic Woodland can become playable
1. ThrowingService now resolves platforms and landing surfaces by the player's server-resolved area ID, retaining the legacy `GreenMeadow` folder mapping for Enchanted Meadow.
2. EncounterService now accepts any server-registered playable area instead of hard-coding the starting area. Server playability checks remain mandatory.
3. Mystic Woodland still needs its own throwing platform and landing surface, plus any required fishing/idle spots and their server-side validation.
4. Area travel must remain disabled for Mystic Woodland until all gameplay dependencies and spawn geometry are validated together.
5. Hollow Wisp requires a dedicated special-encounter trigger/eligibility flow. Do not enable Secret in the ordinary rarity-weight table.
6. The generated map and spawn-zone instances are created by Studio-only builders. A Rojo build artifact does not prove these instances have been generated and saved into a playable place.
7. Roblox Studio runtime checks are still required for model appearance, ground placement, collisions, movement boundaries, attraction, catch flow, and low-end mobile performance.

## Validation added
`tools/validate_wildlife_rosters.py` runs in GitHub Actions before the Rojo build. It checks roster membership/counts, rarity allocation, habitat coverage, movement and color coverage across all currently authored species, model PrimaryPart setup, per-area spawn isolation/population caps, spawn-volume bounds, Secret spawn gating, and the non-playable/starting-area encounter guards.

## Result
Source-level implementation and CI validation: **PASS**. Multi-area throwing/encounter routing is area-ID based while preserving the server playability gate.
Roblox Studio runtime and gameplay validation: **PENDING**.
Mystic Woodland playable status: **NOT ENABLED**.
