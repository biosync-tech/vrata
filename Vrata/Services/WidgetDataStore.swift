//
//  WidgetDataStore.swift
//  Vrata
//
//  Shared data store for passing panchang data from the main app
//  to widgets via App Group UserDefaults.
//

import Foundation
import WidgetKit

enum WidgetDataStore {
    static let appGroupID = "group.com.biosync.vrata"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    // MARK: - Keys

    private enum Key {
        static let tithiNumber = "widget_tithiNumber"
        static let tithiName = "widget_tithiName"
        static let paksha = "widget_paksha"
        static let moonIllumination = "widget_moonIllumination"
        static let hoursToNextTithi = "widget_hoursToNextTithi"
        static let nextTithiName = "widget_nextTithiName"
        static let isFastingDay = "widget_isFastingDay"
        static let fastingType = "widget_fastingType"
        static let festivalName = "widget_festivalName"
        static let lunarMonthName = "widget_lunarMonthName"
        static let contemplation = "widget_contemplation"
        static let lastUpdated = "widget_lastUpdated"
        // Active fast
        static let fastActive = "widget_fastActive"
        static let fastTypeName = "widget_fastTypeName"
        static let fastStartTime = "widget_fastStartTime"
        static let fastDurationHours = "widget_fastDurationHours"
        // Next sacred day
        static let nextSacredDayName = "widget_nextSacredDayName"
        static let nextSacredDayDate = "widget_nextSacredDayDate"
        static let nextSacredDayDaysAway = "widget_nextSacredDayDaysAway"
        static let nextSacredDayTithiNumber = "widget_nextSacredDayTithiNumber"
        // Gamification
        static let currentStreak = "widget_currentStreak"
        static let totalFasts = "widget_totalFasts"
        static let levelName = "widget_levelName"
    }

    // MARK: - Write (from main app)

    static func saveTithiData(
        tithiNumber: Int,
        tithiName: String,
        paksha: String,
        moonIllumination: Double,
        hoursToNextTithi: Double,
        nextTithiName: String,
        isFastingDay: Bool,
        fastingType: String?,
        festivalName: String?,
        lunarMonthName: String,
        contemplation: String
    ) {
        guard let d = defaults else { return }
        d.set(tithiNumber, forKey: Key.tithiNumber)
        d.set(tithiName, forKey: Key.tithiName)
        d.set(paksha, forKey: Key.paksha)
        d.set(moonIllumination, forKey: Key.moonIllumination)
        d.set(hoursToNextTithi, forKey: Key.hoursToNextTithi)
        d.set(nextTithiName, forKey: Key.nextTithiName)
        d.set(isFastingDay, forKey: Key.isFastingDay)
        d.set(fastingType, forKey: Key.fastingType)
        d.set(festivalName, forKey: Key.festivalName)
        d.set(lunarMonthName, forKey: Key.lunarMonthName)
        d.set(contemplation, forKey: Key.contemplation)
        d.set(Date(), forKey: Key.lastUpdated)
    }

    static func saveNextSacredDay(
        name: String,
        date: String,
        daysAway: Int,
        tithiNumber: Int
    ) {
        guard let d = defaults else { return }
        d.set(name, forKey: Key.nextSacredDayName)
        d.set(date, forKey: Key.nextSacredDayDate)
        d.set(daysAway, forKey: Key.nextSacredDayDaysAway)
        d.set(tithiNumber, forKey: Key.nextSacredDayTithiNumber)
    }

    static func saveFastState(active: Bool, typeName: String?, startTime: Date?, durationHours: Int?) {
        guard let d = defaults else { return }
        d.set(active, forKey: Key.fastActive)
        d.set(typeName, forKey: Key.fastTypeName)
        d.set(startTime, forKey: Key.fastStartTime)
        if let h = durationHours { d.set(h, forKey: Key.fastDurationHours) }
    }

    static func saveUserStats(currentStreak: Int, totalFasts: Int, levelName: String) {
        guard let d = defaults else { return }
        d.set(currentStreak, forKey: Key.currentStreak)
        d.set(totalFasts, forKey: Key.totalFasts)
        d.set(levelName, forKey: Key.levelName)
    }

    static func reloadWidgets() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Read (from widget)

    struct WidgetData {
        let tithiNumber: Int
        let tithiName: String
        let paksha: String
        let moonIllumination: Double
        let hoursToNextTithi: Double
        let nextTithiName: String
        let isFastingDay: Bool
        let fastingType: String?
        let festivalName: String?
        let lunarMonthName: String
        let contemplation: String
        let lastUpdated: Date?
        // Fast
        let fastActive: Bool
        let fastTypeName: String?
        let fastStartTime: Date?
        let fastDurationHours: Int
        // Next sacred day
        let nextSacredDayName: String?
        let nextSacredDayDate: String?
        let nextSacredDayDaysAway: Int
        let nextSacredDayTithiNumber: Int
        // Gamification
        let currentStreak: Int
        let totalFasts: Int
        let levelName: String
    }

    static func load() -> WidgetData {
        let d = defaults
        return WidgetData(
            tithiNumber: d?.integer(forKey: Key.tithiNumber) ?? 5,
            tithiName: d?.string(forKey: Key.tithiName) ?? "Panchami",
            paksha: d?.string(forKey: Key.paksha) ?? "Shukla",
            moonIllumination: d?.double(forKey: Key.moonIllumination) ?? 25.0,
            hoursToNextTithi: d?.double(forKey: Key.hoursToNextTithi) ?? 12.0,
            nextTithiName: d?.string(forKey: Key.nextTithiName) ?? "Shashthi",
            isFastingDay: d?.bool(forKey: Key.isFastingDay) ?? false,
            fastingType: d?.string(forKey: Key.fastingType),
            festivalName: d?.string(forKey: Key.festivalName),
            lunarMonthName: d?.string(forKey: Key.lunarMonthName) ?? "—",
            contemplation: d?.string(forKey: Key.contemplation) ?? "",
            lastUpdated: d?.object(forKey: Key.lastUpdated) as? Date,
            fastActive: d?.bool(forKey: Key.fastActive) ?? false,
            fastTypeName: d?.string(forKey: Key.fastTypeName),
            fastStartTime: d?.object(forKey: Key.fastStartTime) as? Date,
            fastDurationHours: d?.integer(forKey: Key.fastDurationHours) ?? 0,
            nextSacredDayName: d?.string(forKey: Key.nextSacredDayName),
            nextSacredDayDate: d?.string(forKey: Key.nextSacredDayDate),
            nextSacredDayDaysAway: d?.integer(forKey: Key.nextSacredDayDaysAway) ?? 0,
            nextSacredDayTithiNumber: d?.integer(forKey: Key.nextSacredDayTithiNumber) ?? 0,
            currentStreak: d?.integer(forKey: Key.currentStreak) ?? 0,
            totalFasts: d?.integer(forKey: Key.totalFasts) ?? 0,
            levelName: d?.string(forKey: Key.levelName) ?? "Seeker"
        )
    }
}
