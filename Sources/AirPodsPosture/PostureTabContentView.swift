import SwiftUI
import AirPodsCore

public struct PostureTabContentView: View {
    @ObservedObject private var motion = MotionManager.shared
    @ObservedObject private var companion = FloatingMiniDeskCompanionManager.shared
    @ObservedObject private var fitSentinel = AirPodsInsertionFitSentinel.shared
    private var dailyStore = PostureDailyStore.shared
    private var physicsTrainer = DualSensorPhysicsTrainer.shared
    @State private var showsResetConfirmation = false
    @State private var showsRigInspector = false

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 1. Bevel / Livity Hero Card (everything essential above the fold)
                heroPostureCard

                // 2. Calm 3-Tile Metrics + 7-Day Alignment Sparkline
                HStack(spacing: 14) {
                    metricCard(title: "Upright", value: "\(Int(motion.secondsGoodPosture / 60))", unit: "min", accent: CREDPalette.emeraldPlasma)
                    metricCard(title: "Tracked", value: "\(Int(motion.secondsTracked / 60))", unit: "min", accent: CREDPalette.electricCyan)
                    metricCard(title: "Drift cues", value: "\(motion.slouchEventCount)", unit: "today", accent: CREDPalette.champagneGold)
                }

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Daily upright goal")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(CREDPalette.platinumWhite)
                        Spacer()
                        Text("\(dailyStore.todayUprightMinutes) of \(dailyStore.dailyGoalMinutes) min")
                            .font(.system(size: 13, weight: .medium, design: .rounded).monospacedDigit())
                            .foregroundColor(CREDPalette.phantomGray)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.white.opacity(0.08))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [CREDPalette.emeraldPlasma, CREDPalette.electricCyan],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(8, geo.size.width * min(1.0, max(0.0, dailyStore.goalProgress))))
                        }
                    }
                    .frame(height: 8)

                    WeeklyAlignmentRibbon(
                        values: [0.32, 0.54, 0.48, 0.72, 0.65, 0.80, max(0.08, dailyStore.goalProgress)]
                    )
                    .padding(.top, 4)
                }
                .padding(22)
                .credCard(cornerRadius: 24, elevation: 8)

                // 3. Optional 3D / Telemetry Inspector (collapsed by default for calm clarity)
                DisclosureGroup(isExpanded: $showsRigInspector) {
                    PostureVisualizerView(motion: motion)
                        .padding(.top, 12)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "cube.transparent")
                            .foregroundColor(CREDPalette.electricCyan)
                        Text("3D rig & raw sensor telemetry")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(CREDPalette.platinumWhite.opacity(0.88))
                    }
                }
                .padding(18)
                .credCard(cornerRadius: 20, elevation: 6)

                HStack {
                    Menu {
                        Button(companion.isCompanionVisible ? "Hide Posture Buddy" : "Show Posture Buddy") {
                            companion.toggleCompanion()
                        }
                        Button("AirPods fit guide") {
                            fitSentinel.isFitGuidePresented = true
                        }
                        Button("Test spatial lift cue") {
                            SpatialPostureCueEngine.shared.playLiftCue(severity: 0.6)
                        }
                        Button(physicsTrainer.isTrainingActive ? "Stop Camera + AirPods Training" : "Train Physics (Camera + AirPods)") {
                            if physicsTrainer.isTrainingActive {
                                physicsTrainer.stopPhysicsTrainingSession()
                            } else {
                                physicsTrainer.startPhysicsTrainingSession()
                            }
                        }
                        Divider()
                        Button("Reset today’s stats", role: .destructive) {
                            showsResetConfirmation = true
                        }
                    } label: {
                        Label("More actions", systemImage: "ellipsis.circle")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    Spacer()
                }
            }
            .padding(28)
            .frame(maxWidth: 880)
            .frame(maxWidth: .infinity)
        }
        .confirmationDialog("Reset today’s stats?", isPresented: $showsResetConfirmation) {
            Button("Reset stats", role: .destructive) {
                motion.secondsTracked = 0
                motion.secondsGoodPosture = 0
                motion.secondsSlouching = 0
                motion.slouchEventCount = 0
                dailyStore.resetToday()
            }
        } message: {
            Text("This clears the current tracking totals and drift count.")
        }
    }

    private func angle(_ degrees: Double) -> String {
        guard degrees.isFinite else { return "Unavailable" }
        return String(format: "%+.1f°", degrees)
    }

    private var heroPostureCard: some View {
        let isLive = motion.isConnected || motion.isSimulated
        let tier = CREDPostureTier.from(score: motion.postureScore)
        let ringHeadline: String = {
            if !isLive { return "Standby" }
            if motion.postureScore >= 85 { return "Aligned" }
            if motion.postureScore >= 65 { return "Drifting" }
            return "Slouching"
        }()

        return VStack(spacing: 16) {
            HStack {
                HStack(spacing: 7) {
                    Circle()
                        .fill(isLive ? tier.accentColor : CREDPalette.phantomGray)
                        .frame(width: 7, height: 7)
                    Text(motion.isSimulated ? "Demo simulation" : (motion.isConnected ? "Live IMU" : "AirPods disconnected"))
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(CREDPalette.phantomGray)
                }
                Spacer()
                Text(motion.activeProfile.rawValue)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.platinumWhite.opacity(0.75))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.white.opacity(0.06)))
            }

            BevelPostureRing(
                score: motion.postureScore,
                isLive: isLive,
                headline: ringHeadline,
                subtitle: "Put on AirPods",
                accent: isLive ? tier.accentColor : CREDPalette.phantomGray
            )

            Text(statusDetail)
                .font(.system(size: 14, weight: .regular, design: .rounded))
                .foregroundColor(CREDPalette.phantomGray)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            sessionAction
                .padding(.top, 2)

            if let interlock = motion.calibrationInterlockAlert {
                HStack(alignment: .firstTextBaseline) {
                    Label(interlock, systemImage: "exclamationmark.triangle")
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button("Dismiss") {
                        motion.calibrationInterlockAlert = nil
                    }
                    .buttonStyle(.borderless)
                }
                .font(.callout)
                .foregroundStyle(CREDPalette.champagneGold)
                .padding(.top, 4)
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity)
        .credCard(cornerRadius: 28, elevation: 14, glowColor: isLive ? tier.accentColor : .clear)
    }

    private func metricCard(title: String, value: String, unit: String, accent: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(CREDPalette.phantomGray)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundColor(CREDPalette.platinumWhite)
                Text(unit)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(accent)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .credCard(cornerRadius: 20, elevation: 6)
    }

    private func metric(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.callout)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.semibold).monospacedDigit())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sessionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(statusTitle)
                        .font(.title2.weight(.semibold))
                    Text(statusDetail)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)
                sessionAction
            }

            if physicsTrainer.isTrainingActive {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Label("Camera + AirPods Physics Training", systemImage: "camera.aperture")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(CREDPalette.electricCyan)
                        Spacer()
                        Button("Stop") {
                            physicsTrainer.stopPhysicsTrainingSession()
                        }
                        .buttonStyle(.borderless)
                        .font(.caption)
                    }
                    ProgressView(value: physicsTrainer.trainingProgress)
                        .tint(CREDPalette.electricCyan)
                    Text("Learning your ear-fit offset and forward-head translation curve...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 4)
            }
            
            if let interlock = motion.calibrationInterlockAlert {
                HStack(alignment: .firstTextBaseline) {
                    Label(interlock, systemImage: "exclamationmark.triangle")
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button("Dismiss") {
                        motion.calibrationInterlockAlert = nil
                    }
                    .buttonStyle(.borderless)
                }
                .font(.callout)
                .foregroundStyle(CREDPalette.champagneGold)
            }
        }
        .padding(20)
        .credCard(cornerRadius: 16, elevation: 6)
    }

    private var statusTitle: String {
        if motion.isSimulated { return "Demo mode" }
        if !motion.isTracking { return "Tracking stopped" }
        if !motion.isConnected { return "Connect your AirPods" }
        if !motion.isCalibrated { return "Set your baseline" }
        if LocomotionFilter.shared.state == .walkingOrMoving { return "Paused • Walking Detected" }
        if motion.isSnoozed { return "Reminders snoozed" }
        return "Tracking head angle"
    }

    private var statusDetail: String {
        if motion.isSimulated { return "The displayed angles are simulated." }
        if !motion.isTracking { return "Start tracking to resume live head-angle feedback." }
        if !motion.isConnected { return "Wear your AirPods and connect them to this Mac." }
        if !motion.isCalibrated { return "Look where you normally work and hold still while you calibrate." }
        if LocomotionFilter.shared.state == .walkingOrMoving { return "Desk posture alerts pause automatically while you walk or pace." }
        if motion.isSnoozed { return "You can resume reminders whenever you’re ready." }
        if physicsTrainer.diagnosis != .aligned { return physicsTrainer.diagnosis.coachingTip }
        return "Your head angle is measured relative to your calibrated position."
    }

    @ViewBuilder
    private var sessionAction: some View {
        if motion.isSimulated {
            Button("Exit demo") { motion.toggleSimulation() }
                .buttonStyle(.borderedProminent)
        } else if !motion.isTracking {
            Button("Start tracking") { motion.startTracking() }
                .buttonStyle(.borderedProminent)
        } else if !motion.isConnected {
            Button("Try demo") { motion.toggleSimulation() }
                .buttonStyle(.bordered)
        } else {
            if !motion.isCalibrated {
                Button("Calibrate") { calibrate() }
                    .buttonStyle(.borderedProminent)
            } else if motion.isSnoozed {
                Button("Resume reminders") { motion.clearSnooze() }
                    .buttonStyle(.borderedProminent)
            } else {
                Menu("Session actions") {
                    Button("Recalibrate") { calibrate() }
                    Button("Snooze reminders for 5 minutes") { motion.snooze(minutes: 5) }
                    Button("Snooze reminders for 15 minutes") { motion.snooze(minutes: 15) }
                    Button("Snooze reminders for 30 minutes") { motion.snooze(minutes: 30) }
                }
                .fixedSize()
            }
        }
    }

    private func calibrate() {
        _ = motion.calibrateCurrentPosture()
    }
}
