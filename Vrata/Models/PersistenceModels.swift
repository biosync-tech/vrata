import Foundation
import SwiftData
import SwiftUI

// MARK: - Fasting Record (SwiftData)

@Model
final class FastingRecord {
    var id: UUID
    var fastingType: String
    var startDate: Date
    var endDate: Date
    var durationSeconds: Int
    var pointsEarned: Int
    var wasSacredDay: Bool
    var metabolicPhaseReached: String
    var waterGlasses: Int
    
    init(
        fastingType: String,
        startDate: Date,
        endDate: Date,
        durationSeconds: Int,
        pointsEarned: Int,
        wasSacredDay: Bool,
        metabolicPhaseReached: String,
        waterGlasses: Int = 0
    ) {
        self.id = UUID()
        self.fastingType = fastingType
        self.startDate = startDate
        self.endDate = endDate
        self.durationSeconds = durationSeconds
        self.pointsEarned = pointsEarned
        self.wasSacredDay = wasSacredDay
        self.metabolicPhaseReached = metabolicPhaseReached
        self.waterGlasses = waterGlasses
    }
}

// MARK: - User Profile (SwiftData singleton)

@Model
final class UserProfile {
    var totalFasts: Int
    var totalPoints: Int
    var currentStreak: Int
    var longestStreak: Int
    var ekadashiCount: Int
    var purnimaCount: Int
    var amavasyaCount: Int
    var sacredDayFasts: Int
    var level: Int
    var levelName: String
    var nextLevelPoints: Int
    var earnedBadges: [String]
    var triedFastTypes: [String]
    var lastFastDate: Date?
    var longestFastSeconds: Int
    var waterGlassesLifetime: Int

    init() {
        self.totalFasts = 0
        self.totalPoints = 0
        self.currentStreak = 0
        self.longestStreak = 0
        self.ekadashiCount = 0
        self.purnimaCount = 0
        self.amavasyaCount = 0
        self.sacredDayFasts = 0
        self.level = 1
        self.levelName = "Seeker"
        self.nextLevelPoints = 50
        self.earnedBadges = []
        self.triedFastTypes = []
        self.lastFastDate = nil
        self.longestFastSeconds = 0
        self.waterGlassesLifetime = 0
    }
    
    /// Convert to the in-memory UserStats struct for view compatibility.
    func toUserStats() -> UserStats {
        UserStats(
            totalFasts: totalFasts,
            totalPoints: totalPoints,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            ekadashiCount: ekadashiCount,
            purnimaCount: purnimaCount,
            amavasyaCount: amavasyaCount,
            sacredDayFasts: sacredDayFasts,
            level: level,
            levelName: levelName,
            nextLevelPoints: nextLevelPoints,
            earnedBadges: earnedBadges,
            triedFastTypes: Set(triedFastTypes),
            lastFastDate: lastFastDate,
            longestFastSeconds: longestFastSeconds,
            waterGlassesLifetime: waterGlassesLifetime
        )
    }

    /// Apply changes from a UserStats struct back to the model.
    func apply(from stats: UserStats) {
        totalFasts = stats.totalFasts
        totalPoints = stats.totalPoints
        currentStreak = stats.currentStreak
        longestStreak = stats.longestStreak
        ekadashiCount = stats.ekadashiCount
        purnimaCount = stats.purnimaCount
        amavasyaCount = stats.amavasyaCount
        sacredDayFasts = stats.sacredDayFasts
        level = stats.level
        levelName = stats.levelName
        nextLevelPoints = stats.nextLevelPoints
        earnedBadges = stats.earnedBadges
        triedFastTypes = Array(stats.triedFastTypes)
        lastFastDate = stats.lastFastDate
        longestFastSeconds = stats.longestFastSeconds
        waterGlassesLifetime = stats.waterGlassesLifetime
    }
}

// MARK: - Active Fast Persistence (UserDefaults)

enum ActiveFastStore {
    private static let typeKey = "vrata_active_fast_type"
    private static let startKey = "vrata_active_fast_start"
    private static let waterKey = "vrata_active_fast_water"
    
    static func save(fastTypeId: String, startTime: Date, waterGlasses: Int) {
        UserDefaults.standard.set(fastTypeId, forKey: typeKey)
        UserDefaults.standard.set(startTime.timeIntervalSince1970, forKey: startKey)
        UserDefaults.standard.set(waterGlasses, forKey: waterKey)
    }
    
    static func saveWaterCount(_ count: Int) {
        UserDefaults.standard.set(count, forKey: waterKey)
    }
    
    static func load() -> (fastTypeId: String, startTime: Date, waterGlasses: Int)? {
        guard let typeId = UserDefaults.standard.string(forKey: typeKey) else { return nil }
        let interval = UserDefaults.standard.double(forKey: startKey)
        guard interval > 0 else { return nil }
        let water = UserDefaults.standard.integer(forKey: waterKey)
        return (typeId, Date(timeIntervalSince1970: interval), water)
    }
    
    static func clear() {
        UserDefaults.standard.removeObject(forKey: typeKey)
        UserDefaults.standard.removeObject(forKey: startKey)
        UserDefaults.standard.removeObject(forKey: waterKey)
    }
}
