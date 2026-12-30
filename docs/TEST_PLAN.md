# Test Plan and Audit Checklist

## Current foundation
- [x] GitHub Actions Rojo build completes and produces the `.rbxlx` artifact, including Sanctuary, Idle Fishing, and mutation modules.
- [ ] Live Rojo plugin sync inside Roblox Studio completes without missing paths.
- [ ] All ModuleScripts require successfully.
- [ ] New player receives exactly one default profile.
- [ ] Returning player data is preserved.
- [ ] Failed DataStore load does not create a blank profile.
- [ ] Save works on leave and server shutdown.
- [ ] Same-server save calls are serialized per Player instance; verify a second save is not falsely reported as completed while the first is running.
- [ ] Mutations made during an in-flight autosave are persisted by the next save or release save.
- [ ] A second server cannot acquire a profile while its 120-second lease is active.
- [ ] An expired lease can be acquired by a new server.
- [ ] Heartbeat refreshes the lease before expiry without overwriting profile fields.
- [ ] A server that no longer owns the lock cannot save or overwrite the current profile.
- [ ] Successful release saves the latest revision and removes only its own lock.
- [ ] Failed saves retain the local session and do not falsely release ownership.
- [ ] Simultaneous load attempts, heartbeat/save overlap, disconnect during load, and shutdown are tested across two Studio servers.
- [ ] Training rejects unknown equipment IDs.
- [ ] Training rejects equipment above the player's Throw Power.
- [ ] Training cooldown is enforced on the server.
- [ ] EXP overflow is preserved across multiple level-ups.
- [ ] Leaderstats match the server profile.

## Throwing
- [ ] Reject malformed direction and charge payloads.
- [ ] Reject zero-length and non-finite vectors.
- [ ] Clamp charge to the permitted range.
- [ ] Enforce server cooldown.
- [ ] Calculate distance from server-owned progression and bounded input.
- [ ] Luck increases with distance but remains bounded.
- [ ] Bait and rod bonuses are applied without guaranteeing rarity.
- [ ] Throw cannot be used while character/profile is unavailable.

## Attraction and catching
- [ ] Every bait can attract every species.
- [ ] Attraction modifiers affect attraction only, not species eligibility.
- [ ] Animal rarity and size are rolled independently.
- [ ] Client cannot claim a catch or choose rewards.
- [ ] Catch attempt expires and cannot be replayed.
- [ ] Server validates the player's active encounter and uses only the reserved server-owned wildlife instance; no client-supplied animal ID or reward is accepted.

## Economy and inventory
- RequestInventory returns a filtered snapshot and is rate-limited.
- Inventory snapshot contains no mutable reference to the live server profile.
- Collection capacity is enforced by the shared configuration.
- Successful catch sends a fresh inventory/discovery snapshot.
- Invalid animal definitions cannot create collection records.

## Economy (future)
- [ ] Purchases validate price and balance server-side.
- [ ] Duplicate remote requests cannot duplicate rewards.
- [ ] Inventory updates are atomic.
- [ ] Passive income has caps and clear balancing.
- [ ] Trading remains unavailable until anti-duplication tests pass.

## Client HUD and interaction
- [ ] Charge control works with touch and mouse input.
- [ ] Only the same InputObject that began charging can release a throw.
- [ ] Releasing a second finger does not trigger or interrupt the active throw charge.
- [ ] Losing window focus cancels charge and resets the charge indicator.
- [ ] Throw request uses camera aim and server rejects invalid payloads.
- [ ] Every throw request, including malformed payloads, is covered by the server cooldown.
- [ ] Catch target updates remain responsive without excessive remote traffic.
- [ ] Tapping the catch bar sends a normalized position.
- [ ] Training button selects only equipment unlocked by current Throw Power.
- [ ] Training cooldown and EXP updates display correctly.
- [ ] Inventory and Animal Index render server snapshots only.
- [ ] Collection UI remains usable on narrow mobile screens.

## Release gates
- [ ] Studio multiplayer tests pass.
- [ ] Mobile controls are usable on a small screen.
- [ ] PC and tablet layouts work.
- [ ] DataStore load/save and shutdown tests pass.
- [ ] RemoteEvent exploit attempts are rejected.
- [ ] Performance is acceptable with multiple animals and players.
- [ ] Economy and progression are playtested.
- [ ] Closed beta feedback is addressed before public release.


