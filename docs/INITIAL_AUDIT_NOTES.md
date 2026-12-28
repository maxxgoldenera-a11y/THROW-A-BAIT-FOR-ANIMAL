# Initial Engineering Audit Notes

**Project:** THROW A BAIT FOR ANIMAL  
**Scope:** Source foundation review before Roblox Studio integration  
**Status:** Static source review only. No Roblox Studio runtime test has been performed.

## Changes made in this pass

- Added a 60-second server-side autosave loop.
- Added retry attempts when releasing player data.
- Prevented a failed release save from immediately discarding the in-memory session.
- Serialized duplicate player-load requests.
- Made release calls wait for an already-running release operation.
- Made leaderstats setup idempotent.
- Added startup handling for players already connected when Bootstrap starts.
- Preserved server-side validation for training equipment IDs and progression.
- Updated README implementation status and repository tree.

## Known limitations requiring follow-up

1. **Cross-server session locking is not implemented.** A player joining two servers during a network or shutdown edge case could still create competing data sessions.
2. **Save consistency needs deeper review.** A save snapshot can become stale if another service mutates player data while the DataStore request is in flight. A revision/dirty-state strategy or serialized mutation layer should be added before production.
3. **Data schema validation is basic.** Existing values are reconciled by type at the top level, but numeric ranges and nested inventory contents need explicit validation.
4. **Throwing is a scaffold.** The landing marker is placed directly at a calculated point; there is no final ballistic projectile, collision/obstruction handling, or bait consumption policy.
5. **Catch/attraction remotes are placeholders.** They are created by Bootstrap but no catch or attraction service currently owns them.
6. **No client implementation exists yet.** Input, mobile controls, rod/bait visuals, UI, and feedback still need to be authored.
7. **No Studio tests have been run.** Luau runtime behavior, DataStore behavior, RemoteEvent integration, and multiplayer edge cases remain unverified.

## Required test gates before public release

- Test first-time player creation and returning-player load.
- Test simultaneous load attempts and player disconnect during load.
- Test autosave, failed-save retry, shutdown save, and server restart.
- Test malformed RemoteEvent payloads and high-frequency requests.
- Test all training tiers and EXP rollover across multiple Throw Power levels.
- Test throw direction, charge boundaries, cooldown, character death, and respawn.
- Test with multiple players and simulated latency.
- Verify no client can award currency, animals, rarity, size, or progression.
- Verify all DataStore writes are compatible with the final schema and session-lock strategy.

## Release gate

Do not treat this source foundation as production-ready until the known limitations are addressed and the full experience is tested in a separate Roblox test place.
