import SwiftUI

public struct DailyRhythmView: View {
    @ObservedObject var motion = MotionManager.shared
    private var dailyStore = PostureDailyStore.shared
    
    public init() {}
    
    public var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 1. Sleek Daily Upright Progress Glass Card
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("TODAY'S UPRIGHT FOCUS")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .foregroundColor(CREDPalette.phantomGray)
                            Text("\(dailyStore.todayUprightMinutes) / \(dailyStore.dailyGoalMinutes) min")
                                .font(.system(size: 26, weight: .semibold, design: .rounded).monospacedDigit())
                                .foregroundColor(CREDPalette.platinumWhite)
                        }
                        Spacer()
                        Stepper(
                            "Goal: \(dailyStore.dailyGoalMinutes)m",
                            value: Binding(
                                get: { dailyStore.dailyGoalMinutes },
                                set: { dailyStore.dailyGoalMinutes = $0 }
                            ),
                            in: 15...480,
                            step: 15
                        )
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(CREDPalette.phantomGray)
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
                }
                .padding(24)
                .credCard(cornerRadius: 24, elevation: 10)
                
                // 2. Guided Mobility Routine Glass Card
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Image(systemName: "figure.mind.and.body")
                            .foregroundColor(CREDPalette.electricCyan)
                            .font(.system(size: 13, weight: .semibold))
                        Text("GUIDED MOBILITY RESET · 2 MIN")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundColor(CREDPalette.phantomGray)
                        Spacer()
                    }
                    
                    StretchCoachView(motion: motion)
                        .frame(maxWidth: .infinity)
                }
                .padding(24)
                .credCard(cornerRadius: 24, elevation: 10)
            }
            .padding(28)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
    }
}
