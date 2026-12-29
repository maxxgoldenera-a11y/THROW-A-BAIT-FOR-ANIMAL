# Engineering Audit Notes

**Project:** THROW A BAIT FOR ANIMAL  
**Scope:** Static source review of the current server foundation and persistence lifecycle.  
**Status:** Source review only. No Roblox Studio runtime, DataStore, or multiplayer test has been performed.

## Current persistence safeguards

- Player loads are serialized per Player instance.
- Failed DataStore loads do not silently create a new profile; the player is asked to rejoin.
- Player data is reconciled against defaults without intentionally resetting existing fields.
- Autosave runs every 60 seconds.
- Save calls use protected DataStore operations and cloned snapshots.
- Player release waits for an in-flight save and retries up to three times.
- A failed release save retains the in-memory session instead of immediately discarding it.
- Duplicate release calls wait for the active release operation.
- Bootstrap handles players already connected when it starts and runs release saves during shutdown.

## Findings and release blockers

1. **No cross-server session lock.** The same account can theoretically have competing sessions on different servers. A later write from an older session can overwrite newer progress. This is a production blocker.
2. **No mutation revision / dirty-state tracking.** Save snapshots are cloned before the asynchronous DataStore request. If the profile changes during that request, the in-flight snapshot does not include those later changes. Release performs another save after waiting, but an autosave alone cannot guarantee the newest mutations are persisted before an unexpected server failure.
3. **Basic schema reconciliation only.** Top-level fields and default nested keys are restored, but numeric ranges, inventory item IDs/counts, equipped-item ownership, and collection record shapes are not comprehensively validated when loading old or malformed data.
4. **Shutdown has a bounded wait.** Bootstrap waits up to 25 seconds for parallel release tasks. A slow or repeatedly failing DataStore operation can outlive that window.
5. **No Studio verification.** DataStore behavior, player lifecycle races, cross-server joins, and shutdown timing remain untested.

## Review conclusions

- The current release flow is safer than immediately dropping a profile after one failed save, but it is not a complete session-management solution.
- Do not claim that concurrent saves are fully protected: the current saving flag prevents overlapping saves for one Player instance in one server only.
- Do not add a simplistic lock without handling lease expiry, refresh, ownership checks, load failure, player departure, and lock release. The lock design must be tested in a separate experience before production use.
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

This source foundation is not production-ready until cross-server session ownership, schema validation, persistence failure behavior, and the full Roblox Studio test suite have been addressed.