## Encounter and catch battle (new scaffold)
- Confirm a player can have no more than one active encounter.
- Confirm a new throw during an active encounter does not replace the existing encounter.
- Confirm rarity selection is server-side and Luck never forces a rarity.
- Confirm invalid, NaN, infinite, and out-of-range catch indicator values are ignored.
- Confirm catch actions are rate-limited and battle timeout clears the encounter.
- Confirm a successful catch creates one server-owned inventory record and updates Cash.
- Confirm size is rolled independently from rarity.
- Confirm player departure clears encounter state and temporary visuals.
- Confirm full inventory prevents additional catches.
- Run all tests in a separate Studio test experience before treating this scaffold as playable.

## Shop and equipment
- [ ] New players own Basic Berry and Wooden Rod only.
- [ ] Players can buy each bait or rod only once.
- [ ] Server rejects unknown item IDs and malformed purchase requests.
- [ ] Server rejects purchases when Cash is insufficient.
- [ ] Cash is deducted exactly once and leaderstats stay synchronized.
- [ ] Players can equip only items they own.
- [ ] Client cannot submit custom prices or equipment stats.
- [ ] Equipped bait and rod persist after leaving and rejoining.
- [ ] Throwing and catch battle use the currently equipped bait and rod.
- [ ] Shop remains usable on narrow mobile screens.

## Bait attraction modifiers
- [ ] Basic Berry has the baseline attraction chance and radius.
- [ ] Higher AttractionPower increases the chance an animal notices bait.
- [ ] Higher AttractionRange increases effective attraction radius and shortens arrival time.
- [ ] Every bait can still attract every species; no species filter is introduced.
- [ ] Attraction failure clears the encounter and permits a later throw.
- [ ] Attraction modifiers do not directly increase rarity selection or animal size.
- [ ] Client cannot submit or modify attraction stats.
- [ ] Switching bait changes the next throw's server-calculated attraction values.


## Wild animal spawning and attraction
- [ ] Create `Workspace/AnimalSpawnZones/GreenMeadowSpawnZone` as a BasePart and verify wildlife appears only inside its bounds.
- [ ] Verify the server maintains no more than the configured number of Green Meadow animals.
- [ ] Verify spawned animals have valid AnimalId, AreaId, and Rarity attributes.
- [ ] Verify wandering remains inside the spawn zone.
- [ ] Verify a throw only detects unreserved animals within the server-calculated attraction radius.
- [ ] Verify animals outside the radius cannot be selected.
- [ ] Verify bait range changes detection radius but does not restrict species.
- [ ] Verify Luck changes weighted selection among nearby animals, without guaranteeing rarity.
- [ ] Verify one wild animal cannot be reserved by two simultaneous encounters.
- [ ] Verify a failed/expired encounter releases the reserved animal.
- [ ] Verify a successful catch consumes exactly the reserved wild animal.
- [ ] Verify the spawner replenishes consumed animals without exceeding the configured cap.
- [ ] Verify no wildlife spawns when the configured spawn zone is missing.
- [ ] Run multiplayer and performance tests in Roblox Studio.


## Procedural animal models
- [ ] Verify all 12 Green Meadow species build a Model with a valid PrimaryPart.
- [ ] Verify each model exposes the correct AnimalId, AreaId, Rarity, and Reserved attributes.
- [ ] Verify all visual parts are anchored, non-collidable, and non-queryable.
- [ ] Verify species silhouettes (ears, beaks, tails, wings, spines, or antlers) are present where expected.
- [ ] Verify name labels remain readable and do not obstruct the animal.
- [ ] Verify model pivots and wandering keep the full animal inside the spawn zone.
- [ ] Verify spawn zones smaller than 8×8 studs are rejected safely.
- [ ] Verify model movement stops after reservation and resumes after release.
- [ ] Profile server and client performance with the full eight-animal population.


## Procedural wildlife animation
- [ ] Verify idle breathing/bobbing stays subtle and returns to the exact base pivot.
- [ ] Verify walking bob follows the tweened path without leaving the spawn zone.
- [ ] Verify a reserved animal performs one short attraction reaction.
- [ ] Verify reservation stops normal wandering and releasing returns its animation state to Idle.
- [ ] Verify animation tasks stop cleanly when an animal is consumed or removed.
- [ ] Profile animation update cost with the configured maximum wildlife population.


