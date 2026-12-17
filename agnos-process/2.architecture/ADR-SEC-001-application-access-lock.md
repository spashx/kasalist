# ADR-SEC-001: Application access lock

## Status
Accepted

## Context
Motivating requirements: RQ-SEC-005 (optional application lock), RQ-SEC-001 amended (no launch authentication by
default), RQ-SET-002 (lock setting). The lock screen is UI-affecting and follows the design system (ADR-NFR-003,
DEC-DOS-004). Design system since PLAN-MIG-005: ADR-DSN-001 (FTR-DSN-001, RQ-DSN-001), which takes its global values from DEC-DOS-004.

The inventory reveals what valuables a household owns, where they are and their serial numbers. v1.0 deliberately
had no launch authentication (RQ-SEC-001, ADR-NFR-001). RQ-SEC-005 adds an optional, disabled-by-default lock that
relies on the device's own authentication (fingerprint, face, Windows Hello, device PIN or pattern), so the
application never stores a secret of its own.

RQ-SEC-006 (app lock activation authentication) and RQ-SEC-007 (lock persistence after failed authentication), written from the code by PLAN-MIG-002 (RQ-MIG-008), state the requirements behind the enable-time authentication and the stay-locked rule decided here.

## Decision

### DEC-SEC-001: local_auth device authenticator interface
- **Statement**: The application SHALL expose a domain interface `DeviceAuthenticator` (`isSupported`, `authenticate(reason)`), implemented by `LocalAuthDeviceAuthenticator` over `local_auth` with `biometricOnly: false`, for device authentication.
- **Rationale**: The device PIN is accepted as fallback; platforms are Android (BiometricPrompt and device credential) and Windows (Windows Hello). Android requires `MainActivity` to extend `FlutterFragmentActivity` and the `USE_BIOMETRIC` permission.

### DEC-SEC-002: Lifecycle-driven lock state machine
- **Statement**: The presentation layer SHALL apply an `AppLockController` Riverpod notifier observing `AppLifecycleState` through `WidgetsBindingObserver`, locking at launch when enabled and on resume after more than `AppLockConstants.backgroundGracePeriod` (60 s) in background, for lock state management.
- **Rationale**: Authentication success unlocks; failure or cancellation stays locked with a retry button. The clock is injected for tests and the grace period is a named constant.

### DEC-SEC-003: Opaque lock screen overlay
- **Statement**: The application SHALL apply a full-screen opaque `LockScreen` stacked above the navigator through `MaterialApp.router(builder:)` while the state is not unlocked, for blocking access without losing the navigation stack.
- **Rationale**: The navigation stack is preserved, no route can be reached while locked, and nothing of the inventory is rendered underneath.

### DEC-SEC-004: Authentication-gated lock activation
- **Statement**: The settings screen SHALL apply a successful device authentication before switching the lock on, with the switch enabled only when `isSupported()` is true, for preventing self-lockout.
- **Rationale**: Prevents locking oneself out on a device without working credentials.

## Consequences
- Easier: no password to manage or recover in the application; the OS handles biometrics securely.
- Harder: the `FlutterFragmentActivity` change must be kept in future Android migrations.
- Constrained: the lock protects the UI only; data at rest is protected by RQ-DAT-002 and RQ-SEC-003 independently.
- As implemented (`lib/presentation/app_lock/`): the state enum is `pending`, `unlocked`, `locked`,
  `authenticating`; `pending` is an opaque neutral screen shown until the settings are loaded (safe default, no
  prompt). Only disabling the lock unlocks: any other settings emission never unlocks a locked application. The
  overlay widget is `AppLockOverlay`.

## Alternatives Considered
- Application-specific PIN or password: not retained, the application would store a secret of its own
  (RQ-SEC-005 relies on device authentication).
- Mandatory launch authentication: rejected by RQ-SEC-001 (lock disabled by default).

## Diagram

```mermaid
classDiagram
    class DeviceAuthenticator {
        <<interface>>
        +isSupported() Future~bool~
        +authenticate(String reason) Future~bool~
    }
    class LocalAuthDeviceAuthenticator
    class AppLockController {
        -bool _enabled
        -DateTime? _backgroundedAt
        +build() AppLockState
        +onLifecycleChanged(AppLifecycleState lifecycle) void
        +authenticate(String reason) Future~bool~
    }
    class AppLockState {
        <<enumeration>>
        pending
        unlocked
        locked
        authenticating
    }
    class AppLockConstants {
        +Duration backgroundGracePeriod$
    }
    class AppLockOverlay
    class LockScreen
    class AppSettings {
        +bool appLockEnabled
    }
    LocalAuthDeviceAuthenticator ..|> DeviceAuthenticator
    AppLockController --> DeviceAuthenticator : authenticate
    AppLockController --> AppLockState
    AppLockController --> AppSettings : listens
    AppLockController --> AppLockConstants
    AppLockOverlay --> AppLockController : watches
    AppLockOverlay --> LockScreen : shows when locked
```

```mermaid
stateDiagram-v2
    [*] --> Pending: settings not loaded
    Pending --> Unlocked: lock disabled
    Pending --> Locked: lock enabled
    [*] --> Unlocked: launch, lock disabled
    [*] --> Locked: launch, lock enabled
    Unlocked --> Background: paused / hidden
    Background --> Unlocked: resumed within 60 s
    Background --> Locked: resumed after 60 s, lock enabled
    Locked --> Authenticating: authenticate()
    Authenticating --> Unlocked: success
    Authenticating --> Locked: failure / cancel
    Locked --> Unlocked: lock disabled
```

Legacy: ADR-021 (D-96..D-99)
