import SwiftUI
import AirPodsCore

public struct PostureTabContentView: View {
    @ObservedObject private var motion = MotionManager.shared
    @ObservedObject private var companion = FloatingMiniDeskCompanionManager.shared
    @ObservedObject private var fitSentinel = AirPodsInsertionFitSentinel.shared
    @ObservedObject private var fatigueProfiler = HourlyFatigueProfiler.shared
    @ObservedObject private var headShortcuts = HeadShortcutsActionRunner.shared
    @ObservedObject private var walkAwayLock = WalkAwayLockManager.shared
    @ObservedObject private var hearingMonitor = HearingSafetyMonitor.shared
    @ObservedObject private var breakTimer = ErgonomicBreakTimer.shared
    private var dailyStore = PostureDailyStore.shared
    private var physicsTrainer = DualSensorPhysicsTrainer.shared
    @State private var showsResetConfirmation = false

    private let onStartReset: (() -> Void)?

    public init(onStartReset: (() -> Void)? = nil) {
        self.onStartReset = onStartReset
    }

    public var body: some View {
        let isLive = motion.isConnected || motion.isSimulated
        let freshness = neckFreshnessPercent
        let verdictInfo = neckVerdict(for: freshness)

        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                // ROW 1 — Widescreen Mac Bento Hero: 3-Ring Triad (left) + Freshness & Live Angle Compass (right)
                HStack(alignment: .top, spacing: 18) {
                    heroPostureCard
                        .frame(maxWidth: .infinity)

                    VStack(spacing: 16) {
                        NeckFreshnessCard(
                            freshnessPercent: freshness,
                            verdict: verdictInfo.word,
                            hint: verdictInfo.hint,
                            accent: verdictInfo.color,
                            onResetAction: onStartReset
                        )

                        LiveAngleCompass(
                            deltaPitchDeg: motion.deltaPitch,
                            deltaRollDeg: motion.deltaRoll,
                            thresholdDeg: motion.pitchThreshold,
                            isLive: isLive
                        )
                    }
                    .frame(minWidth: 320, maxWidth: 400)
                }

                // ROW 2 — 4-Column Crisp Fitness & Biomechanics KPI Strip
                HStack(spacing: 14) {
                    metricCard(title: "Upright today", value: "\(Int(motion.secondsGoodPosture / 60))", unit: "min", accent: CREDPalette.emeraldPlasma)
                    metricCard(title: "Tracked", value: "\(Int(motion.secondsTracked / 60))", unit: "min", accent: CREDPalette.electricCyan)
                    metricCard(title: "Gentle nudges", value: "\(motion.slouchEventCount)", unit: "today", accent: CREDPalette.champagneGold)
                    metricCard(title: "Neck load", value: isLive ? String(format: "%.0f", estimatedCervicalLoadLbs) : "—", unit: isLive ? "lbs" : "standby", accent: estimatedCervicalLoadLbs > 27 && isLive ? CREDPalette.moltenRuby : CREDPalette.emeraldPlasma)
                }

                // ROW 3 — 2-Column Rich Graphical Analytics (24h Drift Chart + Weekly Goal & Avg Baseline)
                HStack(alignment: .top, spacing: 18) {
                    HourlyDriftChart(hourlyPoorSeconds: fatigueProfiler.hourlyPoorSeconds)
                        .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Text("Daily upright goal")
                                .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                                .foregroundColor(CREDPalette.platinumWhite)
                            Spacer()
                            Text("\(dailyStore.todayUprightMinutes) / \(dailyStore.dailyGoalMinutes) min")
                                .font(.system(size: 12.5, weight: .medium, design: .rounded).monospacedDigit())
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
                            values: dailyStore.last7DayProgress,
                            labels: dailyStore.last7DayLabels
                        )
                        .padding(.top, 2)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .credCard(cornerRadius: 24, elevation: 8)
                }

