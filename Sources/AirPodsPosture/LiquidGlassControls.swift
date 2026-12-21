import SwiftUI

// MARK: - Bevel / Livity-Inspired Low-Power Precision Controls & Hero Ring

/// Serene, hardware-light posture ring inspired by Bevel, Livity, and Apple Health.
/// Uses pure SwiftUI Circle().trim() with zero continuous GPU animation loops.
public struct BevelPostureRing: View {
    public let score: Int
    public let isLive: Bool
    public let headline: String
    public let subtitle: String
    public let accent: Color

    public init(score: Int, isLive: Bool, headline: String, subtitle: String, accent: Color) {
        self.score = max(0, min(100, score))
        self.isLive = isLive
        self.headline = headline
        self.subtitle = subtitle
        self.accent = accent
    }

    private var progress: Double {
        isLive ? Double(score) / 100.0 : 0.0
    }

    public var body: some View {
        ZStack {
            // Subtle outer ambient halo (static, zero GPU cost)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [(isLive ? accent : CREDPalette.phantomGray).opacity(0.18), .clear],
                        center: .center,
                        startRadius: 56,
                        endRadius: 122
                    )
                )
                .frame(width: 244, height: 244)

            // Recessed glass track
            Circle()
                .stroke(Color.white.opacity(0.08), lineWidth: 16)
                .frame(width: 190, height: 190)

            // Active precision arc
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            accent.opacity(0.65),
                            accent,
                            CREDPalette.electricCyan
                        ]),
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(270)
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 190, height: 190)
                .animation(.spring(response: 0.48, dampingFraction: 0.86), value: progress)

            // Inner readout (Bevel-style calm hierarchy)
            VStack(spacing: 4) {
                if isLive {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(score)")
                            .font(.system(size: 56, weight: .semibold, design: .rounded).monospacedDigit())
                            .foregroundColor(CREDPalette.platinumWhite)
                        Text("%")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                    }
                    Text(headline)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundColor(accent)
                } else {
                    Image(systemName: "airpodsmax")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(CREDPalette.platinumWhite.opacity(0.62))
                        .padding(.bottom, 2)
                    Text(headline)
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite.opacity(0.88))
                    Text(subtitle)
                        .font(.system(size: 11, weight: .regular, design: .rounded))
                        .foregroundColor(CREDPalette.phantomGray)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: 148)
        }
    }
}

/// Smooth tickless capsule slider replacing dated macOS tick-mark sliders.
public struct LiquidCapsuleSlider: View {
    public let title: String
    @Binding public var value: Double
    public let range: ClosedRange<Double>
    public let step: Double
    public let unit: String
    public var onCommit: (() -> Void)?

    public init(
        title: String,
        value: Binding<Double>,
        in range: ClosedRange<Double>,
        step: Double = 1,
        unit: String = "",
        onCommit: (() -> Void)? = nil
    ) {
        self.title = title
        self._value = value
        self.range = range
        self.step = step
        self.unit = unit
        self.onCommit = onCommit
    }

    private var fraction: Double {
        guard range.upperBound > range.lowerBound else { return 0 }
        return max(0, min(1, (value - range.lowerBound) / (range.upperBound - range.lowerBound)))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundColor(CREDPalette.platinumWhite.opacity(0.92))
                Spacer()
                Text("\(Int(value.rounded()))\(unit)")
                    .font(.system(size: 13, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundColor(CREDPalette.electricCyan)
            }

            GeometryReader { geo in
                let w = max(1, geo.size.width)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.09))
                        .frame(height: 10)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [CREDPalette.emeraldPlasma, CREDPalette.electricCyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(12, w * fraction), height: 10)
                    Circle()
                        .fill(Color.white)
                        .frame(width: 18, height: 18)
                        .shadow(color: Color.black.opacity(0.35), radius: 4, x: 0, y: 1)
                        .offset(x: max(0, min(w - 18, w * fraction - 9)))
                }
                .frame(height: 20)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { g in
                            let ratio = max(0, min(1, g.location.x / w))
                            let raw = range.lowerBound + ratio * (range.upperBound - range.lowerBound)
                            let snapped = (raw / step).rounded() * step
                            value = max(range.lowerBound, min(range.upperBound, snapped))
                        }
                        .onEnded { _ in
                            onCommit?()
                        }
                )
            }
            .frame(height: 20)
        }
    }
}