## Bait attraction visual feedback
- [ ] Verify the local beacon appears at the server-confirmed bait landing position.
- [ ] Verify pulsing rings remain flat on varied terrain and are visible without blocking the animal.
- [ ] Verify attraction visuals clear when an animal encounter begins, ends, or the lifetime expires.
- [ ] Verify an older cleanup timer cannot remove visuals belonging to a newer throw.
- [ ] Verify visual effects are client-only and do not affect server attraction radius, selection, or catch outcomes.
- [ ] Profile effect rendering on low-end mobile devices.


## Animal attraction behavior
- [ ] Nearby unreserved animals show an attraction highlight whose color matches their rarity (Common gray, Uncommon green, Rare blue, Epic purple, Legendary gold, Mythical pink).
- [ ] Animals outside the server-calculated attraction radius do not show attraction feedback.
- [ ] Attraction feedback is cleared when the encounter starts, fails, times out, or the player leaves.
- [ ] Overlapping players cannot clear another player's attraction highlight.
- [ ] Reserved animals retain their catch reaction until released or consumed.
- [ ] Attraction highlights do not change species eligibility, rarity weights, size rolls, or catch rewards.
- [ ] Verify highlight readability and rendering cost on low-end mobile devices in Roblox Studio.


## Animal attraction movement
- [ ] Only unreserved animals inside the server-calculated bait radius approach the bait.
- [ ] Approach destinations are clamped to the configured spawn-zone bounds, including rotated zones.
- [ ] Wandering pauses while an animal has an active attraction token.
- [ ] Animals tagged by another player's attraction token cannot be selected for this encounter.
- [ ] Animals return to their original pivot when attraction ends or fails.
- [ ] Reservation and catch battle stop competing movement tasks.
- [ ] Animals outside the spawn zone are never pulled toward bait.
- [ ] Verify approach speed, spacing, and visual quality with multiple animals in Roblox Studio.


## Animal movement personalities
- [ ] Verify all 12 Green Meadow species receive a configured MovementPersonality attribute.
- [ ] Verify Rabbit, Squirrel, Fox, and SpiritWolf move faster than slow species such as Bear, Hedgehog, and Owl.
- [ ] Verify each species uses its own wander radius and idle interval.
- [ ] Verify approach speed varies by species while every destination remains clamped to the spawn zone.
- [ ] Verify movement personality does not alter rarity, candidate weights, species eligibility, size rolls, or catch rewards.
- [ ] Verify unknown future animal IDs use the balanced fallback profile.
- [ ] Compare movement readability and server performance with the full wildlife population in Roblox Studio.


## Encounter cleanup race regression
- [ ] If an animal is released while its short attraction reaction is playing, it must not snap back to a stale pivot after cleanup.
- [ ] If an animal is consumed during its attraction reaction, the reaction task must stop without recreating or moving the removed model.
- [ ] Releasing an animal restores its original spawn pivot exactly once and resumes wandering without duplicate movement loops.


## Player profile validation
- [ ] Negative, fractional, NaN, infinite, and oversized Cash/EXP/Throw Power values are normalized safely.
- [ ] Unknown bait and rod IDs are removed from inventories.
- [ ] Starter bait and rod remain owned after reconciliation.
- [ ] Equipped bait/rod that is not owned falls back to starter equipment.
- [ ] Duplicate or malformed animal records are excluded without exceeding collection capacity.
- [ ] Valid owned animal records restore matching known-species discovery flags.
- [ ] A profile with a future DataVersion is rejected and is never overwritten by this server version.
- [ ] Legacy profiles from the current schema retain valid progress after reconciliation.


## Profile revision / autosave regression tests

- [ ] Start an autosave and cause a profile mutation while the DataStore request is yielding; verify the save performs a follow-up pass and persists the newer revision.
- [ ] Mutate the profile during each bounded save pass; verify `Save` does not report success while the current revision remains newer than the saved revision.
- [ ] Verify training EXP / ThrowPower, bait and rod purchases, equipment selection, animal inventory / discovery, and catch Cash rewards each mark the profile dirty.
- [ ] Verify a failed save leaves the profile session available for release retries and does not clear revision tracking.
- [ ] Verify successful release clears the session and its revision tracking only after the latest revision is saved.
- [ ] Test DataStore throttling, lease heartbeat failures, lease expiry, server shutdown, and two-server concurrent sessions. Confirm that the lock never permits an older session to overwrite a newer owner's profile.

These tests require Roblox Studio with API access enabled and DataStore test configuration; they have not been run in this repository environment.


