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

/// Calm 7-day alignment sparkline bar ribbon (pure SwiftUI capsules, zero GPU overhead).
public struct WeeklyAlignmentRibbon: View {
    public let values: [Double] // 0...1 per day (7 items)
    public let labels: [String]

    public init(values: [Double], labels: [String] = ["M", "T", "W", "T", "F", "S", "S"]) {
        self.values = values
        self.labels = labels
    }

    public var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(0..<min(values.count, labels.count), id: \.self) { i in
                let isToday = i == labels.count - 1
                let h = max(6, CGFloat(min(1.0, max(0.08, values[i]))) * 34)
                VStack(spacing: 5) {
                    ZStack(alignment: .bottom) {
                        Capsule()
                            .fill(Color.white.opacity(0.06))
                            .frame(width: 10, height: 34)
                        Capsule()
                            .fill(
                                isToday
                                    ? AnyShapeStyle(LinearGradient(colors: [CREDPalette.emeraldPlasma, CREDPalette.electricCyan], startPoint: .bottom, endPoint: .top))
                                    : AnyShapeStyle(Color.white.opacity(values[i] > 0.05 ? 0.28 : 0.10))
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
}