/// Clean rounded `−  120 min  +` pill stepper replacing tiny default macOS arrows.
public struct LiquidPillStepper: View {
    public let value: Int
    public let unit: String
    public let range: ClosedRange<Int>
    public let step: Int
    public let onChange: (Int) -> Void

    public init(value: Int, unit: String = "min", in range: ClosedRange<Int>, step: Int = 15, onChange: @escaping (Int) -> Void) {
        self.value = value
        self.unit = unit
        self.range = range
        self.step = step
        self.onChange = onChange
    }

    public var body: some View {
        HStack(spacing: 10) {
            Button(action: { onChange(max(range.lowerBound, value - step)) }) {
                Image(systemName: "minus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(CREDPalette.platinumWhite)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color.white.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(value <= range.lowerBound)
            .opacity(value <= range.lowerBound ? 0.35 : 1.0)

            Text("\(value) \(unit)")
                .font(.system(size: 13, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundColor(CREDPalette.platinumWhite)
                .frame(minWidth: 62)

            Button(action: { onChange(min(range.upperBound, value + step)) }) {
                Image(systemName: "plus")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(CREDPalette.platinumWhite)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(Color.white.opacity(0.10)))
            }
            .buttonStyle(.plain)
            .disabled(value >= range.upperBound)
            .opacity(value >= range.upperBound ? 0.35 : 1.0)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.white.opacity(0.06)))
        .overlay(Capsule().stroke(CREDPalette.specularRimStroke, lineWidth: 0.6))
    }
}

// MARK: - Apple Fitness+ Inspired 3-Ring Triad for Nod (Aligned · Mobility · Rhythm)
/// Three concentric conic-gradient rings with smooth spring progress, rolling numeric digits,
/// and a subtle closure glow when daily goal completes — zero continuous idle GPU loops.
public struct NodActivityTriad: View {
    public let alignedProgress: Double   // 0...1 (outer ring: Teal -> Mint)
    public let mobilityProgress: Double  // 0...1 (middle ring: Sky -> Indigo)
    public let rhythmProgress: Double    // 0...1 (inner ring: Soft Yellow -> Soft Coral)
    public let score: Int
    public let isLive: Bool
    public let headline: String
    public let subtitle: String

    @State private var pulseClosure = false

    public init(
        alignedProgress: Double,
        mobilityProgress: Double,
        rhythmProgress: Double,
        score: Int,
        isLive: Bool,
        headline: String,
        subtitle: String
    ) {
        self.alignedProgress = max(0, min(1, alignedProgress))
        self.mobilityProgress = max(0, min(1, mobilityProgress))
        self.rhythmProgress = max(0, min(1, rhythmProgress))
        self.score = max(0, min(100, score))
        self.isLive = isLive
        self.headline = headline
        self.subtitle = subtitle
    }

    private func ring(diameter: CGFloat, lineWidth: CGFloat, progress: Double, colors: [Color]) -> some View {
        let clamped = isLive ? max(0.02, progress) : 0.0
        return ZStack {
            Circle()
                .stroke(colors[0].opacity(0.14), lineWidth: lineWidth)
                .frame(width: diameter, height: diameter)
            Circle()
                .trim(from: 0, to: clamped)
                .stroke(
                    AngularGradient(
                        gradient: Gradient(colors: colors),
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: diameter, height: diameter)
                .shadow(color: colors[0].opacity(isLive ? 0.35 : 0.0), radius: progress >= 1.0 ? 12 : 6)
                .animation(.spring(response: 0.55, dampingFraction: 0.84), value: clamped)
        }
    }

    public var body: some View {
        ZStack {
            // Soft static ambient stage halo (zero continuous GPU blur cost)
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            (isLive ? CREDPalette.emeraldPlasma : CREDPalette.phantomGray).opacity(pulseClosure ? 0.28 : 0.16),
                            CREDPalette.electricCyan.opacity(isLive ? 0.08 : 0.0),
                            .clear
                        ],
                        center: .center,
                        startRadius: 48,
                        endRadius: 142
                    )
                )
                .frame(width: 284, height: 284)
                .scaleEffect(pulseClosure ? 1.06 : 1.0)

            // Outer Ring — Aligned (Teal -> Luminous Mint)
            ring(
                diameter: 224,
                lineWidth: 15,
                progress: alignedProgress,
                colors: [CREDPalette.emeraldPlasma, Color(red: 0.36, green: 0.94, blue: 0.78), CREDPalette.emeraldPlasma]
            )

            // Middle Ring — Mobility (Sky -> Soft Indigo)
            ring(
                diameter: 186,
                lineWidth: 15,
                progress: mobilityProgress,
                colors: [CREDPalette.electricCyan, Color(red: 0.55, green: 0.62, blue: 1.0), CREDPalette.electricCyan]
            )

            // Inner Ring — Rhythm (Soft Yellow -> Soft Coral)
            ring(
                diameter: 148,
                lineWidth: 15,
                progress: rhythmProgress,
                colors: [CREDPalette.champagneGold, CREDPalette.moltenRuby, CREDPalette.champagneGold]
            )

            // Inner Hero Readout (SF Rounded + watchOS numericText roll)
            VStack(spacing: 2) {
                if isLive {
                    HStack(alignment: .firstTextBaseline, spacing: 1) {
                        Text("\(score)")
                            .font(.system(size: 46, weight: .bold, design: .rounded).monospacedDigit())
                            .foregroundColor(CREDPalette.platinumWhite)
                            .contentTransition(.numericText())
                        Text("%")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .foregroundColor(CREDPalette.phantomGray)
                    }
                    Text(headline)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.emeraldPlasma)
                } else {
                    Image(systemName: "airpodsmax")
                        .font(.system(size: 28, weight: .light))
                        .foregroundColor(CREDPalette.platinumWhite.opacity(0.68))
                        .padding(.bottom, 1)
                    Text(headline)
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite.opacity(0.9))
                    Text(subtitle)
                        .font(.system(size: 10.5, weight: .regular, design: .rounded))
                        .foregroundColor(CREDPalette.phantomGray)
                }
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: 118)
        }
        .onChange(of: alignedProgress) { _, newValue in
            if newValue >= 1.0 {
                withAnimation(.easeOut(duration: 0.45)) { pulseClosure = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                    withAnimation(.easeInOut(duration: 0.6)) { pulseClosure = false }
                }
            }
        }
    }
}

