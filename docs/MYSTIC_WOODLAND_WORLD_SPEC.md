# Mystic Woodland — World Build Specification

Status: approved area identity translated into a first-pass Studio blockout. Geometry is generated at runtime in Studio and is not a saved/authored Roblox place asset.

## World identity

Mystic Woodland is Area 2 of the Nature Realm. Its atmosphere is an ancient, quiet forest with soft bioluminescence, moss-covered landmarks, hidden history, and a sense of discovery. It should contrast with the open, welcoming Enchanted Meadow while remaining part of the same connected Nature Realm landmass.

## Canonical subzones

| Subzone | Intended identity |
|---|---|
| Ancient Tree Grove | Tall ancient trees and a distinctive forest skyline. |
| Whispering River | Shallow river route and natural crossing points. |
| Moonlit Waterfall | Waterfall cliff and pool as a scenic landmark. |
| Forgotten Ruins | Weathered stone remains that reward exploration. |
| Hidden Cave | Dark cave entrance and a future discovery destination. |
| Naturalist Research Camp | Small field camp and future research/NPC location. |

## First-pass blockout

The Studio-only builder is `src/ServerScriptService/MysticWoodlandBuilder.server.lua`. It creates `Workspace/MysticWoodland_Generated` once and skips if that folder already exists. It does not edit Enchanted Meadow or any existing Workspace content.

The blockout includes:
- A forest landmass positioned beside and slightly overlapping Enchanted Meadow's landmass.
- Mossy rises, ancient tree silhouettes, and forest floor decoration.
- A shallow river with stepping stones.
- A waterfall cliff, water sheet, and pool.
- Forgotten Ruins with a broken arch and low walls.
- A Hidden Cave entrance facade.
- A Naturalist Research Camp with tents, a board, and supply crates.
- Walkable dirt-path segments, glowing mushrooms, and subtle firefly lights.

## Scope and gameplay limitations

- This is exploration geometry only. It does not add wildlife spawn zones, throwing platforms, Idle Fishing spots, NPC dialogue, quests, cave interiors, collectibles, or area-unlock logic.
- Current gameplay services remain Enchanted Meadow / legacy GreenMeadow-only.
- The builder is Studio-only and runs when the server Script executes in a Studio play session; it does not permanently author geometry into the place file.
- The two landmass blockouts overlap to avoid a deliberate gap, but actual terrain continuity, seams, collision, and navigation must be checked in Studio.
- The waterfall is a simple blockout representation, not a final water simulation.
- Decorative lights and geometry need low-end mobile performance review.

## Acceptance checklist

- [ ] Mystic Woodland appears beside Enchanted Meadow without an unintended gap or severe overlapping seam.
- [ ] The six subzones are recognizable and visually distinct.
- [ ] Walkable routes connect the main exploration spaces.
- [ ] River crossings are traversable and do not trap players.
- [ ] Waterfall pool and sheet are readable and do not block the main path.
- [ ] Ruins and cave entrance have safe collisions and readable openings.
- [ ] Camp props do not obstruct navigation.
- [ ] Glowing mushrooms and firefly lights remain subtle and do not obscure gameplay.
- [ ] Builder skips cleanly when its generated folder already exists.
- [ ] No existing Workspace content is moved, deleted, or overwritten.
- [ ] Mobile performance and visual readability are checked in Roblox Studio.
- [ ] Studio playtest evidence is recorded in `docs/TEST_PLAN.md`.

## Next implementation dependencies

Before Mystic Woodland becomes a playable fishing/collection area, the project needs an approved multi-area runtime architecture: per-area gameplay zones, animal roster selection, spawn caps, encounter validation, area travel/unlock rules, and save-safe player location handling. Do not point current GreenMeadow-only services at this blockout until those dependencies are implemented and tested.
