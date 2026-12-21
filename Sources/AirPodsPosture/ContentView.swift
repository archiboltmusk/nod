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
    @State private var selectedTab: TabItem = .posture
    @State private var isShowingOnboardingSheet: Bool = false
    
    public enum TabItem: String, CaseIterable, Identifiable {
        case posture = "Posture Monitor"
        case rhythm = "Daily Rhythm & Mobility"
        case settings = "Settings & Hardware"
        
        public var id: String { rawValue }
        
        public var icon: String {
            switch self {
            case .posture: return "person.crop.artzone"
            case .rhythm: return "figure.mind.and.body"
            case .settings: return "gearshape.2.fill"
            }
        }
        
        public var iconColor: Color {
            switch self {
            case .posture: return CREDPalette.emeraldPlasma
            case .rhythm: return CREDPalette.electricCyan
            case .settings: return CREDPalette.champagneGold
            }
        }
    }
    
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
                    endRadius: 520
                )
                RadialGradient(
                    colors: [CREDPalette.emeraldPlasma.opacity(0.10), .clear],
                    center: .bottomTrailing,
                    startRadius: 60,
                    endRadius: 540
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
                NavigationSplitView {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("AirPods Posture")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                            .padding(.horizontal, 14)
                            .padding(.top, 14)
                            .padding(.bottom, 6)

                        ForEach(TabItem.allCases) { tab in
                            sidebarRow(tab)
                        }

                        Spacer()

                        Divider()
                            .opacity(0.2)
                            .padding(.horizontal, 12)

                        // Sidebar Footer: Live Hardware Connection Indicator
                        SidebarConnectionFooterView()
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 6)
                    .navigationTitle("AirPods Posture")
                    .navigationSplitViewColumnWidth(min: 224, ideal: 240, max: 270)
                } detail: {
                    Group {
                        switch selectedTab {
                        case .posture:
                            PostureTabContentView()
                        case .rhythm:
                            DailyRhythmView()
                        case .settings:
                            SettingsView(motion: motion)
                        }
                    }
                    .navigationTitle(selectedTab.rawValue)
                    .toolbar {
                        ToolbarItemGroup(placement: .primaryAction) {
                            Button(action: {
                                isShowingOnboardingSheet = true
                            }) {
                                Image(systemName: "sparkles")
                                    .foregroundColor(CREDPalette.emeraldPlasma)
                            }
                            .help("Apple Design Award Onboarding Tour")
                            
                            Button(action: {
                                companion.toggleCompanion()
                            }) {
                                Image(systemName: "person.crop.artzone")
                                    .foregroundColor(companion.isCompanionVisible ? CREDPalette.emeraldPlasma : .secondary)
                            }
                            .help("Float Posture Buddy on Desktop")
                            
                            Button(action: {
                                _ = motion.calibrateCurrentPosture(force: true)
                            }) {
                                Image(systemName: "scope")
                            }
                            .disabled(!motion.isConnected)
                            .help("Calibrate neutral upright (⌘⇧C)")
                        }
                    }
                }
            }
            
            // Fullscreen 20-20-20 Break Overlay
            if breakTimer.isBreakActive {
                ZStack {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Image(systemName: "eye.fill")
                            .font(.system(size: 64))
                            .foregroundColor(CREDPalette.electricCyan)
                        
                        Text("20-20-20 Ergonomic Eye & Posture Reset")
                            .font(.title.bold())
                            .foregroundColor(CREDPalette.platinumWhite)
                        
                        Text("Look at an object 20 feet (6m) away for 20 seconds. Roll your shoulders and gently extend your cervical spine.")
                            .font(.body)
                            .foregroundColor(CREDPalette.phantomGray)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 450)
                        
                        Text("\(Int(breakTimer.secondsRemaining))s")
                            .font(.system(size: 48, weight: .heavy, design: .monospaced))
                            .foregroundColor(CREDPalette.electricCyan)
                        
                        Button("Skip Break") {
                            breakTimer.completeBreak()
                        }
                        .buttonStyle(.bordered)
                        .tint(CREDPalette.electricCyan)
                    }
                    .padding(40)
                    .credCard(cornerRadius: 24, elevation: 20)
                }
                .transition(.opacity)
            }
        }
        .frame(minWidth: 1000, minHeight: 680)
        .sheet(isPresented: $fitSentinel.isFitGuidePresented) {
            AirPodsFitVerificationGuideView()
        }
        .sheet(isPresented: $isShowingOnboardingSheet) {
            ADAOnboardingView {
                isShowingOnboardingSheet = false
            }
            .frame(minWidth: 820, minHeight: 600)
        }
    }
    
    @ViewBuilder
    private func sidebarRow(_ tab: TabItem) -> some View {
        let isSelected = selectedTab == tab
        Button(action: {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                selectedTab = tab
            }
        }) {
            HStack(spacing: 10) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? tab.iconColor : CREDPalette.phantomGray)
                    .frame(width: 20)
                Text(tab.rawValue)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .medium, design: .rounded))
                    .foregroundColor(isSelected ? CREDPalette.platinumWhite : CREDPalette.platinumWhite.opacity(0.72))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(
                Group {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.10))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(CREDPalette.specularRimStroke, lineWidth: 0.6)
                            )
                    } else {
                        Color.clear
                    }
                }
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
