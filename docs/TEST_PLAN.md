# Test Plan and Audit Checklist

## Current foundation
- [ ] Rojo project syncs without missing paths.
- [ ] All ModuleScripts require successfully.
- [ ] New player receives exactly one default profile.
- [ ] Returning player data is preserved.
- [ ] Failed DataStore load does not create a blank profile.
- [ ] Save works on leave and server shutdown.
- [ ] Concurrent save attempts do not overwrite newer session data.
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

## Attraction and catching (future)
- [ ] Every bait can attract every species.
- [ ] Attraction modifiers affect attraction only, not species eligibility.
- [ ] Animal rarity and size are rolled independently.
- [ ] Client cannot claim a catch or choose rewards.
- [ ] Catch attempt expires and cannot be replayed.
- [ ] Server validates encounter ownership and distance.

## Economy and inventory (future)
- [ ] Purchases validate price and balance server-side.
- [ ] Duplicate remote requests cannot duplicate rewards.
- [ ] Inventory updates are atomic.
- [ ] Passive income has caps and clear balancing.
- [ ] Trading remains unavailable until anti-duplication tests pass.

## Release gates
- [ ] Studio multiplayer tests pass.
- [ ] Mobile controls are usable on a small screen.
- [ ] PC and tablet layouts work.
- [ ] DataStore load/save and shutdown tests pass.
- [ ] RemoteEvent exploit attempts are rejected.
- [ ] Performance is acceptable with multiple animals and players.
- [ ] Economy and progression are playtested.
- [ ] Closed beta feedback is addressed before public release.