                // ROW 4 — AirPods Superpowers Strip (shows Nod is an AirPods Desk OS, not just a tilt gauge)
                HStack(spacing: 14) {
                    powerToggleTile(
                        icon: "dot.radiowaves.left.and.right",
                        title: "Head gestures",
                        subtitle: headShortcuts.isEnabled ? "Nod & shake active" : "Hands-free Mac control",
                        isOn: $headShortcuts.isEnabled,
                        accent: CREDPalette.electricCyan
                    )
                    powerToggleTile(
                        icon: "lock.shield",
                        title: "Walk-away lock",
                        subtitle: walkAwayLock.isEnabled ? "Auto-locks after \(Int(walkAwayLock.gracePeriodSeconds))s" : "Lock Mac when you leave",
                        isOn: $walkAwayLock.isEnabled,
                        accent: CREDPalette.champagneGold
                    )
                    powerToggleTile(
                        icon: "eye",
                        title: "20-20-20 breaks",
                        subtitle: breakTimer.isEnabled ? "Ambient toast active" : "Gentle eye reset reminders",
                        isOn: $breakTimer.isEnabled,
                        accent: CREDPalette.emeraldPlasma
                    )
                    // Live Hearing Safety Telemetry Tile (WHO daily dose)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Image(systemName: "ear.and.waveform")
                                .symbolRenderingMode(.hierarchical)
                                .foregroundColor(hearingMonitor.isVolumeDangerous ? CREDPalette.moltenRuby : CREDPalette.emeraldPlasma)
                            Spacer()
                            Text("\(hearingMonitor.estimatedDecibels) dB")
                                .font(.system(size: 12, weight: .semibold, design: .rounded).monospacedDigit())
                                .foregroundColor(hearingMonitor.isVolumeDangerous ? CREDPalette.moltenRuby : CREDPalette.platinumWhite)
                        }
                        Text("Hearing safety")
                            .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                            .foregroundColor(CREDPalette.platinumWhite)
                        Text(String(format: "%.0f%% WHO daily dose", hearingMonitor.dailyDosePercentage))
                            .font(.system(size: 10.5, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .credCard(cornerRadius: 20, elevation: 6)
                }

                HStack(spacing: 18) {
                    Button("AirPods fit guide") {
                        fitSentinel.isFitGuidePresented = true
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray)

                    Button("Reset today’s stats") {
                        showsResetConfirmation = true
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray.opacity(0.85))

                    Spacer()
                }
                .padding(.horizontal, 4)
            }
            .padding(24)
            .frame(maxWidth: 1180)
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
            if motion.postureScore >= 65 { return "Gentle drift" }
            return "Lift gently"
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

            NodActivityTriad(
                alignedProgress: dailyStore.goalProgress,
                mobilityProgress: min(1.0, Double(max(0, motion.slouchEventCount == 0 && isLive ? 1 : 0)) * 0.45 + (motion.isCalibrated ? 0.55 : 0.2)),
                rhythmProgress: isLive ? Double(motion.postureScore) / 100.0 : 0.0,
                score: motion.postureScore,
                isLive: isLive,
                headline: ringHeadline,
                subtitle: "Put on AirPods"
            )

            // Compact 3-Ring Legend (Apple Fitness+ style)
            HStack(spacing: 18) {
                ringLegend("Aligned", color: CREDPalette.emeraldPlasma)
                ringLegend("Mobility", color: CREDPalette.electricCyan)
                ringLegend("Rhythm", color: CREDPalette.moltenRuby)
            }

