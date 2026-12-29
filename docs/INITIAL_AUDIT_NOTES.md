# Engineering Audit Notes

**Project:** THROW A BAIT FOR ANIMAL  
**Scope:** Static source review of the current server foundation and persistence lifecycle.  
**Status:** Source review only. No Roblox Studio runtime, DataStore, or multiplayer test has been performed.

## Current persistence safeguards

- Player loads are serialized per Player instance and acquire an atomic per-profile DataStore lease.
- Failed DataStore loads do not silently create a new profile; the player is asked to rejoin.
- Player data is reconciled against defaults without intentionally resetting existing fields.
- Autosave runs every 60 seconds.
- Save calls use protected DataStore operations, cloned snapshots, and revision-aware bounded follow-up passes.
- Player release waits for an in-flight save and retries up to three times.
- A failed release save retains the in-memory session instead of immediately discarding it; a background worker retries the final save and lease removal every 15 seconds while the player is disconnected.
- Duplicate release calls wait for the active release operation.
- Session ownership is checked on every save; a 30-second heartbeat refreshes a 120-second lease, and release removes the lease only after a successful save. If ownership is confirmed lost, the old server discards its local session without attempting another write.
- Bootstrap handles players already connected when it starts and runs release saves during shutdown.

## Profile validation added in this pass

- Cash, EXP, and Throw Power are normalized to finite, bounded integers before a profile enters the live session.
- Bait and rod inventories are rebuilt from known database IDs; starter equipment is retained, and equipped items must be owned.
- Animal records are filtered for valid structure, bounded field sizes, valid rarity, finite values, duplicate IDs, and collection capacity.
- Discovery flags are filtered to known species and reconciled with valid owned animal records.
- Profiles with a version newer than this server are rejected instead of being downgraded and overwritten.
- This is defensive normalization, not a replacement for a formal, version-by-version migration system.

## Findings and release blockers

1. **Session lease requires live verification.** Atomic DataStore ownership, heartbeat, expiry, ownership-checked saves, and safe release are implemented in source. DataStore throttling, lease expiry, shutdown, and two-server contention have not been tested in Studio. This is a production blocker.
2. **Dirty tracking is explicit.** Known profile mutation sites call `MarkDirty`, and saves perform up to three passes when a revision changes during a write. Future persistent mutations must also call `MarkDirty`; a missed call can still cause stale data to be saved.
3. **Schema migration remains basic.** Defensive validation now covers current stats, equipment inventories, equipped-item ownership, and collection records. A formal migration framework is still needed as the schema evolves.
4. **Shutdown has a bounded wait.** Bootstrap waits up to 25 seconds for parallel release tasks. A slow or repeatedly failing DataStore operation can outlive that window.
5. **No Studio verification.** DataStore behavior, player lifecycle races, cross-server joins, and shutdown timing remain untested.

## Review conclusions

- The current release flow is safer than immediately dropping a profile after one failed save, but it is not a complete session-management solution.
- Per-player saves are serialized locally; cross-server writes additionally require the current lease owner token. A server that detects ownership loss stops saving for that session.
- The lease implementation is a source-level safeguard, not yet production-validated. Test it in a separate experience before public use.
- Keep production DataStores disabled during early Studio testing.

## Required tests before public release

- First-time profile creation and returning-player load.
- Duplicate load requests and disconnect during load.
- Autosave while profile mutations occur.
- Save failure, retry, release, and server shutdown.
- Same account attempting to join two servers; verify the chosen session-lock policy.
- Malformed and legacy profile values, including nested inventories and collection records.
- RemoteEvent validation, rate limits, and multiplayer edge cases.
- Confirm no client can award currency, animals, rarity, size, or progression.

## Release gate

This source foundation is not production-ready until session lease behavior, schema validation, persistence failure behavior, and the full Roblox Studio test suite have been validated.


## Autosave revision tracking update

The profile save path now tracks an in-memory revision per player. Successful profile mutations call `DataService:MarkDirty(player)`. A save captures both a data snapshot and its revision; if the profile changes while `UpdateAsync` is yielding, the save performs up to two additional bounded passes and reports success only when the saved revision matches the current revision. Release retries remain in place, and an unsaved session is retained in memory after failed release saves. This reduces the window where mutations made during an autosave could be omitted from that snapshot.

**Remaining persistence risks:** the atomic lease and ownership checks are implemented in source but not Studio-tested. DataStore outages, heartbeat throttling, abrupt server termination, and the bounded save retry window can still affect progress. The dirty-tracking contract must be maintained whenever new persistent fields or services are added. Live two-server testing remains mandatory.


## Disconnect retry hardening

A failed final save or failed lease-removal confirmation now enters a background retry queue. The worker retries `Release` every 15 seconds for disconnected players, so a temporary DataStore outage does not leave a stale local session and lease indefinitely. When the service has detected ownership loss, it clears the old local copy without writing, avoiding interference with the new owner. This remains source-reviewed only; test outage recovery, repeated throttling, and shutdown interaction in Studio.


## Wildlife lifecycle audit update

Static review found a lifecycle edge case in `wanderAnimal`: when attraction ended during an animal's idle wait, `EndAttraction` could request a new wander loop while the old loop still held `activeWanderLoops[animal]`. The request was ignored, and the old loop could then exit without restarting, leaving the animal idle indefinitely. The loop now releases its guard first and defers a restart only if the model still exists, is not reserved, and has no active attraction token. A regression test was added. This is source-level correction only; verify timing in Studio.