## Disconnect release retry regression tests
- [ ] Force the final save to fail during PlayerRemoving; verify the profile remains in memory and is queued for retry.
- [ ] Restore DataStore availability; verify the retry worker saves the latest revision and removes only the matching session lock.
- [ ] Force lock removal to fail after a successful save; verify the worker retries lock removal without losing the profile.
- [ ] Change lock ownership from a second server; verify the old server clears its local session and never writes over the new owner.
- [ ] Verify retry tasks do not overlap an active Release and stop once local session state is cleared.
- [ ] Verify BindToClose remains bounded and document that retries cannot outlive server termination.

- [ ] Disconnect while `DataService:Load` is still yielding; verify `Release` does not enqueue a nonexistent profile and the load path removes any lease it acquired.


## Wildlife attraction cleanup regression
- [ ] Begin attraction while an animal is in its idle wait; end attraction before the idle loop exits; verify the animal resumes wandering after the old loop releases its guard.
- [ ] Begin attraction while an animal is walking; end attraction before the movement tween completes; verify no stale movement overwrites the restored origin and exactly one wander loop remains active.
- [ ] Release a reserved animal after attraction cleanup; verify it returns to wandering without duplicate loops.
- [ ] Consume an attracted animal; verify no movement task recreates or pivots the destroyed model.
- [ ] Verify an animal reserved by one encounter cannot be selected by another token and is consumed at most once.


## Cinematic throw and capture presentation
- [ ] Throw camera follows the locally rendered bait arc and ends focused on the server-confirmed landing position.
- [ ] Camera switches smoothly to the reserved animal when BattleStarted arrives.
- [ ] Camera returns to the character after catch success, escape, timeout, or inventory-full response.
- [ ] Camera return is cancelled if a newer cinematic sequence begins.
- [ ] Capture orb uses the caught animal's server-provided AnimalId, display name, and rarity; it does not create or grant inventory records.
- [ ] Capture visuals remain client-only and clean themselves up after the effect.
- [ ] Verify camera transitions and touch controls on mobile, PC, and tablet in Roblox Studio.
- [ ] Verify camera behavior after character respawn and when the animal model is removed before the client receives the catch event.

## Designated throwing zone and dynamic range
- [ ] Throwing from outside the configured ThrowingPlatform is rejected.
- [ ] Throwing from inside the platform is accepted only when the raycast hits the configured LandingSurface.
- [ ] Aiming at terrain, water, another platform, a wall, or empty space outside the LandingSurface is rejected.
- [ ] Landing position changes with aim direction; it is not a hard-coded point.
- [ ] Increasing Throw Power increases the server-calculated maximum range and allows farther points on a sufficiently large LandingSurface to be reached.
- [ ] Charge affects distance only within the server-defined bounds.
- [ ] Luck uses the measured server-side landing distance, not requested range or client input.
- [ ] Missing zone folders/parts fail closed with a clear user-facing message.
- [ ] Test rotated platform/surface parts and mobile camera aiming in Roblox Studio.


## Remote request rate-limit regression
- [ ] Repeated malformed Training requests are rate-limited before database lookup and do not generate unbounded response traffic.
- [ ] Repeated unknown Training equipment IDs are rate-limited and do not grant EXP or Throw Power.
- [ ] Malformed bait/rod purchase requests are rate-limited before database lookup.
- [ ] Malformed bait/rod equip requests are rate-limited before ownership checks.
- [ ] Valid shop actions still work after the cooldown and deduct Cash exactly once.
- [ ] A player cannot bypass shop cooldown by alternating buy, equip, and shop snapshot requests.
- [ ] Verify rate-limit state is cleared when the player leaves.


## Full universal bait roster
- [ ] Verify all 15 bait IDs exist exactly once and have non-negative prices.
- [ ] Verify every bait has valid AttractionPower, AttractionRange, and LuckBonus values within server clamps.
- [ ] Verify all 15 baits remain universal and can attract every species.
- [ ] Verify every bait can be purchased once, persists after rejoin, and can be equipped.
- [ ] Playtest the price curve and attraction differences before release; source values are not balance-validated.


## Canonical animal profile reconciliation
- [ ] Unknown AnimalId records are discarded during profile load.
- [ ] Saved DisplayName, Rarity, and BaseValue are replaced with canonical AnimalDatabase values.
- [ ] Invalid size multipliers and timestamps are discarded.
- [ ] Duplicate InstanceId values are discarded.
- [ ] Valid known animal records preserve their instance IDs, size rolls, and catch timestamps.


