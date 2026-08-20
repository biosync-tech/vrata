//
//  SharedWidgetData.swift
//  VrataWidgets
//
//  Reads widget data from the App Group shared container.
//  Mirror of WidgetDataStore's read-side, kept minimal for the extension.
//

import Foundation

enum SharedWidgetData {
    static let appGroupID = "group.com.biosync.vrata"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }

    struct Data {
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
        let fastActive: Bool
        let fastTypeName: String?
        let fastStartTime: Date?
        let fastDurationHours: Int
        let nextSacredDayName: String?
        let nextSacredDayDaysAway: Int
        let nextSacredDayTithiNumber: Int
        // Gamification
        let currentStreak: Int
        let totalFasts: Int
        let levelName: String
    }

    static func load() -> Data {
        let d = defaults
        return Data(
            tithiNumber: d?.integer(forKey: "widget_tithiNumber") ?? 5,
            tithiName: d?.string(forKey: "widget_tithiName") ?? "Panchami",
            paksha: d?.string(forKey: "widget_paksha") ?? "Shukla",
            moonIllumination: d?.double(forKey: "widget_moonIllumination") ?? 25.0,
            hoursToNextTithi: d?.double(forKey: "widget_hoursToNextTithi") ?? 12.0,
            nextTithiName: d?.string(forKey: "widget_nextTithiName") ?? "Shashthi",
            isFastingDay: d?.bool(forKey: "widget_isFastingDay") ?? false,
            fastingType: d?.string(forKey: "widget_fastingType"),
            festivalName: d?.string(forKey: "widget_festivalName"),
            lunarMonthName: d?.string(forKey: "widget_lunarMonthName") ?? "—",
            contemplation: d?.string(forKey: "widget_contemplation") ?? "",
            lastUpdated: d?.object(forKey: "widget_lastUpdated") as? Date,
            fastActive: d?.bool(forKey: "widget_fastActive") ?? false,
            fastTypeName: d?.string(forKey: "widget_fastTypeName"),
            fastStartTime: d?.object(forKey: "widget_fastStartTime") as? Date,
            fastDurationHours: d?.integer(forKey: "widget_fastDurationHours") ?? 0,
            nextSacredDayName: d?.string(forKey: "widget_nextSacredDayName"),
            nextSacredDayDaysAway: d?.integer(forKey: "widget_nextSacredDayDaysAway") ?? 0,
            nextSacredDayTithiNumber: d?.integer(forKey: "widget_nextSacredDayTithiNumber") ?? 0,
            currentStreak: d?.integer(forKey: "widget_currentStreak") ?? 0,
            totalFasts: d?.integer(forKey: "widget_totalFasts") ?? 0,
            levelName: d?.string(forKey: "widget_levelName") ?? "Seeker"
        )
    }
}
