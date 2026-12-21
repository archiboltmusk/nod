# AirPodsIQ — Sensor-to-Feature & Reliability Technical Spec

> **One-Sentence Positioning:** *The calmest posture companion on your Mac—it only taps your shoulder when you need it, and lets you control your computer with your head when you don't.*

---

## 1. Sensor-to-Feature Contract (Mapped to Existing Modules)

| Feature | Required Sensor / API | AirPodsIQ Module |
| :--- | :--- | :--- |
| Menu bar color shift (Teal `#26A69A` / Yellow `#F6C453` / Coral `#FF8A65`) | `CMHeadphoneMotionManager` (pitch/roll, 10–60 Hz) | `MotionManager.swift`, `MenuBarView.swift`, `CREDDesignSystem.swift` |
| Permanent baseline & clamped drift immunity | Gravity vector + quaternion math | `AirPodsCore/PermanentPostureEngine.swift`, `AirPodsCore/QuaternionMath.swift` |
| Sustained slouch delay (configurable 5–45s) | IMU attitude + dwell timer | `MotionManager.swift` |
| In-ear removal / in-case auto-pause | Audio route + wear/case state | `AirPodsWearStateSentinel.swift`, `AirPodsInCaseLifecycleManager.swift` |
| Call / mic active suppression | Audio input/call state | `CallActivitySentinel.swift`, `AudioEnvironmentMonitor.swift` |
| Insertion / crooked-fit protection | Multi-gate orientation sanity check | `AirPodsCore/AirPodsInsertionFitSentinel.swift`, `AirPodsCore/PostureFitGatekeeper.swift` |
| Slow unconscious drift compensation | Low-rate baseline drift filter | `AutoZeroDriftCompensator.swift` |
| Head gesture shortcuts (1-Euro filtered) | IMU rotationRate / attitude | `HeadShortcutsActionRunner.swift` |
| Hourly drift-prone window & daily progress | Local on-device aggregation | `HourlyFatigueProfiler.swift`, `PostureDailyStore.swift` |
| Mac clamshell / sleep-wake recovery | System lid/power events | `HardwareClamshellSentinel.swift` |

### Supported Hardware Matrix
- **Full Motion Tracking:** AirPods (3rd gen+), AirPods 4, AirPods Pro (1/2/3), AirPods Max, Beats Fit Pro.
- **Unsupported (No IMU):** AirPods (1st/2nd gen) and generic Bluetooth headphones → app remains in calm `Standby` state with clear guidance.
- **Optional Pro 3 Heart Rate:** Out of scope for v3.5 core (keeps experience universal across all IMU AirPods).

---

## 2. Motion Data Pipeline

```text
CMHeadphoneMotionManager
  → CMDeviceMotion (attitude, gravity, rotationRate, userAcceleration)
  → PermanentPostureEngine + PostureFitGatekeeper (fit & slouch-immunity gates)
  → AutoZeroDriftCompensator + LocomotionFilter (suppress walking & slow bias)
  → PostureEngine State Machine (single slouch angle + dwell delay)
      ├─ Menu Bar Tint (Teal / Yellow / Coral)
      ├─ Ambient Non-Blocking Toast (20-20-20, no full-screen pop-up)
      ├─ Optional Head Gesture Shortcuts (1-Euro filtered)
      └─ Local Analytics (HourlyFatigueProfiler + PostureDailyStore)
```

---

## 3. Error States & Graceful Failure Modes

| State | Behavior |
| :--- | :--- |
| **No AirPods connected** | Calm muted icon, `Standby · Connect AirPods`, zero alerts fired. |
| **Unsupported model (AirPods 1/2)** | Clear message explaining hardware lacks motion sensors; no error spam. |
| **Motion permission denied** | Non-blocking prompt guiding user to *System Settings → Privacy & Security*. |
| **Sensor dropout mid-session** | Dwell timers reset safely; zero crash; auto-resumes when samples return. |
| **AirPods removed / placed in case** | `AirPodsWearStateSentinel` / `AirPodsInCaseLifecycleManager` auto-pause tracking. |
| **Mac sleep / wake or lid close** | `HardwareClamshellSentinel` pauses cleanly and clears stale dwell timers. |
| **Active voice/video call** | `CallActivitySentinel` suppresses gentle audio/notification cues automatically. |

---

## 4. Calibration Edge Cases
- **Comfortable baseline:** User sits naturally and taps **Calibrate** (never forces a rigid military pose).
- **Slouching during calibration:** `PermanentPostureEngine` clamps extreme drift and guards insertion fit.
- **Sit → stand or ear-fit shift:** Persistent `>40°` deviation or `4+ hours` continuous wear should offer a quiet, optional recalibration nudge rather than spamming drift alerts.

---

## 5. Privacy Guarantee
**All motion data is processed strictly on-device and never leaves your Mac.** Zero accounts, zero cloud sync, zero analytics, zero telemetry.

---

## 6. Why Switch from Bevel / Livity?
1. **Uses the AirPods you already own** — no Apple Watch or extra wearable required.
2. **Zero accounts, zero cloud, zero subscription** — lightweight local-first Mac utility.
3. **Head gestures turn AirPods into a Mac controller** — useful even when you aren't thinking about posture.
