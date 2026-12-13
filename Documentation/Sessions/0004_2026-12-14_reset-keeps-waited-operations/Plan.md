# Plan: 0004_2026-12-14_reset-keeps-waited-operations

Task: A reset with `cancelForAllWaiters: false` cancels another caller's operation | Shape: solo -- one behavior across the four managed tasks | Status: running

## 1. Context

`reset(cancelForAllWaiters: false)` cancelled an operation when at most one caller waited on it, assuming the caller of the reset was that one waiter. Every app that uses it resets right before its own refresh, so the caller never waits on the operation it resets. When two views refresh one key, the second view's reset cancelled the first view's lone fetch, and that view kept its old value.

## 2. Decisions

- **D1 -- A reset never cancels a waited operation unless asked.** With `cancelForAllWaiters: false`, a reset cancels an operation only when no caller waits on it. It always detaches it, so a later call starts a new operation, while the callers already waiting keep the one they joined, which runs to its end for them, even if they all leave. *Ruling.*
- **D2 -- A kept operation's value isn't cached.** `CachedManagedTask` and `CachedKeyedManagedTask` count resets in a generation, and `run` caches its value only when no reset came since it read the cache, so an operation that predates a reset never fills the cache over the newer one. *Ruling.*

Skill questions: none.

## 6. Checks

- `swift test`.
- Tests that must exist: a reset keeps an operation with one waiter, a later call starts a new operation while the kept one runs, `resetAll` keeps waited operations, and a cached reset keeps the operation without caching it, while a later operation's value is cached -- seen to fail against the old sources (10 issues).

## Ledger

- Build -- the four types and their tests, the changelog entry under 9.3.0 -- `swift test --filter ManagedTask` green (50), the new tests failing against the old sources
- Ruling: a detached operation whose waiters all leave runs to its end rather than being cancelled -- tracking detached operations per session would add state to every type -- a fetch nobody wants finishes, and its value is dropped
- Commit 8cdcd28d -- the build
- Verify and review -- `Handoffs/5-verify-reset.json`, `Handoffs/7-review.json` -- both found the cached reset clearing before the detach, which let a run in between join the old operation and cache its pre-reset value, against D2
- Fix -- the cached `reset` and `resetAll` detach first, then advance the generation and clear, `resetAll` also drops the per-key generations, the docs say `false` never cancels a waited operation and that it keeps its own side effects, the CHANGELOG says a kept operation runs on even if its waiters all leave, and the tests wait through a second held operation with a deadline and add a cancelled detached waiter per type, a later run after `resetAll`, and the per-key generation split -- `swift test` green (605), the plain type's detached-waiter test failing with its session guard removed
- Ruling: the race fix has no test of its own -- a run landing between the detach and the generation bump needs a hook inside `reset` -- if wrong, a later reorder brings the race back unseen
- Ruling: the D1 ruling above stands with its cost stated -- a cancelled waiter of a detached operation stays suspended until that operation ends, as before for any waiter but the last -- a long fetch nobody wants holds its callers' tasks until it ends
- Ruling: `fetchDataState` gets no guard of its own -- every reset before a write-through passes `true`, and the `false` doc now says the kept operation keeps its side effects -- a caller passing `false` may see an older kept fetch write its state over a newer one
- Ruling: the verifier's `if`-`else` over the reset's `guard` was left as is -- a `guard` returning what the work leaves untouched is allowed -- none
