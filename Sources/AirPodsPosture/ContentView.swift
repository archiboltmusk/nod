import SwiftUI
import AirPodsCore

/// AirPodsPosture: Refined Gold Standard.
/// Pure, focused 3-tab layout: Posture, Daily Rhythm, and Settings.
public struct ContentView: View {
    let motion = MotionManager.shared
    let companion = FloatingMiniDeskCompanionManager.shared
    @ObservedObject var breakTimer = ErgonomicBreakTimer.shared
    @ObservedObject var fitSentinel = AirPodsInsertionFitSentinel.shared
    
    @AppStorage("appVisualTheme") var appVisualTheme: String = "credStandard"
    @AppStorage("hasCompletedADAOnboarding") var hasCompletedADAOnboarding: Bool = false
    @State private var isShowingSettingsSheet: Bool = false
    @State private var isShowingMobilitySheet: Bool = false
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Static, zero-idle-GPU atmospheric backdrop for Liquid Glass depth
            ZStack {
                CREDPalette.canvasBg
                RadialGradient(
                    colors: [CREDPalette.electricCyan.opacity(0.14), .clear],
                    center: .topLeading,
                    startRadius: 40,
                    endRadius: 560
                )
                RadialGradient(
                    colors: [CREDPalette.emeraldPlasma.opacity(0.11), .clear],
                    center: .bottomTrailing,
                    startRadius: 60,
                    endRadius: 580
                )
            }
            .ignoresSafeArea()
            
            if !hasCompletedADAOnboarding {
                ADAOnboardingView {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                        hasCompletedADAOnboarding = true
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity,
                    removal: .opacity.combined(with: .scale(scale: 0.96))
                ))
            } else {
                NavigationStack {
                    PostureTabContentView(onStartReset: {
                        isShowingMobilitySheet = true
                    })
                    .navigationTitle("Nod")
                    .toolbar {
                        ToolbarItem(placement: .navigation) {
                            HStack(spacing: 6) {
                                Circle()
                                    .fill(motion.isSimulated ? CREDPalette.electricCyan : (motion.isConnected ? CREDPalette.emeraldPlasma : CREDPalette.phantomGray))
                                    .frame(width: 7, height: 7)
                                Text(motion.isSimulated ? "Demo" : (motion.isConnected ? "AirPods Connected" : "Standby"))
                                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                                    .foregroundColor(CREDPalette.phantomGray)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.05), in: Capsule())
                        }
                        ToolbarItemGroup(placement: .primaryAction) {
                            Button(action: {
                                isShowingMobilitySheet = true
                            }) {
                                Image(systemName: "figure.mind.and.body")
                                    .symbolRenderingMode(.hierarchical)
                            }
                            .help("2-Minute Guided Mobility Reset")
                            
                            Button(action: {
                                _ = motion.calibrateCurrentPosture(force: true)
                            }) {
                                Image(systemName: "scope")
                                    .symbolRenderingMode(.hierarchical)
                            }
                            .disabled(!motion.isConnected)
                            .help("Calibrate neutral upright (⌘⇧C)")
                            
                            Button(action: {
                                isShowingSettingsSheet = true
                            }) {
                                Image(systemName: "gearshape")
                                    .symbolRenderingMode(.hierarchical)
                            }
                            .help("Settings & Hardware")
                        }
                    }
                }
            }
            
            // Non-blocking ambient 20-20-20 Break Toast (no full-screen popup)
            if breakTimer.isBreakActive {
                VStack {
                    Spacer()
                    HStack(spacing: 14) {
                        Image(systemName: "eye")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(CREDPalette.electricCyan)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("20-20-20 eye & posture reset")
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .foregroundColor(CREDPalette.platinumWhite)
                            Text("Look 20 ft away and relax your shoulders · \(Int(breakTimer.secondsRemaining))s")
                                .font(.system(size: 11, design: .rounded).monospacedDigit())
                                .foregroundColor(CREDPalette.phantomGray)
                        }
                        Spacer(minLength: 12)
                        Button("Dismiss") {
                            breakTimer.completeBreak()
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .credCard(cornerRadius: 18, elevation: 12)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 22)
                    .frame(maxWidth: 540)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(minWidth: 1020, minHeight: 700)
        .sheet(isPresented: $fitSentinel.isFitGuidePresented) {
            AirPodsFitVerificationGuideView()
        }
        .sheet(isPresented: $isShowingMobilitySheet) {
            VStack(spacing: 0) {
                HStack {
                    Text("Guided Mobility Reset")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    Spacer()
                    Button("Done") { isShowingMobilitySheet = false }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                }
                .padding(18)
                Divider().opacity(0.2)
                DailyRhythmView()
            }
            .background(CREDPalette.canvasBg)
            .frame(minWidth: 660, minHeight: 580)
        }
        .sheet(isPresented: $isShowingSettingsSheet) {
            VStack(spacing: 0) {
                HStack {
                    Text("Settings & Hardware")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                    Spacer()
                    Button("Done") { isShowingSettingsSheet = false }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                }
                .padding(18)
                Divider().opacity(0.2)
                SettingsView(motion: motion)
            }
            .background(CREDPalette.canvasBg)
            .frame(minWidth: 680, minHeight: 620)
        }
    }
}