            Text(isLive && !motion.isCalibrated ? "Grow tall · tuck chin slightly · eyes level · tap Calibrate." : statusDetail)
                .font(.system(size: 13.5, weight: .regular, design: .rounded))
                .foregroundColor(CREDPalette.phantomGray)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)

            sessionAction
                .padding(.top, 2)

            if physicsTrainer.isTrainingActive {
                VStack(spacing: 6) {
                    ProgressView(value: physicsTrainer.trainingProgress)
                        .tint(CREDPalette.electricCyan)
                        .frame(maxWidth: 260)
                    HStack(spacing: 8) {
                        Text("On-device 10s alignment check (never recorded)…")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                        Button("Stop") {
                            physicsTrainer.stopPhysicsTrainingSession()
                        }
                        .buttonStyle(.borderless)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                    }
                }
                .padding(.top, 2)
            } else if isLive {
                Button(action: {
                    physicsTrainer.startPhysicsTrainingSession()
                }) {
                    Label(
                        physicsTrainer.hasCompletedPhysicsTraining ? "Re-run 10s camera check" : "Optional 10s camera check",
                        systemImage: "camera.aperture"
                    )
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray)
                }
                .buttonStyle(.plain)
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
                .padding(.top, 4)
            }
        }
        .padding(26)
        .frame(maxWidth: .infinity)
        .credCard(cornerRadius: 28, elevation: 14, glowColor: isLive ? tier.accentColor : .clear)
    }

    /// Approximate cervical load in lbs from forward head tilt (Hansraj curve: ~10–60 lbs).
    private var estimatedCervicalLoadLbs: Double {
        let deg = max(0, min(60, abs(motion.deltaPitch)))
        return 10.0 + (deg / 60.0) * 50.0
    }

    private var neckFreshnessPercent: Int {
        let isLive = motion.isConnected || motion.isSimulated
        guard isLive else { return 100 }
        let drain = min(70, Int((motion.secondsSlouching / 60.0) * 6.0) + motion.slouchEventCount * 4)
        let boost = min(20, Int((motion.secondsGoodPosture / 60.0) * 0.5))
        return max(15, min(100, 100 - drain + boost - (100 - motion.postureScore) / 3))
    }

    private func neckVerdict(for freshness: Int) -> (word: String, hint: String, color: Color) {
        if !(motion.isConnected || motion.isSimulated) {
            return ("Ready", "Put on AirPods to start tracking your neck freshness.", CREDPalette.emeraldPlasma)
        }
        if freshness >= 70 {
            return ("Aligned", "Easy rhythm — keep your shoulders soft.", CREDPalette.emeraldPlasma)
        }
        if freshness >= 45 {
            return ("Reset", "A gentle 30-second chin tuck will recharge your neck.", CREDPalette.champagneGold)
        }
        return ("Break", "Stand up for a 2-minute mobility reset to recharge.", CREDPalette.moltenRuby)
    }

    private func powerToggleTile(
        icon: String,
        title: String,
        subtitle: String,
        isOn: Binding<Bool>,
        accent: Color
    ) -> some View {
        Button(action: { isOn.wrappedValue.toggle() }) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: icon)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(isOn.wrappedValue ? accent : CREDPalette.phantomGray)
                    Spacer()
                    Circle()
                        .fill(isOn.wrappedValue ? accent : Color.white.opacity(0.14))
                        .frame(width: 8, height: 8)
                }
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                    .foregroundColor(CREDPalette.platinumWhite)
                Text(subtitle)
                    .font(.system(size: 10.5, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray)
                    .lineLimit(1)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .credCard(cornerRadius: 20, elevation: 6, glowColor: isOn.wrappedValue ? accent : .clear)
        }
        .buttonStyle(.plain)
    }

    private var vulnerableHourLabel: String? {
        let pairs = fatigueProfiler.hourlyPoorSeconds.enumerated()
        guard let peak = pairs.max(by: { $0.element < $1.element }), peak.element >= 30 else {
            return nil
        }
        func fmt(_ h: Int) -> String {
            let norm = h % 24
            let suffix = norm < 12 ? "AM" : "PM"
            let h12 = norm % 12 == 0 ? 12 : norm % 12
            return "\(h12) \(suffix)"
        }
        return "\(fmt(peak.offset))–\(fmt(peak.offset + 1))"
    }

    private func ringLegend(_ label: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
            Text(label)
                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                .foregroundColor(CREDPalette.phantomGray)
        }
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
                    .contentTransition(.numericText())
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
