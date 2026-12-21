import Foundation
import Observation

/// Lightweight persistence store tracking today's accumulated upright minutes
/// and daily goal progress (automatically resetting at midnight).
@Observable
@MainActor
public final class PostureDailyStore {
    public static let shared = PostureDailyStore()
    
    private let defaults = UserDefaults.standard
    private let secondsKey = "dailyUprightSeconds"
    private let dateKey = "dailyUprightDate"
    private let goalMinutesKey = "dailyUprightGoalMinutes"
    private let historyKey = "dailyUprightHistorySeconds"
    
    public private(set) var todayUprightSeconds: TimeInterval = 0
    private var historySeconds: [String: TimeInterval] = [:]
    public var dailyGoalMinutes: Int = 120 {
        didSet { defaults.set(dailyGoalMinutes, forKey: goalMinutesKey) }
    }
    
    public var todayUprightMinutes: Int {
        Int(todayUprightSeconds) / 60
    }
    
    public var goalProgress: Double {
        let targetSeconds = Double(max(1, dailyGoalMinutes) * 60)
        return min(1.0, todayUprightSeconds / targetSeconds)
    }

    /// Real persisted goal-progress fractions (0...1) for the last 7 calendar days (oldest -> today).
    public var last7DayProgress: [Double] {
        let cal = Calendar.current
        let target = Double(max(1, dailyGoalMinutes) * 60)
        return (0..<7).reversed().map { offset in
            guard let day = cal.date(byAdding: .day, value: -offset, to: Date()) else { return 0.0 }
            let key = Self.dayKey(for: day)
            let secs = (offset == 0) ? todayUprightSeconds : (historySeconds[key] ?? 0.0)
            return min(1.0, max(0.0, secs / target))
        }
    }

    /// Short weekday labels matching `last7DayProgress` (e.g., ["T","F","S","S","M","T","W"]).
    public var last7DayLabels: [String] {
        let cal = Calendar.current
        let fmt = DateFormatter()
        fmt.dateFormat = "EEEEE" // single-letter narrow weekday
        return (0..<7).reversed().map { offset in
            guard let day = cal.date(byAdding: .day, value: -offset, to: Date()) else { return "" }
            return fmt.string(from: day)
        }
    }
    
    public init() {
        let savedGoal = defaults.integer(forKey: goalMinutesKey)
        if savedGoal > 0 {
            dailyGoalMinutes = savedGoal
        }
        if let stored = defaults.dictionary(forKey: historyKey) as? [String: TimeInterval] {
            historySeconds = stored
        }
        loadTodayIfValid()
    }
    
    public func addUprightDelta(_ seconds: TimeInterval) {
        loadTodayIfValid()
        todayUprightSeconds += seconds
        let key = Self.dayKey(for: Date())
        historySeconds[key] = todayUprightSeconds
        defaults.set(todayUprightSeconds, forKey: secondsKey)
        defaults.set(Calendar.current.startOfDay(for: Date()), forKey: dateKey)
        defaults.set(historySeconds, forKey: historyKey)
    }
    
    public func resetToday() {
        todayUprightSeconds = 0
        let key = Self.dayKey(for: Date())
        historySeconds[key] = 0
        defaults.set(0.0, forKey: secondsKey)
        defaults.set(Calendar.current.startOfDay(for: Date()), forKey: dateKey)
        defaults.set(historySeconds, forKey: historyKey)
    }

    private static func dayKey(for date: Date) -> String {
        let fmt = DateFormatter()
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }
    
    private func loadTodayIfValid() {
        let today = Calendar.current.startOfDay(for: Date())
        if let storedDate = defaults.object(forKey: dateKey) as? Date,
           Calendar.current.isDate(storedDate, inSameDayAs: today) {
            todayUprightSeconds = defaults.double(forKey: secondsKey)
        } else {
            todayUprightSeconds = 0
            defaults.set(0.0, forKey: secondsKey)
            defaults.set(today, forKey: dateKey)
        }
    }
}