/// Livity-inspired "Body Battery" card tailored calmly to neck posture freshness.
public struct NeckFreshnessCard: View {
    public let freshnessPercent: Int
    public let verdict: String        // "Ready" | "Aligned" | "Reset" | "Break"
    public let hint: String
    public let accent: Color
    public var onResetAction: (() -> Void)?

    public init(
        freshnessPercent: Int,
        verdict: String,
        hint: String,
        accent: Color,
        onResetAction: (() -> Void)? = nil
    ) {
        self.freshnessPercent = max(0, min(100, freshnessPercent))
        self.verdict = verdict
        self.hint = hint
        self.accent = accent
        self.onResetAction = onResetAction
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                HStack(spacing: 8) {
                    Image(systemName: freshnessPercent >= 70 ? "battery.100percent" : (freshnessPercent >= 40 ? "battery.50percent" : "battery.25percent"))
                        .font(.system(size: 14, weight: .semibold))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundColor(accent)
                    Text("Neck freshness")
                        .font(.system(size: 13.5, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                }
                Spacer()
                HStack(spacing: 8) {
                    Text("\(freshnessPercent)%")
                        .font(.system(size: 15, weight: .semibold, design: .rounded).monospacedDigit())
                        .foregroundColor(CREDPalette.platinumWhite)
                        .contentTransition(.numericText())
                    Text(verdict)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(accent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(accent.opacity(0.15), in: Capsule())
                }
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.82), accent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(8, geo.size.width * (Double(freshnessPercent) / 100.0)))
                        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: freshnessPercent)
                    // Livity-style subtle zone divider ticks at 45% (Break|Reset) and 70% (Reset|Aligned)
                    Rectangle()
                        .fill(Color.black.opacity(0.55))
                        .frame(width: 1.5, height: 8)
                        .offset(x: geo.size.width * 0.45)
                    Rectangle()
                        .fill(Color.black.opacity(0.55))
                        .frame(width: 1.5, height: 8)
                        .offset(x: geo.size.width * 0.70)
                }
            }
            .frame(height: 8)

            HStack(alignment: .center, spacing: 10) {
                Text(hint)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundColor(CREDPalette.phantomGray)
                Spacer()
                if let onResetAction, (verdict == "Reset" || verdict == "Break") {
                    Button(action: onResetAction) {
                        HStack(spacing: 4) {
                            Text("Start 2-min reset")
                            Image(systemName: "arrow.right")
                                .font(.system(size: 9, weight: .bold))
                        }
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(CREDPalette.platinumWhite)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.white.opacity(0.10), in: Capsule())
                        .overlay(Capsule().stroke(CREDPalette.specularRimStroke, lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .credCard(cornerRadius: 20, elevation: 6)
    }
}

/// Calm 7-day alignment sparkline bar ribbon (pure SwiftUI capsules, zero GPU overhead).
public struct WeeklyAlignmentRibbon: View {
    public let values: [Double] // 0...1 per day (7 items)
    public let labels: [String]

    public init(values: [Double], labels: [String] = ["M", "T", "W", "T", "F", "S", "S"]) {
        self.values = values
        self.labels = labels
    }

    private var averageValue: Double {
        guard !values.isEmpty else { return 0 }
        return values.reduce(0, +) / Double(values.count)
    }

    public var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            ZStack(alignment: .bottom) {
                // Dotted 7-day average baseline (Livity-style trend anchor)
                GeometryReader { geo in
                    let y = geo.size.height * (1.0 - min(0.95, max(0.08, averageValue)))
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: y))
                        p.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(
                        Color.white.opacity(0.24),
                        style: StrokeStyle(lineWidth: 1, dash: [4, 4])
                    )
                }
                .frame(height: 36)
                .padding(.bottom, 16)

                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(0..<min(values.count, labels.count), id: \.self) { i in
                        let isToday = i == labels.count - 1
                        let h = max(6, CGFloat(min(1.0, max(0.08, values[i]))) * 36)
                        VStack(spacing: 5) {
                            ZStack(alignment: .bottom) {
                                Capsule()
                                    .fill(Color.white.opacity(0.06))
                                    .frame(width: 10, height: 36)
                                Capsule()
                                    .fill(
                                        isToday
                                            ? AnyShapeStyle(LinearGradient(colors: [CREDPalette.emeraldPlasma, CREDPalette.electricCyan], startPoint: .bottom, endPoint: .top))
                                            : AnyShapeStyle(Color.white.opacity(values[i] > 0.05 ? 0.30 : 0.10))
                                    )
                                    .frame(width: 10, height: h)
                            }
                            Text(labels[i])
                                .font(.system(size: 10, weight: isToday ? .semibold : .regular, design: .rounded))
                                .foregroundColor(isToday ? CREDPalette.platinumWhite : CREDPalette.phantomGray)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            Text("Avg \(Int((averageValue * 100).rounded()))% of goal")
                .font(.system(size: 10, weight: .medium, design: .rounded).monospacedDigit())
                .foregroundColor(CREDPalette.phantomGray.opacity(0.85))
        }
    }
}
