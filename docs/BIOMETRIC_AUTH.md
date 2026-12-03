# Biometric Authentication & `local_auth`: Core to Pro

A complete reference for how device biometrics (Face ID, Touch ID, Android fingerprint/face)
work under `local_auth`, why iOS and Android behave differently, and every real bug/gotcha
we hit building this app's lock screen.

---

## 1. What `local_auth` actually is

`local_auth` (pub.dev) is a **federated plugin** — a thin Dart API on top of separate
platform packages:

```
local_auth                      <- Dart-facing API you call (LocalAuthentication class)
├── local_auth_android          <- Kotlin/Java: wraps androidx.biometric.BiometricPrompt
├── local_auth_darwin           <- Swift/ObjC: wraps LocalAuthentication.framework (LAContext)
├── local_auth_windows
└── local_auth_platform_interface  <- shared Dart interface both platform packages implement
```

Calling `LocalAuthentication().authenticate(...)` does **not** run one unified algorithm.
It routes to whichever platform package is compiled in, and that package calls the OS's
own, completely different, native biometric API. `local_auth` never touches raw fingerprint
or face data — it just asks the OS "is the enrolled owner present?" and gets back a bool.

This project pins:
```yaml
local_auth: ^3.0.1
```
resolved to `local_auth_android 2.0.8`, `local_auth_darwin 2.0.3`, `local_auth_platform_interface 1.1.0`.

---

## 2. Core concept: biometric auth is a boolean gate, not a data source

The single most important mental model:

> **Biometric APIs answer one question — "is the device owner currently present?" — and
> return `true`/`false`/error. They never expose the underlying fingerprint image, face
> template, or any raw biometric data to the app.**

That's true on both platforms, by design — Apple and Google both isolate biometric
comparison inside secure hardware (Secure Enclave / TrustZone-backed Keystore) precisely so
apps and even the OS itself can't extract or leak the raw biometric.

Consequence for app design: a successful `authenticate()` call only tells you "the person
holding the phone matched an enrolled biometric, right now." It does **not**:
- prove which specific enrolled biometric was used (face vs. fingerprint) — see §5
- give you anything to send to a server as proof (a `true` boolean is meaningless off-device)
- persist — every call is a fresh, one-shot check

If you need server-verifiable proof of biometric presence (banking-grade apps), you pair
this boolean gate with a **hardware-backed cryptographic key** (Android Keystore /
iOS Secure Enclave key) that's configured to require biometric auth before it will sign/decrypt.
The signature, not the boolean, is what you send to a server. `local_auth` alone doesn't do
this — see §8.

---

## 3. iOS deep dive

### The stack
- **Framework**: `LocalAuthentication.framework`, entry point `LAContext`.
- **Call**: `LAContext().evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, ...)`
  (what `local_auth_darwin` calls under the hood when `biometricOnly: true`; without it,
  uses `.deviceOwnerAuthentication`, which also accepts the device passcode as fallback).
- **Secure storage**: the Secure Enclave, a separate co-processor isolated from the main CPU/OS.
  Biometric templates never leave it.

### How Face ID physically works
Face ID uses a dedicated **TrueDepth camera module**: an infrared camera, a flood
illuminator, and a dot projector that casts >30,000 invisible IR dots to build a real 3D
depth map of your face. That depth map — not a 2D photo — is what's matched. This is why a
printed photo or flat screen image can't fool it.

### Why Face ID "just works" with `local_auth`
Apple controls the entire hardware + software stack for every iPhone that has Face ID.
There is exactly **one** Face ID implementation across the whole product line (iPhone X
onward), it is always backed by the Secure Enclave, and Apple always exposes it through the
same `LAContext` API. There's no fragmentation, no OEM variance, no security-tier question —
if the device has Face ID, `LAContext.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics)`
can use it.

### The one thing you must configure: `NSFaceIDUsageDescription`
Since iOS 11, **any** app calling Face ID via `LAContext` must declare a usage string in
`Info.plist`, or the OS silently refuses the Face ID prompt and `authenticate()` fails
immediately. Touch ID has no equivalent requirement — this is Face-ID-specific.

