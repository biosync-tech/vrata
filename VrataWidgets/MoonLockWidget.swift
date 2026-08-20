//
//  MoonLockWidget.swift
//  VrataWidgets
//
//  Lock Screen widgets — circular, rectangular, and inline accessory families.
//

import WidgetKit
import SwiftUI

// MARK: - Timeline Provider

struct MoonLockProvider: TimelineProvider {
    func placeholder(in context: Context) -> MoonLockEntry {
        .placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (MoonLockEntry) -> Void) {
        completion(MoonLockEntry.fromShared())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MoonLockEntry>) -> Void) {
        let entry = MoonLockEntry.fromShared()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

// MARK: - Entry

struct MoonLockEntry: TimelineEntry {
    let date: Date
    let tithiNumber: Int
    let tithiName: String
    let paksha: String
    let moonIllumination: Double
    let isFastingDay: Bool
    let festivalName: String?
    let nextSacredDayName: String?
    let nextSacredDayDaysAway: Int
    let fastActive: Bool

    static let placeholder = MoonLockEntry(
        date: Date(),
        tithiNumber: 11,
        tithiName: "Ekadashi",
        paksha: "Shukla",
        moonIllumination: 76.0,
        isFastingDay: true,
        festivalName: nil,
        nextSacredDayName: "Ekadashi",
        nextSacredDayDaysAway: 3,
        fastActive: false
    )

    static func fromShared() -> MoonLockEntry {
        let d = SharedWidgetData.load()
        return MoonLockEntry(
            date: Date(),
            tithiNumber: d.tithiNumber,
            tithiName: d.tithiName,
            paksha: d.paksha,
            moonIllumination: d.moonIllumination,
            isFastingDay: d.isFastingDay,
            festivalName: d.festivalName,
            nextSacredDayName: d.nextSacredDayName,
            nextSacredDayDaysAway: d.nextSacredDayDaysAway,
            fastActive: d.fastActive
        )
    }

    var moonSymbolName: String {
        let illum = moonIllumination
        let isShukla = paksha == "Shukla"
        switch illum {
        case 0..<1.5: return "moonphase.new.moon"
        case 1.5..<35: return isShukla ? "moonphase.waxing.crescent" : "moonphase.waning.crescent"
        case 35..<65: return isShukla ? "moonphase.first.quarter" : "moonphase.last.quarter"
        case 65..<98.5: return isShukla ? "moonphase.waxing.gibbous" : "moonphase.waning.gibbous"
        default: return "moonphase.full.moon"
        }
    }
}

// MARK: - Lock Screen Views

/// Circular: moon phase icon with illumination ring
struct MoonCircularView: View {
    let entry: MoonLockEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()

            VStack(spacing: 1) {
                Image(systemName: entry.moonSymbolName)
                    .font(.system(size: 20))
                    .widgetAccentable()

                if entry.fastActive {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 8))
                        .widgetAccentable()
                } else {
                    Text("\(Int(entry.moonIllumination))%")
                        .font(.system(size: 8))
                }
            }
        }
    }
}

/// Rectangular: tithi name + next sacred day
struct MoonRectangularView: View {
    let entry: MoonLockEntry

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: entry.moonSymbolName)
                .font(.system(size: 22))
                .widgetAccentable()

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.tithiName)
                    .font(.system(size: 13, weight: .bold))
                    .widgetAccentable()

                if let festival = entry.festivalName {
                    Text(festival)
                        .font(.system(size: 10, weight: .medium))
                } else if entry.fastActive {
                    Text("Fasting in progress")
                        .font(.system(size: 10))
                } else if let next = entry.nextSacredDayName, entry.nextSacredDayDaysAway > 0 {
                    Text("\(next) in \(entry.nextSacredDayDaysAway) days")
                        .font(.system(size: 10))
                } else {
                    Text("\(entry.paksha) Paksha")
                        .font(.system(size: 10))
                }
            }
        }
    }
}

/// Inline: "Ekadashi · 76%"
struct MoonInlineView: View {
    let entry: MoonLockEntry

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: entry.moonSymbolName)
            if entry.fastActive {
                Text("\(entry.tithiName) · Fasting")
            } else {
                Text("\(entry.tithiName) · \(Int(entry.moonIllumination))%")
            }
        }
    }
}

// MARK: - Wrapper

struct MoonLockEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: MoonLockEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            MoonRectangularView(entry: entry)
        case .accessoryInline:
            MoonInlineView(entry: entry)
        default:
            MoonCircularView(entry: entry)
        }
    }
}

// MARK: - Widget Definition

struct MoonLockWidget: Widget {
    let kind = "MoonLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MoonLockProvider()) { entry in
            MoonLockEntryView(entry: entry)
        }
        .configurationDisplayName("Moon Phase")
        .description("Tithi, moon phase, and fasting status on your Lock Screen.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

#Preview(as: .accessoryCircular) {
    MoonLockWidget()
} timeline: {
    MoonLockEntry.placeholder
}

#Preview(as: .accessoryRectangular) {
    MoonLockWidget()
} timeline: {
    MoonLockEntry.placeholder
}