## Sanctuary and offline income (source implementation; Studio verification required)
- [ ] Create a separate test experience with API services enabled; never test migration against production player data.
- [ ] Confirm profile schema v3 loads v1/v2 profiles without changing Cash, Throw Power EXP, rods, baits, animal inventory, or discoveries.
- [ ] Confirm placed animals are removed from normal inventory and cannot appear in both lists after rejoin.
- [ ] Confirm only placed animals generate income; inventory animals do not.
- [ ] Confirm size multiplier changes income only through the server's stored animal record.
- [ ] Confirm income stops at the configured six-hour cap.
- [ ] Confirm repeated claims preserve fractional income and cannot mint extra Cash.
- [ ] Confirm placing/removing an animal settles earned income before changing the earning roster.
- [ ] Confirm collection-full prevents removing an animal from Sanctuary until space is available.
- [ ] Confirm concurrent claim requests, reconnects, and two-server joins cannot duplicate a claim.
- [ ] Confirm malformed InstanceIds and requests for animals not owned/placed are rejected.
- [ ] Confirm Cash leaderstats and saved profile remain synchronized.
- [ ] Verify five-slot capacity and mobile panel interaction on touch.

## Idle Fishing (source implementation; map spot and Studio verification required)
- [ ] Create `Workspace/IdleFishingSpots/GreenMeadow` and place one or more anchored BaseParts at approved safe fishing locations.
- [ ] Confirm starting outside the configured spot radius is rejected.
- [ ] Confirm the client can only send Start/Stop and cannot choose an animal, rarity, size, or reward.
- [ ] Confirm server selects only Green Meadow Common, Uncommon, and Rare species.
- [ ] Confirm Epic, Legendary, Mythical, Secret, Apex, and World Encounter rewards are impossible in Idle Fishing.
- [ ] Confirm each cycle takes at least 90 seconds and a session ends after ten successful cycles.
- [ ] Confirm movement beyond 14 studs, immediate Humanoid.Died, profile loss, inventory full, or an active encounter ends the session.
- [ ] Confirm active throwing and training are blocked while Idle Fishing is active.
- [ ] Confirm Cash reward is 8% of canonical BaseValue and EXP is 25% of normal catch EXP, rounded down with a minimum of one.
- [ ] Confirm every idle catch uses the canonical AnimalCollectionService record path.
- [ ] Confirm remote spam, invalid action strings, and repeated Start requests cannot create parallel sessions.
- [ ] Confirm player departure clears the in-memory session and no reward is granted after departure.
- [ ] Verify the button and result text on narrow Android screens, PC, and tablet.

## Animal mutation regression
- [ ] Confirm mutation roll is independent from species rarity and size.
- [ ] Confirm mutation selection is server-side and client cannot submit mutation IDs or multipliers.
- [ ] Confirm legacy animals without a mutation migrate to Normal with multiplier 1.0.
- [ ] Confirm all six mutation weights sum to 1,000 and observed frequencies approach the configured distribution over a large test sample.
- [ ] Confirm mutation multiplier is applied only to Sanctuary income and never modifies catch Cash, EXP, or rarity.
- [ ] Confirm mutated animals retain their original species and rarity.
- [ ] Confirm mutation color and sparkle effect appear on capture without causing mobile performance issues.

## Progression balance regression
- [ ] Confirm each Player Level threshold is an integer and EXP overflow is preserved.
- [ ] Confirm Player Level EXP remains separate from Throw Power training EXP.
- [ ] Confirm level 1 requires 17 EXP, level 50 requires 365 EXP, and level 99 requires 1,193 EXP.
- [ ] Re-run the full 20-area economy simulation when the complete animal roster and quests exist; current Green Meadow weighted catch estimate is not final balance.


## Cross-system integration smoke test