This app hit exactly this bug — `ios/Runner/Info.plist` had no such key, so Face ID failed
instantly on any Face-ID-only device. Fix:
```xml
<key>NSFaceIDUsageDescription</key>
<string>Bloc Showcase uses Face ID to unlock the app.</string>
```

### Common `LAError` codes
| Code | Meaning |
|---|---|
| `biometryNotAvailable` | No biometric hardware, or disabled by MDM/parental controls |
| `biometryNotEnrolled` | Hardware exists but nothing enrolled |
| `biometryLockout` | Too many failed attempts — passcode required to re-enable |
| `userCancel` / `userFallback` | User dismissed the prompt / tapped "Enter Passcode" |
| `passcodeNotSet` | Device has no passcode at all — biometrics can't be enrolled without one |

---

## 4. Android deep dive

### The stack
- **Framework**: `androidx.biometric`, entry point `BiometricPrompt` + `BiometricManager`.
- **Call**: `local_auth_android`'s `AuthenticationHelper.java` builds a
  `BiometricPrompt.PromptInfo` and calls `biometricPrompt.authenticate(promptInfo)`.
- **Secure storage**: Android Keystore, backed by a TEE (Trusted Execution Environment) or
  StrongBox (dedicated secure chip) on devices that have one.

### The 3 authenticator classes — the crux of "why doesn't face unlock work"
Android's Compatibility Definition Document (CDD) requires every biometric sensor to be
certified into one of three classes, exposed as `BiometricManager.Authenticators`:

| Class | Constant | Security bar | Exposed to apps via `BiometricPrompt`? |
|---|---|---|---|
| **Class 3** | `BIOMETRIC_STRONG` | Spoof-resistant, Keystore-key-capable | ✅ Yes |
| **Class 2** | `BIOMETRIC_WEAK` | Moderate, no crypto-key binding | ✅ Yes |
| **Class 1** | *(no constant — "Convenience")* | Lowest, easily spoofed | ❌ **Never** |

This project's `local_auth_android` source (`AuthenticationHelper.java:64-66`) requests
**both** exposed classes:
```java
int allowedAuthenticators =
    BiometricManager.Authenticators.BIOMETRIC_WEAK
        | BiometricManager.Authenticators.BIOMETRIC_STRONG;
```
So the plugin is *not* the bottleneck — Class 1 sensors are architecturally invisible to
`BiometricManager` itself, before any app-level flag is even considered.

### Why fingerprint always shows up but face often doesn't
- **Fingerprint** sensors are physical hardware (capacitive/ultrasonic), almost universally
  certified Class 2 or 3 by every OEM.
- **Face unlock** on most Android phones (Samsung, Xiaomi, and most others) is just the
  regular 2D selfie camera doing image matching — no depth sensor, no IR dot projector like
  Face ID. Because a printed photo can spoof 2D matching, Google's CTS mandates this tier be
  certified **Class 1**, which is excluded from `BiometricManager` for every app,
  system-wide. This is a **platform certification rule**, not a per-OEM toggle, and not
  something any app permission, plugin flag, or native code change can override.
- The phone's **lock screen** still lets you use face unlock because it goes through
  Android's Keyguard, a separate and more permissive check than `BiometricManager` — this is
  why "Face unlock enabled" in Settings has zero bearing on what any app can use.
- A small number of high-end phones (some with dedicated depth/IR face hardware) do certify
  face auth at Class 2/3 — you can check yours at Settings → Security → Face unlock; if it
  doesn't mention being usable to unlock apps, it's Class 1.

### `FlutterFragmentActivity` requirement
`BiometricPrompt` is fragment-based — it needs the hosting Activity to be a
`FragmentActivity`. Flutter's default `MainActivity` extends `FlutterActivity`, which does
**not** extend `FragmentActivity`, so any `authenticate()` call throws:
```
LocalAuthException(code uiUnavailable, The current Activity must be a FragmentActivity.)
```
This app hit exactly this. Fix — `android/app/.../MainActivity.kt`:
```kotlin
import io.flutter.embedding.android.FlutterFragmentActivity
class MainActivity : FlutterFragmentActivity()
```

