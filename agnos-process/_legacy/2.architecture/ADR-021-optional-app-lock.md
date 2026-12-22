<!-- Generated with Claude Code -->

# ADR-021: Optional App Lock with Device Authentication (RQ-SEC-005, RQ-SEC-001 amended, RQ-SET-002)

## Status

Accepted

---

## Context

The inventory reveals what valuables a household owns, where they are and their serial numbers.
v1.0 deliberately had no launch authentication (RQ-SEC-001, ADR-001 option B). RQ-SEC-005 adds an
**optional**, disabled-by-default lock relying on the device's own authentication (fingerprint,
face, Windows Hello, device PIN/pattern), so the application never stores a secret of its own.

---

## Decision

### D-96 -- `local_auth` behind a domain interface

- Dependency: `local_auth` (resolved to the newest version compatible with the pinned Flutter
  SDK). Platforms: Android (BiometricPrompt + device credential), Windows (Windows Hello).
- Domain interface `DeviceAuthenticator { Future<bool> isSupported(); Future<bool> authenticate(String reason); }`,
  implementation `LocalAuthDeviceAuthenticator` (`biometricOnly: false` so the device PIN is
  accepted as fallback).
- Android: `MainActivity` extends `FlutterFragmentActivity` (required by `local_auth`);
  `USE_BIOMETRIC` permission added to the manifest.

### D-97 -- Lock state machine

`AppLockController` (Riverpod `Notifier<AppLockState>`, states `unlocked` / `locked` /
`authenticating`) observes `AppLifecycleState` through `WidgetsBindingObserver`:

| Event | Transition |
|---|---|
| Launch, `appLockEnabled == true` | -> `locked` |
| `paused` / `hidden` | record `backgroundedAt` |
| `resumed` and `now - backgroundedAt > 60 s` | -> `locked` |
| `authenticate()` success | -> `unlocked` |
| `authenticate()` failure / cancel | stays `locked` (retry button) |

The clock is injected (`DateTime Function() now`) for tests. The 60-second grace period is a named
constant (`AppLockConstants.backgroundGracePeriod`).

### D-98 -- Lock screen overlay

`MaterialApp.router(builder: ...)` stacks a full-screen `LockScreen` above the navigator while
the state is not `unlocked`, so the navigation stack is preserved and no route can be reached
while locked. The overlay is opaque: nothing of the inventory is rendered underneath.

### D-99 -- Enabling the lock

The settings switch is enabled only if `isSupported()`; switching it **on** requires a successful
authentication first (prevents locking oneself out on a device without working credentials).

---

## Consequences

- **Easier:** no password to manage or recover in the app; OS handles biometrics securely.
- **Harder:** `FlutterFragmentActivity` change must be kept in future Android migrations.
- **Constrained:** the lock protects the UI only; data at rest is protected by RQ-DAT-002 and
  RQ-SEC-003 independently of the lock.

---

## Diagram

```mermaid
stateDiagram-v2
    [*] --> Unlocked: launch, lock disabled
    [*] --> Locked: launch, lock enabled
    Unlocked --> Background: paused / hidden
    Background --> Unlocked: resumed <= 60 s
    Background --> Locked: resumed > 60 s (lock enabled)
    Locked --> Authenticating: user taps Unlock / auto prompt
    Authenticating --> Unlocked: success
    Authenticating --> Locked: failure / cancel
```
