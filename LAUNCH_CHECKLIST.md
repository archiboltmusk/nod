# AirPodsIQ (AirPods Posture) — v3.5.0 Launch Checklist

## 1. Pre-Flight Build & Tests
```zsh
swift test --disable-sandbox
```
- `PostureAura.metal` is excluded from SwiftPM automatic compilation so builds and tests succeed even when the optional Xcode Metal Toolchain isn't installed; `build_app.sh` still compiles `default.metallib` automatically whenever `xcrun metal` is available, and `PostureAuraView` falls back smoothly to SwiftUI gradients otherwise.

## 2. Release Packaging (Unsigned Local or Notarized Public)
```zsh
# Local signed adhoc DMG + ZIP + SHA256SUMS.txt
./build_app.sh 3.5.0

# Public notarized DMG (recommended before charging users)
APPLE_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
NOTARY_PROFILE="airpodsiq-notary" \
./build_app.sh 3.5.0
```
Artifacts generated:
- `AirPodsPosture-v3.5.0-macOS.dmg`
- `AirPodsPosture-v3.5.0-macOS.zip`
- `SHA256SUMS.txt`

## 3. Distribution & Pricing (Recommended Launch Offer)
- **Channel:** Gumroad or Lemon Squeezy (direct macOS download, zero App Store sandboxing friction for global hotkeys/notch/BLE).
- **Pricing:** Free 7-day trial → **\$19–\$29 one-time** (early supporter) or **\$24/year** Pro pass.
- **Demo Video (30s):** Show (1) live 60Hz head-tilt angle + C1–C7 load readout, (2) *Soundstage Gravitation* audio muffling when slouching, and (3) Continuity Camera takeover when AirPods go into the case.

## 4. Known Launch Notes
- Keep `VERSION` (`3.5.0`) aligned with your GitHub Release tag (`v3.5.0`) when publishing.
- Older `RELEASE_NOTES_v1.0.0.md` is kept for historical reference.