- [ ] Start a clean test place and confirm all ModuleScripts require without errors.
- [ ] Confirm Bootstrap creates every required RemoteEvent before service handlers connect.
- [ ] Confirm each joining player receives one loaded profile and leaderstats match that profile.
- [ ] Confirm `Workspace/AnimalSpawnZones/GreenMeadowSpawnZone` is a valid BasePart and wildlife remains within it.
- [ ] Confirm `Workspace/ThrowingZones/GreenMeadow/ThrowingPlatform` and `LandingSurface` are valid BaseParts and server validation rejects off-platform / invalid landings.
- [ ] Confirm `Workspace/IdleFishingSpots/GreenMeadow` contains at least one explicitly named `IdleFishingSpot` BasePart.
- [ ] Complete the full loop: buy / equip → throw → attraction → catch → collection → Sanctuary place / remove → claim → Idle Fishing → leave / rejoin.
- [ ] Confirm every catch and Idle Fishing cycle creates exactly one unique collection record and one corresponding reward.
- [ ] Confirm character death during attraction or battle ends the encounter, releases the selected animal, and prevents further catch actions.
- [ ] Confirm respawn does not revive the old encounter or leave the wildlife reserved.
- [ ] Confirm placing / removing an animal preserves its InstanceId and never leaves it in both inventory and Sanctuary.
- [ ] Confirm repeated Sanctuary claim requests cannot credit the same interval twice.
- [ ] Confirm all profile mutations persist after rejoin and failed DataStore operations do not report a false save success.
- [ ] Confirm the starter roster mismatch is visible in Studio diagnostics and is resolved only when the approved final roster allocation is authored.

## Explicit runtime evidence log

For each test session record: date, Roblox Studio version, test place / branch, device, player count, test case IDs, expected result, observed result, Output errors / warnings, and pass / fail. Do not mark tests passed from source review or a Rojo build.


## Enchanted Meadow living-world acceptance

- [ ] Confirm EnvironmentService starts once and prints its startup message.
- [ ] Observe a complete 18-minute day/night cycle; verify sunrise, daylight, sunset, and night remain readable.
- [ ] Confirm weather cycles Clear → Cloudy → Misty with gradual transitions and no gameplay-critical visibility loss.
- [ ] Verify Lighting contains only one MeadowAtmosphere and MeadowColorCorrection; Terrain contains no duplicate Clouds object.
- [ ] Confirm MeadowWeather attribute updates after each weather transition.
- [ ] Confirm ambient wildlife spawns in the starter zone, wanders while unreserved, and stops movement safely while reserved/encountered.
- [ ] Profile environment and wildlife on a low-end Android device and PC; record frame time and instance count.
- [ ] Confirm no unexpected Output errors during at least one full weather cycle.


## Enchanted Meadow environmental animation and audio

- [ ] Confirm MeadowPresentationService starts after the generated map exists.
- [ ] Confirm only WindmillRotor rotates; the tower, roof, and surrounding scenery remain stationary.
- [ ] Confirm all eight light canopy parts sway subtly without visible snapping or collision problems.
- [ ] Confirm lake and river transparency shimmer is subtle and does not affect gameplay visibility.
- [ ] Confirm birdsong is spatially audible near the Great Meadow Tree and fades with distance.
- [ ] Confirm wind/leaves ambience is spatially audible in the outer meadow and its volume responds to Clear, Cloudy, and Misty weather.
- [ ] Confirm flowing-water ambience is spatially audible near Whispering River.
- [ ] Confirm all three Creator Store audio assets load for this experience without permission or moderation errors.
- [ ] Check sound looping for audible gaps/clicks and adjust or replace any unsuitable asset.
- [ ] Test ambience at default, low, and muted device volume; confirm no sound is excessively loud or intrusive.
- [ ] Profile on a low-end Android device and PC; confirm animation/audio do not cause noticeable frame drops.

## Habitat-aware wildlife behavior

- [ ] Confirm each spawned animal receives `HabitatZone` and `ActivityState` attributes.
- [ ] Move animals across the spawn-zone local X boundary and verify their habitat context changes between FlowerHills and MeadowEdge.
- [ ] Confirm Rabbit, Chicken, Squirrel, Hedgehog, Deer, and VerdantStag initially spawn in FlowerHills; confirm Duck, Frog, Owl, Fox, Bear, and SpiritWolf initially spawn in MeadowEdge.
- [ ] Confirm ambient wandering remains inside each animal's assigned habitat half, including when the spawn zone is rotated.
- [ ] Confirm the habitat-specific spawn placement does not alter rarity-tier weights or total wildlife population.
- [ ] Observe Owl and Fox activity during day and night; verify daytime resting modifiers and nighttime active modifiers.
- [ ] Observe Rabbit and Squirrel around dawn/dusk and at night; verify activity and movement pacing change as configured.
- [ ] Observe Deer and VerdantStag at dawn/dusk and night; verify grazing/resting context changes without affecting encounter eligibility.
- [ ] Change weather through Clear, Cloudy, and Misty; verify movement pacing responds smoothly at the next ambient movement cycle.
- [ ] Confirm behavior modifiers only affect idle duration, wander radius, and ambient walking speed.
- [ ] Confirm spawn weights, rarity, species eligibility, attraction radius, encounter selection, size rolls, rewards, and progression remain unchanged.
- [ ] Confirm attraction tokens, reservations, encounter cleanup, and wildlife release still interrupt ambient behavior safely.
- [ ] Profile the full configured wildlife population on low-end Android and PC; check for task leaks, movement conflicts, and frame/server-time regressions.
- [ ] Record visual results in Roblox Studio; source changes and Rojo builds alone do not count as runtime acceptance.


