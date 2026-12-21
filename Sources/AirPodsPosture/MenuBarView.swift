import SwiftUI

public struct MenuBarView: View {
    @ObservedObject var motion: MotionManager
    @ObservedObject var audioMonitor = AudioEnvironmentMonitor.shared
    @ObservedObject var breakTimer = ErgonomicBreakTimer.shared
    @ObservedObject var calibrator = AutonomousAutoCalibrator.shared
    @ObservedObject var miniDesk = FloatingMiniDeskCompanionManager.shared
    @ObservedObject var inCase = AirPodsInCaseLifecycleManager.shared
    @ObservedObject var callSentinel = CallActivitySentinel.shared
    @ObservedObject var wearSentinel = AirPodsWearStateSentinel.shared
    let openDashboard: () -> Void
    
    public init(motion: MotionManager, openDashboard: @escaping () -> Void) {
        self.motion = motion
        self.openDashboard = openDashboard
    }
    
    private var statusColor: Color {
        if LocomotionFilter.shared.state == .walkingOrMoving { return CREDPalette.emeraldPlasma }
        switch motion.postureState {
        case .optimal: return CREDPalette.emeraldPlasma    // Calming Teal #26A69A
        case .warning: return CREDPalette.champagneGold    // Soft Yellow #F6C453
        case .slouching: return CREDPalette.moltenRuby     // Soft Coral #FF8A65 (no harsh red)
        case .snoozed: return CREDPalette.electricCyan
        case .disconnected: return CREDPalette.phantomGray
        }
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 1. Calm Hero Status Card (Apple Control Center glass)
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(statusColor.opacity(0.18))
                        .frame(width: 36, height: 36)
                    Image(systemName: motion.isConnected ? (motion.postureState == .slouching ? "figure.stand" : "checkmark") : "airpodsmax")
                        .font(.system(size: 15, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(statusColor)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text(headerTitle)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    Text(headerSubtitle)
                        .font(.system(size: 11, design: .rounded).monospacedDigit())
                        .foregroundColor(motion.isSnoozed ? CREDPalette.electricCyan : CREDPalette.phantomGray)
                }

                Spacer()

                Text("\(motion.postureScore)%")
                    .font(.system(size: 20, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundColor(statusColor)
                    .contentTransition(.numericText())
            }
            .padding(12)
            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(CREDPalette.specularRimStroke, lineWidth: 0.6))

            // Context Notices (only shown when active)
            if LocomotionFilter.shared.state == .walkingOrMoving {
                contextPill(icon: "figure.walk", text: "Walking — cues paused", color: CREDPalette.emeraldPlasma)
            } else if callSentinel.isInCall {
                contextPill(icon: "phone.bubble.fill", text: callSentinel.statusMessage, color: CREDPalette.electricCyan)
            } else if audioMonitor.isMicrophoneInUse {
                contextPill(icon: "mic.fill", text: "Call active — chimes muted", color: CREDPalette.electricCyan)
            } else if wearSentinel.isRestingOnNeck {
                contextPill(icon: "pause.circle.fill", text: wearSentinel.statusMessage, color: CREDPalette.emeraldPlasma)
            } else if abs(motion.deltaYaw) > 22 && motion.isConnected {
                contextPill(icon: "arrow.left.and.right", text: "Second monitor / side glance", color: CREDPalette.champagneGold)
            }

            if inCase.isCountingDownToQuit {
                HStack(spacing: 8) {
                    Image(systemName: "timer").foregroundColor(CREDPalette.champagneGold)
                    Text("AirPods in case · quitting in \(inCase.quitCountdownRemaining)s")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                    Spacer()
                    Button("Cancel") { inCase.cancelQuitCountdown() }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                }
                .padding(8)
                .background(CREDPalette.champagneGold.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }

            // 2. Control Center 3-Tile Quick Actions (replaces 9 stacked gray buttons)
            HStack(spacing: 8) {
                quickTile(
                    icon: "scope",
                    label: "Calibrate",
                    isActive: motion.isConnected,
                    accent: CREDPalette.emeraldPlasma
                ) {
                    calibrator.triggerInstantDoubleNodCalibration()
                }
                .disabled(!motion.isConnected)

                quickTile(
                    icon: motion.isTracking ? "pause.fill" : "play.fill",
                    label: motion.isTracking ? "Pause" : "Resume",
                    isActive: motion.isTracking,
                    accent: CREDPalette.electricCyan
                ) {
                    if motion.isTracking { motion.stopTracking() } else { motion.startTracking() }
                }

                quickTile(
                    icon: "moon.zzz.fill",
                    label: motion.isSnoozed ? "Unsnooze" : "Snooze 15m",
                    isActive: motion.isSnoozed,
                    accent: CREDPalette.champagneGold
                ) {
                    if motion.isSnoozed { motion.clearSnooze() } else { motion.snooze(minutes: 15) }
                }
            }

            // 3. Clean Borderless Meta Row (Profile + Next Break)
            HStack {
                Menu {
                    ForEach(PostureProfile.allCases) { profile in
                        Button(action: { motion.activeProfile = profile }) {
                            Label(profile.rawValue, systemImage: motion.activeProfile == profile ? "checkmark" : profile.icon)
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: motion.activeProfile.icon)
                        Text(motion.activeProfile.rawValue)
                            .lineLimit(1)
                    }
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray)
                }
                .menuStyle(.borderlessButton)
                .fixedSize()

                Spacer()

                if breakTimer.isEnabled {
                    Text(breakTimer.isBreakDue ? "Break due" : "Break \(Int(ceil(breakTimer.secondsRemaining / 60)))m")
                        .font(.system(size: 11, weight: .medium, design: .rounded).monospacedDigit())
                        .foregroundColor(breakTimer.isBreakDue ? CREDPalette.champagneGold : CREDPalette.phantomGray)
                }
            }
            .padding(.horizontal, 4)

            Divider().opacity(0.22)

            // 4. Minimal Footer Actions (borderless, zero clutter)
            VStack(spacing: 2) {
                popoverRow(icon: "macwindow", title: "Open Nod Dashboard") {
                    openDashboard()
                }
                popoverRow(icon: "power", title: "Quit Nod", isSubtle: true) {
                    AppDelegate.isExplicitQuitFromMenuBar = true
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .padding(14)
        .frame(width: 288)
    }

    private func quickTile(icon: String, label: String, isActive: Bool, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundColor(isActive ? accent : CREDPalette.platinumWhite.opacity(0.75))
                Text(label)
                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.platinumWhite.opacity(0.88))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isActive ? accent.opacity(0.14) : Color.white.opacity(0.055))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isActive ? accent.opacity(0.32) : Color.white.opacity(0.09), lineWidth: 0.6)
            )
        }
        .buttonStyle(.plain)
    }

    private func popoverRow(icon: String, title: String, isSubtle: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: icon)
                    .font(.system(size: 12.5, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundColor(isSubtle ? CREDPalette.phantomGray : CREDPalette.platinumWhite.opacity(0.85))
                    .frame(width: 16)
                Text(title)
                    .font(.system(size: 12.5, weight: .medium, design: .rounded))
                    .foregroundColor(isSubtle ? CREDPalette.phantomGray : CREDPalette.platinumWhite)
                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    private var headerTitle: String {
        if !motion.isConnected { return "Standby" }
        if LocomotionFilter.shared.state == .walkingOrMoving { return "Walking" }
        switch motion.postureState {
        case .optimal: return "Aligned"
        case .warning: return "Gentle drift"
        case .slouching: return "Lift gently"
        case .snoozed: return "Snoozed"
        case .disconnected: return "Standby"
        }
    }
    
    private var headerSubtitle: String {
        if motion.isSnoozed { return "Resumes in \(Int(ceil(motion.snoozeTimeRemaining / 60)))m" }
        if motion.isConnected { return "Pitch \(Int(motion.deltaPitch))° · Roll \(Int(motion.deltaRoll))°" }
        return "Put on AirPods to begin"
    }
    
    private func contextPill(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.caption)
            Text(text)
                .font(.caption.bold())
                .foregroundColor(color)
                .lineLimit(1)
        }
        .padding(6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.12))
        .cornerRadius(6)
    }
}
