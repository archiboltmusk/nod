import SwiftUI
import AppKit
import AirPodsCore

public struct SettingsView: View {
    @ObservedObject var motion: MotionManager
    @ObservedObject var haptics = SyntheticEarHapticEngine.shared
    @ObservedObject var breakTimer = ErgonomicBreakTimer.shared
    @ObservedObject var glance = GlanceAndLockAutoCalibrator.shared
    @ObservedObject var headShortcuts = HeadShortcutsActionRunner.shared
    private var dailyStore = PostureDailyStore.shared
    private var physicsTrainer = DualSensorPhysicsTrainer.shared
    
    @AppStorage("appPresentationMode") private var appPresentationMode: String = "hideWhenClosed"
    
    public init(motion: MotionManager) {
        self.motion = motion
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // 1. Coaching & Sensitivity
                VStack(alignment: .leading, spacing: 16) {
                    Label("Coaching & Sensitivity", systemImage: "slider.horizontal.3")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ACTIVE PROFILE")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(CREDPalette.phantomGray)
                        Picker("Active Profile", selection: $motion.activeProfile) {
                            ForEach(PostureProfile.allCases) { profile in
                                Text(profile.rawValue).tag(profile)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                    
                    Divider().opacity(0.18)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Slouch angle")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(CREDPalette.platinumWhite.opacity(0.92))
                            Spacer()
                            LiquidPillStepper(
                                value: Int(motion.pitchThreshold.rounded()),
                                unit: "°",
                                in: 8...35,
                                step: 1
                            ) { newVal in
                                motion.pitchThreshold = Double(newVal)
                                motion.savePreferences()
                            }
                        }
                        LiquidCapsuleSlider(
                            title: "Fine-tune sensitivity",
                            value: $motion.pitchThreshold,
                            in: 8...35,
                            step: 1,
                            unit: "°",
                            onCommit: { motion.savePreferences() }
                        )
                        Text("Sit in your most comfortable posture and tap Calibrate. Gentle drift starts at \(Int(motion.pitchThreshold.rounded()))°.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    LiquidCapsuleSlider(
                        title: "Dwell time before cue",
                        value: $motion.gracePeriodSeconds,
                        in: 5...45,
                        step: 1,
                        unit: "s",
                        onCommit: { motion.savePreferences() }
                    )
                    
                    Divider().opacity(0.18)
                    
                    Toggle("Glance & Lock Auto-Calibration", isOn: $glance.isGlanceLockEnabled)
                    
                    HStack {
                        Button("Set Neutral Upright") {
                            _ = motion.calibrateCurrentPosture(force: true)
                        }
                        .disabled(!motion.isConnected)
                        
                        Spacer()
                        
                        Button(physicsTrainer.isTrainingActive ? "Stop Camera Training" : "Train Physics (Camera + AirPods)") {
                            if physicsTrainer.isTrainingActive {
                                physicsTrainer.stopPhysicsTrainingSession()
                            } else {
                                physicsTrainer.startPhysicsTrainingSession()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    if physicsTrainer.hasCompletedPhysicsTraining {
                        Text(String(format: "Learned ear-fit pitch offset: %+.1f° • Crane ratio: %.2f cm/°", physicsTrainer.learnedEarFitPitchOffsetDeg, physicsTrainer.pitchToCraneSlopeCmPerDeg))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(22)
                .credCard(cornerRadius: 22, elevation: 10)
                
                // 2. Audio & Haptics
                VStack(alignment: .leading, spacing: 14) {
                    Label("Audio & Haptics", systemImage: "waveform.path.ecg")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    
                    Toggle("Overhead Spatial Lift Chime", isOn: $motion.soundAlertsEnabled)
                        .onChange(of: motion.soundAlertsEnabled) { _, _ in
                            motion.savePreferences()
                        }
                    
                    HStack {
                        Text("Preview Spatial Lift Cue")
                        Spacer()
                        Button("Test Cue") {
                            haptics.performTrackpadHaptic(pattern: .alignment)
                            SpatialPostureCueEngine.shared.playLiftCue(severity: 0.6)
                        }
                        .buttonStyle(.bordered)
                    }
                    
                    Toggle("MacBook Trackpad Haptics", isOn: $haptics.isTrackpadHapticEnabled)
                    
                    Toggle("Mute Cues During Calls & Meetings", isOn: $motion.muteInMeetings)
                        .onChange(of: motion.muteInMeetings) { _, _ in
                            motion.savePreferences()
                        }
                }
                .padding(22)
                .credCard(cornerRadius: 22, elevation: 10)
                
                // 3. Daily Goal & Breaks
                VStack(alignment: .leading, spacing: 14) {
                    Label("Daily Goal & Breaks", systemImage: "target")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    
                    HStack {
                        Text("Daily upright goal")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                        Spacer()
                        LiquidPillStepper(
                            value: dailyStore.dailyGoalMinutes,
                            unit: "min",
                            in: 15...480,
                            step: 15
                        ) { newVal in
                            dailyStore.dailyGoalMinutes = newVal
                        }
                    }
                    
                    Toggle("20-20-20 Eye & Posture Break Reminder", isOn: $breakTimer.isEnabled)
                }
                .padding(22)
                .credCard(cornerRadius: 22, elevation: 10)
                
                // 3.5 Head Gesture Shortcuts (Unique AirPods Mac Controller Differentiator)
                VStack(alignment: .leading, spacing: 14) {
                    Label("Head Gesture Shortcuts", systemImage: "dot.radiowaves.left.and.right")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    
                    Toggle("Enable AirPods Head Gestures", isOn: $headShortcuts.isEnabled)
                    
                    Text("Control your Mac hands-free with gentle nods, shakes, and tilts (1-Euro filtered to ignore normal desk movement).")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    HStack {
                        Text("Last gesture: \(headShortcuts.lastDetectedGesture)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("Action: \(headShortcuts.lastExecutedAction)")
                            .font(.caption.monospacedDigit())
                            .foregroundColor(CREDPalette.electricCyan)
                    }
                }
                .padding(22)
                .credCard(cornerRadius: 22, elevation: 10)
                
                // 4. App, Demo & Updates
                VStack(alignment: .leading, spacing: 14) {
                    Label("App & Updates", systemImage: "sparkles")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    
                    Picker("Dock & Menu Bar Mode", selection: $appPresentationMode) {
                        Text("Menu Bar + Dock When Open").tag("hideWhenClosed")
                        Text("Menu Bar Only").tag("menuBarOnly")
                        Text("Always Show in Dock").tag("alwaysShowDock")
                    }
                    .onChange(of: appPresentationMode) { _, _ in
                        AppDelegate.shared?.applyPresentationMode()
                    }
                    
                    Toggle("Launch at Login", isOn: $motion.launchAtLogin)
                    
                    Toggle("Demo Simulation Mode", isOn: Binding(
                        get: { motion.isSimulated },
                        set: { _ in motion.toggleSimulation() }
                    ))
                    
                    if motion.isSimulated {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Simulated Pitch")
                                Spacer()
                                Text("\(Int(motion.simulatedPitch))°").monospacedDigit()
                            }
                            Slider(value: $motion.simulatedPitch, in: -35...25, step: 1)
                            
                            HStack {
                                Text("Simulated Roll")
                                Spacer()
                                Text("\(Int(motion.simulatedRoll))°").monospacedDigit()
                            }
                            Slider(value: $motion.simulatedRoll, in: -25...25, step: 1)
                        }
                        .padding(.top, 4)
                    }
                    
                    SoftwareUpdateCardView()
                }
                .padding(22)
                .credCard(cornerRadius: 22, elevation: 10)
            }
            .padding(28)
            .frame(maxWidth: 780)
            .frame(maxWidth: .infinity)
        }
    }
}