## Mystic Woodland Studio blockout
- [ ] Confirm the Studio-only builder creates `Workspace/MysticWoodland_Generated` once and skips on subsequent runs.
- [ ] Confirm the generated landmass visually joins the Enchanted Meadow landmass without a gap or severe overlap seam.
- [ ] Confirm Ancient Tree Grove, Whispering River, Moonlit Waterfall, Forgotten Ruins, Hidden Cave, and Naturalist Research Camp are present.
- [ ] Walk every path segment and verify river stepping stones are traversable.
- [ ] Verify waterfall geometry, cave opening, ruin walls, and camp props have safe collisions.
- [ ] Verify glowing mushrooms and firefly lights do not obscure players or cause unacceptable mobile performance cost.
- [ ] Confirm the builder does not alter or replace Enchanted Meadow or existing Workspace content.
- [ ] Confirm Mystic Woodland remains exploration-only; no current GreenMeadow gameplay service accidentally spawns wildlife or enables throws there.
- [ ] Record Studio version, device, screenshots, Output warnings/errors, and pass/fail evidence before accepting the blockout.


## Multi-Area runtime registry
- [ ] Confirm `AreaService` reports the Enchanted Meadow runtime registration and its Playable state.
- [ ] Confirm Mystic Woodland is spatially registered but remains non-playable.
- [ ] Confirm areas without an `AreaRuntime/<AreaId>/AreaBounds` part are not spatially registered.
- [ ] Confirm `GetAreaAtPosition` resolves positions inside each registered bounds volume.
- [ ] Confirm positions outside every registered bounds volume return no area.
- [ ] Confirm overlapping bounds resolve to the nearest bounds center, with area order as deterministic tie-breaker.
- [ ] Confirm missing or false Playable attributes never enable gameplay.
- [ ] Confirm area metadata lookup rejects unknown IDs.
- [ ] Confirm existing GreenMeadow throwing, encounter, wildlife, and Idle Fishing behavior remains unchanged.
- [ ] Confirm Mystic Woodland cannot start gameplay until its roster and per-area service dependencies are implemented.
- [ ] Record Studio Output registry summary and any warnings/errors.

- [ ] Confirm ThrowingService resolves the player's area on the server and rejects positions outside registered playable bounds.
- [ ] Confirm ThrowingService passes the resolved AreaId into EncounterService.
- [ ] Confirm EncounterService stores the area ID and uses it for attraction and nearby-animal selection.
- [ ] Confirm EncounterService rejects unknown, unregistered, non-playable, or currently unsupported area IDs.
- [ ] Confirm Idle Fishing chooses only animals assigned to the session's area.
- [ ] Confirm Idle Fishing stops if the player leaves the playable area or enters a different area during a session.
- [ ] Confirm Enchanted Meadow still uses the legacy GreenMeadow throwing and Idle Fishing folders without changing existing reward behavior.
- [ ] Confirm Mystic Woodland remains blocked from throwing, encounters, and Idle Fishing while Playable=false.

## Area unlock and travel
- [ ] Confirm new profiles start with only EnchantedMeadow unlocked.
- [ ] Confirm older profiles retain all existing progress and receive the starter unlock during reconciliation.
- [ ] Confirm unknown area IDs and malformed unlock values are discarded during profile sanitization.
- [ ] Confirm client remotes cannot grant an area unlock or directly modify UnlockedAreas.
- [ ] Confirm server-side GrantUnlock rejects unknown areas, unregistered areas, missing profiles, and invalid audit reasons.
- [ ] Confirm GrantUnlock marks the profile dirty and the unlock persists after rejoin.
- [ ] Confirm an unlocked but non-playable area is shown as Unavailable, not Travel.
- [ ] Confirm travel rejects locked, unknown, unregistered, non-playable, and spawn-less destinations.
- [ ] Confirm travel rejects players outside registered playable bounds and characters that are missing or defeated.
- [ ] Confirm valid travel moves the character to the destination AreaSpawn and the area resolver reports the destination.
- [ ] Confirm travel cooldown and remote request rate limits reject rapid repeated requests.
- [ ] Confirm Enchanted Meadow remains the only currently available travel destination.
- [ ] Confirm Mystic Woodland remains unavailable while its Playable attribute is false.
- [ ] Confirm the AREAS panel works on mobile and desktop, and status labels match server responses.
- [ ] Confirm no unlock cash cost, level threshold, or quest requirement is assumed before progression design approval.


