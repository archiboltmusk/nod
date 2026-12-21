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
                            Text("Today's upright focus")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(CREDPalette.phantomGray)
                            Text("\(dailyStore.todayUprightMinutes) / \(dailyStore.dailyGoalMinutes) min")
                                .font(.system(size: 28, weight: .semibold, design: .rounded).monospacedDigit())
                                .foregroundColor(CREDPalette.platinumWhite)
                        }
                        Spacer()
                        Text("\(Int((dailyStore.goalProgress * 100).rounded()))%")
                            .font(.system(size: 15, weight: .semibold, design: .rounded).monospacedDigit())
                            .foregroundColor(CREDPalette.emeraldPlasma)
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

                // 3. Daily 1-Line Desk Ergonomics Tip (fixes "apps don't address root cause")
                HStack(spacing: 10) {
                    Image(systemName: "lightbulb.fill")
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(CREDPalette.champagneGold)
                    Text(dailyErgonomicTip)
                        .font(.system(size: 12.5, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite.opacity(0.82))
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 13)
                .credCard(cornerRadius: 16, elevation: 4)
            }
            .padding(28)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
    }

    private var dailyErgonomicTip: String {
        let tips = [
            "Raise the top third of your display to eye level to cut forward neck load nearly in half.",
            "Pull your keyboard closer so your elbows rest gently at 90° without reaching forward.",
            "Unclench your jaw and drop your shoulders away from your ears for 5 slow breaths.",
            "Keep both feet flat on the floor—crossing legs subtly rotates your pelvis and pulls your head forward.",
            "A 30-second chin tuck every hour retrains deep neck flexors faster than any reminder alone."
        ]
        let dayIndex = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return tips[dayIndex % tips.count]
    }
}
