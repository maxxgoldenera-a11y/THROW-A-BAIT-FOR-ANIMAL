# Game Design — THROW A BAIT FOR ANIMAL

## Player fantasy
Players become skilled animal bait throwers and collectors. They train their strength, improve their rod and bait, discover fantasy creatures, and build a collection of remarkable animals.

## Core loop
Train → Equip Bait → Throw → Attract → Catch → Collect → Earn → Upgrade → Explore.

## Throwing and Luck
- Throw Power contributes to the maximum achievable distance.
- Charge/timing should influence the throw result.
- Luck is derived from measured server-side throw distance, equipped bait modifiers, and rod modifiers.
- Longer throws improve the Luck contribution, but never guarantee a high-rarity animal.
- Perfect Throw may be added as a skill bonus after the basic throw is stable.

## Bait rules
- All bait types are universal and may attract every animal.
- AttractionPower and AttractionRange influence attraction strength/range.
- LuckBonus is a modifier, not a species or rarity guarantee.
- Bait is obtained through progression or shops; there is no crafting system.

## Catch battle
The catch sequence should be an original skill challenge inspired by the broad idea of fishing battles:
- An animal has a movement pattern and difficulty profile.
- The player controls a moving catch indicator or timing bar.
- Successful control builds catch progress; mistakes reduce it.
- Rod Control, Resilience, and ReelSpeed influence the challenge.
- The server validates the final result and awards the animal.
- Do not reproduce another game's UI, assets, exact values, or animation.

## Animal data
- Each species has a base rarity and area.
- Size is rolled independently from rarity.
- Size ranges and mutation chances must be server-side.
- The Animal Index records first discoveries and useful size/mutation records.
- Common animals can still roll unusually large sizes.

## Progression
- Throw Power training improves throwing capability.
- Rods provide Luck, Control, Resilience, and ReelSpeed modifiers.
- Bait upgrades improve universal attraction stats.
- Area unlocks should follow meaningful progression rather than paid skips.

## Content direction
- Bright, colorful, stylized fantasy environments.
- Fantasy-only creatures and settings.
- 20 planned areas and 200 planned base species are long-term content targets, not current implemented content.
- Apex and Massive are special creature categories to design after the base collection and catch systems work.

## Economy and monetization guardrails
- Avoid inflation and runaway passive income.
- Paid items must not guarantee rare creatures.
- Starter Pack Egg is only a paid bundle component; there is no regular egg shop/hatching loop.
- Trading stays disabled until duplication prevention, transaction atomicity, rollback, and scam safeguards are implemented.
- Do not add EXP potions or reset items unless the design is explicitly revisited.

## Features still awaiting implementation
Attraction AI, catch battle, inventory capacity/equipment flows, animal income/sanctuary, mutations, evolution, Apex/Massive encounters, quests, events, social systems, UI, and world construction.

## Designated throwing and landing zones
- Players may only throw while standing on an authored ThrowingPlatform for the current area.
- Each area has a designated LandingSurface. A throw is valid only when the server raycast hits that surface; arbitrary terrain, walls, water, and off-map positions are not valid landing targets.
- Landing is not a fixed point. The player's aim selects a point on the permitted surface, while server-calculated Throw Power and charge determine the maximum reachable distance.
- Higher Throw Power expands the reachable portion of the landing surface. It must not teleport bait to a fixed far point or increase Luck without a correspondingly longer measured throw.
- Luck uses the measured distance from the server's throw origin to the confirmed landing position, plus equipped bait and rod modifiers.
- Every area will need its own authored ThrowingPlatform and LandingSurface; the server must fail closed when these map parts are missing.