## Area-specific wildlife system
- [ ] Confirm WildlifeAreaDatabase defines a separate spawn-zone name, cap, and habitat resolver for each enabled wildlife area.
- [ ] Confirm Enchanted Meadow still spawns only its existing 12-species roster and never exceeds its cap of eight.
- [ ] Confirm Enchanted Meadow rarity-tier weights and species-level weighting remain unchanged after the per-area refactor.
- [ ] Confirm Flower Hills and Meadow Edge species placement remains unchanged.
- [ ] Confirm each animal's AreaId selects the correct spawn volume for ambient wandering, attraction movement, release, and cleanup.
- [ ] Confirm an area cannot select a species whose canonical AnimalDatabase AreaId belongs to another area.
- [ ] Confirm Mystic WoodlandSpawnZone is created under Workspace/AnimalSpawnZones and carries AreaId=MysticWoodland.
- [ ] Confirm Mystic Woodland's authored wildlife roster spawns only inside `MysticWoodlandSpawnZone` while the area remains non-playable; throwing, encounters, Idle Fishing, and travel must still be rejected.
- [ ] Confirm no increase to the global population cap and no changes to catch rewards, rarity, EXP, or encounter selection.
- [ ] Profile both areas after a second roster is enabled; record server time, memory, instance count, and mobile frame performance.


## Mystic Woodland wildlife roster and habitats
- [ ] Confirm exactly ten ordinary Mystic Woodland species and the two registered special entries exist in AnimalDatabase with AreaId=MysticWoodland.
- [ ] Confirm the ten ordinary species have the approved rarity assignments and their preferred habitat assignments.
- [ ] Confirm Mystic Woodland wildlife is enabled and never exceeds its area cap of eight.
- [ ] Confirm every spawned Mystic Woodland animal remains inside its configured habitat-local X/Z bounds during spawn and wandering.
- [ ] Confirm Whispering River, Moonlit Waterfall, Forgotten Ruins, Hidden Cave, and Ancient Tree Grove positions align with the corresponding blockout subzones.
- [ ] Confirm Naturalist Research Camp does not become a primary wildlife spawn habitat.
- [ ] Confirm Hollow Wisp is not selected by ordinary weighted spawning while Secret SpawnWeight remains zero.
- [ ] Confirm Moonveil Stag can only enter ordinary weighted selection through its configured Mythical tier weight.
- [ ] Confirm Enchanted Meadow's original 12 species, spawn weights, habitat placement and cap remain unchanged.
- [ ] Confirm all spawned animals retain their AreaId through attraction, reservation, release and cleanup.
- [ ] Record Studio runtime evidence; a successful Rojo build alone does not validate spawn positions, visuals or behavior.


## Automated source-level wildlife validation
- [x] GitHub Actions validates Mystic Woodland roster count and rarity allocation.
- [x] GitHub Actions validates that every Mystic Woodland species has a habitat, movement profile and model color.
- [x] GitHub Actions validates habitat-local bounds against the 500x480 spawn volume.
- [x] GitHub Actions validates Secret remains disabled for ordinary weighted spawning and Mystic Woodland remains non-playable.
- [ ] Roblox Studio runtime validation remains pending; CI does not simulate Roblox physics, Workspace generation, animal movement or encounters.

## Multi-area throwing and encounter routing
- [x] ThrowingService resolves the throwing platform and landing surface from the player's server-resolved area ID.
- [x] Enchanted Meadow retains the legacy `GreenMeadow` Workspace folder mapping.
- [x] EncounterService accepts server-registered playable area IDs without a hard-coded starting-area restriction.
- [x] Both services retain server-side playability validation.
- [ ] Runtime test a complete throw → attraction → battle → catch loop in a second playable area after its throwing geometry is added.
- [ ] Verify an unplayable area is rejected even if a throwing folder exists there.