### `USE_BIOMETRIC` permission
A normal (install-time, not runtime-prompted) permission required in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.USE_BIOMETRIC"/>
```
There is no runtime permission dialog for biometrics on Android — unlike camera/location,
the user never sees an "Allow app to use biometrics?" prompt. The manifest entry alone is
sufficient.

---

## 5. iOS vs Android — side by side

| | iOS | Android |
|---|---|---|
| API | `LocalAuthentication.framework` / `LAContext` | `androidx.biometric` / `BiometricPrompt` |
| Secure hardware | Secure Enclave | TEE / StrongBox-backed Keystore |
| Face auth hardware | TrueDepth (IR + dot projector), one implementation for all devices | Usually plain 2D camera; varies wildly by OEM |
| Security tiering | None needed — one certified implementation | 3 classes (Strong/Weak/Convenience); only top 2 reach apps |
| Face unlock reaches apps? | Always (if device has Face ID) | Only if OEM certified it Class 2/3 — rare |
| Required host requirement | `NSFaceIDUsageDescription` in `Info.plist` | `FlutterFragmentActivity` + `USE_BIOMETRIC` |
| Can app pick face-first vs fingerprint-first? | Moot — a device has one or the other, never both | **No** — OS decides what's offered/tried; no plugin exposes ordering |
| Can app require face **and** fingerprint together? | **No** — single `evaluatePolicy` call, one modality per attempt | **No** — same limitation, no mobile OS API supports AND-composition of biometrics in one call |

---

## 6. This app's implementation, file by file

- **`lib/repositories/auth_repository.dart`** — wraps `LocalAuthentication` from `local_auth`.
  `canCheckBiomaetrics()` / `isEnrolled()` check hardware + enrollment before showing the lock
  screen; `authenticate()` is the actual prompt call. `biometricOnly` here toggles whether a
  device passcode/PIN fallback is offered (`false` = allowed, `true` = biometrics only).
- **`lib/blocs/auth/auth_bloc.dart`** — `AuthChecked` → capability check → `locked`/`unsupported`;
  `AuthRequest` → `authenticate()` → `authenticated`/`failed`. Every branch, including
  exceptions, ends in an explicit `emit`, so the UI never hangs mid-check.
- **`lib/views/auth_view.dart`** — dispatches `AuthChecked()` in `initState` (cold start) and
  renders each `AuthStatus` as its own screen (checking / locked / failed / unsupported).
- **`lib/main.dart`** — `_RootGateState` adds a `WidgetsBindingObserver` and dispatches
  `AuthLoggedOut()` on `AppLifecycleState.paused`/`inactive`, so the app re-locks every time
  it's backgrounded and reopened, not just on cold start.
- **`android/app/.../MainActivity.kt`** — `FlutterFragmentActivity`, required by `BiometricPrompt` (§4).
- **`android/app/src/main/AndroidManifest.xml`** — `USE_BIOMETRIC` permission (§4).
- **`ios/Runner/Info.plist`** — `NSFaceIDUsageDescription` (§3).

---

## 7. Gotchas we actually hit — symptom → root cause → fix

| Symptom | Root cause | Fix |
|---|---|---|
| Splash screen stuck forever on "Checking device security…" | `void initstate()` (lowercase `s`) in `auth_view.dart` — doesn't override `State.initState()`, so `AuthChecked()` never dispatches | Rename to `initState` |
| "Unlock" instantly threw `Invalid argument(s) (generator)…` | `authMessages: Iterable.generate(1)` in `auth_repository.dart` — called with no generator function, wrong element type | Remove the line; `local_auth` supplies sane platform defaults |
| "Authentication failed — uiUnavailable: current Activity must be a FragmentActivity" | `MainActivity` extended `FlutterActivity`, not `FragmentActivity` | Switch to `FlutterFragmentActivity` (§4) |
| Face ID never prompted on iOS | Missing `NSFaceIDUsageDescription` in `Info.plist` | Add the key (§3) |
| Android only ever shows fingerprint, never face, even with both enrolled | Face unlock certified Class 1 (Convenience) by this OEM, invisible to `BiometricManager` by Android platform rule | Not fixable in app code — platform-level restriction (§4) |
| Render overflow on the "Authentication failed" screen with a long exception message | `Column(mainAxisAlignment: spaceBetween)` with no scroll fallback | Wrap content in `SingleChildScrollView` + `ConstrainedBox(minHeight: ...)` |

---

## 8. Pro-level concepts

**Liveness detection & spoofing risk.** A boolean `authenticate()` success only means "matched
a template," not "a live human is present." Class 3 sensors on both platforms include some
anti-spoofing (Face ID's depth map is very hard to fool; ultrasonic fingerprint sensors detect
tissue conductivity). Class 1/2 sensors, and any custom camera-based face match you build
yourself, are meaningfully weaker — a photo or a mask can potentially pass unless you add
explicit liveness checks (blink detection, head-turn prompts, etc.), which neither platform's
basic biometric API provides out of the box.

**Don't treat the boolean as a security token.** `authenticate() == true` is a local, ephemeral
signal — it says nothing to a server, and it can't be replayed as proof. For real
security-sensitive actions (payments, unlocking end-to-end-encrypted data), the correct pattern
is: generate a key pair in the Keystore (Android) or Secure Enclave (iOS) with
`setUserAuthenticationRequired(true)` / `.biometryCurrentSet` access control, so the *private
key itself* is gated by biometrics at the hardware level — a signature produced by that key is
what you verify server-side, not a client-reported `true`. `local_auth` doesn't do this for
you; it's a separate, lower-level API on each platform (`android.security.keystore` /
`SecKeyCreateRandomKey` with `kSecAccessControlBiometryCurrentSet`).

**Lockout & backoff.** Both platforms auto-escalate: repeated failures trigger a temporary
lockout (`LAError.biometryLockout` / `BiometricPrompt.ERROR_LOCKOUT`), then a full lockout
requiring the device passcode/PIN to reset biometrics (`biometryLockoutPermanent` /
`ERROR_LOCKOUT_PERMANENT`). Don't build your own retry-counter on top — the OS already owns
this, and your `catch` block just needs to surface the OS's message, not invent a competing
policy.

**"Require face AND fingerprint together" — why no OS supports it.** Every mobile biometric
API (LAContext, BiometricPrompt) is designed around **one** authentication attempt accepting
**any one** of the enrolled, eligible modalities — an OR, never an AND. There is no supported
way to force a single attempt to require two distinct biometric proofs. The closest real-world
approximation is chaining two separate `authenticate()` calls end-to-end (first face, then
fingerprint) — but nothing stops a user from just using the same modality twice if both remain
eligible, and neither OS exposes a way to say "this attempt: fingerprint disabled, face only."

**Custom camera-based face unlock — the fallback when OS-level face auth isn't exposed.** If a
target device's face unlock is Class 1 and you still want *some* form of face-based unlock,
the only path is bypassing `local_auth`/`BiometricPrompt`/`BiometricManager` entirely and
building your own flow: capture a reference face embedding during setup (e.g. via
`google_mlkit_face_detection` or a TFLite face-embedding model) using the camera plugin, store
the embedding locally, and compare a live capture against it on unlock (cosine similarity
above a threshold). This is a **materially weaker security model** than platform biometrics —
it has no hardware root of trust, no Keystore/Secure-Enclave binding, and is generally
spoofable by a clear photo unless you add your own liveness checks. It should be understood
and presented to users as a convenience feature, not a security-equivalent replacement for
fingerprint/Face ID.

---

## 9. References

- Apple — [LocalAuthentication framework](https://developer.apple.com/documentation/localauthentication)
- Apple — [About Face ID advanced technology](https://support.apple.com/en-us/HT208108)
- Android — [BiometricPrompt](https://developer.android.com/reference/androidx/biometric/BiometricPrompt)
- Android — [BiometricManager.Authenticators](https://developer.android.com/reference/androidx/biometric/BiometricManager.Authenticators)
- Android — [Biometric authentication guide](https://developer.android.com/identity/sign-in/biometric-auth)
- `local_auth` on pub.dev — https://pub.dev/packages/local_auth
