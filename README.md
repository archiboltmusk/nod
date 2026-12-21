# Nod v4.0.0

**The calmest AirPods desk companion on macOS.**  
*Unlock every hidden sensor inside the AirPods you already own — calm posture coaching, head-gesture shortcuts, walk-away auto-lock, hearing safety, and 2-minute desk resets. Zero accounts. Zero cloud.*

- **Website:** https://archiboltmusk.github.io/nod/
- **Downloads:** [Latest Release (`v4.0.0`)](https://github.com/archiboltmusk/nod/releases/latest)
- **Request a Feature:** [Open a Feature Request](https://github.com/archiboltmusk/nod/issues/new?template=feature_request.md)
- **Report a Bug:** [Open a Bug Report](https://github.com/archiboltmusk/nod/issues/new?template=bug_report.md)

---

## Features in v4.0.0

- **Apple Fitness+ 3-Ring Triad (`Aligned · Mobility · Rhythm`)** with smooth conic gradients, rolling `.numericText()` digits, and closure glow.
- **Livity-Inspired `Neck Freshness` Gauge** — 0–100% freshness meter with zone divider ticks (`45% / 70%`), 1-word verdict (`Ready / Aligned / Reset / Break`), and inline **`Start 2-min reset →`** action.
- **Live Head Balance Compass** — aviation-style bubble radar plotting live pitch & roll inside a dashed comfort zone.
- **24-Hour Drift Pattern Heatmap** — real diurnal drift tracking (`HourlyFatigueProfiler`) revealing your worst posture hour.
- **Real Persisted 7-Day History** — weekly goal ribbon with dotted 7-day average baseline (`PostureDailyStore`). Zero fake sample data.
- **Calm Menu Bar Popover** — Apple Control Center glass with **Teal / Yellow / Coral** (zero red), **Calibrate · Pause · Snooze 15m** tiles, and live `|Δyaw| > 22°` second-monitor detection.
- **One-Tap AirPods Calibration + Optional 10s Camera Check** — zero mandatory camera; optional one-time on-device alignment check (`DualSensorPhysicsTrainer`) turns the camera off after saving offsets.
- **AirPods Superpowers Strip** — one-tap toggles for **Head Gesture Shortcuts** (1-Euro filtered), **Walk-Away Auto-Lock**, **20-20-20 Eye & Posture Breaks** (non-blocking toast), and live **Hearing Safety (dB / WHO daily dose %)**.
- **2-Minute Guided Cervical Mobility Reset** + rotating **Daily Desk Ergonomics Tips**.
- **Privacy-First & Universal 2** — `arm64 + x86_64`, macOS 14+, 100% on-device motion processing, zero telemetry, zero accounts.

## Build & Test
```zsh
swift test --disable-sandbox
bash build_app.sh 4.0.0
open AirPodsPosture.app
```

## Tell Us What to Build or Fix Next
We actively shape every release around real daily wear feedback.  
- Want a new feature or AirPods sensor shortcut? **[Request a feature →](https://github.com/archiboltmusk/nod/issues/new?template=feature_request.md)**  
- Spotted a false positive, battery quirk, or bug? **[Report a bug →](https://github.com/archiboltmusk/nod/issues/new?template=bug_report.md)**
