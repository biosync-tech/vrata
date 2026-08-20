//
//  TithiHomeWidget.swift
//  VrataWidgets
//
//  Home Screen widget using the same NASA moon images as the app.
//  The widget extension lives at Vrata.app/PlugIns/VrataWidgetsExtension.appex,
//  so we walk two levels up to load assets from the main app bundle.
//

import WidgetKit
import SwiftUI
import UIKit

// MARK: - Timeline Provider

struct TithiProvider: TimelineProvider {
    func placeholder(in context: Context) -> TithiEntry { .placeholder }

    func getSnapshot(in context: Context, completion: @escaping (TithiEntry) -> Void) {
        completion(.fromShared())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TithiEntry>) -> Void) {
        let entry = TithiEntry.fromShared()
        let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

// MARK: - Entry

struct TithiEntry: TimelineEntry {
    let date: Date
    let tithiNumber: Int
    let tithiName: String
    let paksha: String
    let moonIllumination: Double
    let isFastingDay: Bool
    let fastingType: String?
    let festivalName: String?
    let lunarMonthName: String
    let contemplation: String
    let fastActive: Bool
    let fastTypeName: String?
    let fastStartTime: Date?
    let fastDurationHours: Int
    let nextSacredDayName: String?
    let nextSacredDayDaysAway: Int
    // Gamification
    let currentStreak: Int
    let totalFasts: Int
    let levelName: String

    static let placeholder = TithiEntry(
        date: Date(), tithiNumber: 11, tithiName: "Ekadashi",
        paksha: "Shukla", moonIllumination: 76.0, isFastingDay: true,
        fastingType: "ekadashi", festivalName: nil, lunarMonthName: "Chaitra",
        contemplation: "Fasting on Ekadashi purifies the body as fire purifies gold.",
        fastActive: false, fastTypeName: nil, fastStartTime: nil,
        fastDurationHours: 0, nextSacredDayName: "Purnima", nextSacredDayDaysAway: 4,
        currentStreak: 7, totalFasts: 24, levelName: "Devotee"
    )

    static func fromShared() -> TithiEntry {
        let d = SharedWidgetData.load()
        return TithiEntry(
            date: Date(), tithiNumber: d.tithiNumber, tithiName: d.tithiName,
            paksha: d.paksha, moonIllumination: d.moonIllumination,
            isFastingDay: d.isFastingDay, fastingType: d.fastingType,
            festivalName: d.festivalName, lunarMonthName: d.lunarMonthName,
            contemplation: d.contemplation, fastActive: d.fastActive,
            fastTypeName: d.fastTypeName, fastStartTime: d.fastStartTime,
            fastDurationHours: d.fastDurationHours,
            nextSacredDayName: d.nextSacredDayName,
            nextSacredDayDaysAway: d.nextSacredDayDaysAway,
            currentStreak: d.currentStreak,
            totalFasts: d.totalFasts,
            levelName: d.levelName
        )
    }

    // MARK: Derived

    var glowColor: Color {
        moonIllumination > 60
            ? Color(red: 0.831, green: 0.686, blue: 0.216)
            : Color(red: 0.78, green: 0.78, blue: 0.88)
    }

    var glowIntensity: Double { pow(min(max(moonIllumination / 100.0, 0), 1), 1.6) }

    var moonSymbolName: String {
        let s = paksha == "Shukla"
        switch moonIllumination {
        case 0..<1.5:   return "moonphase.new.moon"
        case 1.5..<35:  return s ? "moonphase.waxing.crescent" : "moonphase.waning.crescent"
        case 35..<65:   return s ? "moonphase.first.quarter"   : "moonphase.last.quarter"
        case 65..<98.5: return s ? "moonphase.waxing.gibbous"  : "moonphase.waning.gibbous"
        default:        return "moonphase.full.moon"
        }
    }
}

// MARK: - Moon Image Helper

/// Loads the NASA tithi image from the MAIN app bundle.
/// Widget extension path: Vrata.app/PlugIns/VrataWidgetsExtension.appex
/// Main app bundle path:  Vrata.app/
private func moonImage(tithiNumber: Int) -> UIImage? {
    let clamped = min(max(tithiNumber, 1), 30)
    let name = "MoonPhases/moon_tithi_\(String(format: "%02d", clamped))"

    // Try main bundle first (works in previews / if images duplicated)
    if let img = UIImage(named: name) { return img }

    // Walk up two levels from extension bundle to main app bundle
    let extensionURL = Bundle.main.bundleURL
    let mainURL = extensionURL
        .deletingLastPathComponent()   // PlugIns/
        .deletingLastPathComponent()   // Vrata.app/
    if let mainBundle = Bundle(url: mainURL),
       let img = UIImage(named: name, in: mainBundle, compatibleWith: nil) {
        return img
    }
    return nil
}

// MARK: - Moon Visual

struct WidgetMoonView: View {
    let entry: TithiEntry
    let size: CGFloat

    var body: some View {
        ZStack {
            // Outer atmospheric glow
            if entry.glowIntensity > 0.1 {
                Circle()
                    .fill(RadialGradient(
                        colors: [
                            entry.glowColor.opacity(0.22 * entry.glowIntensity),
                            entry.glowColor.opacity(0.06 * entry.glowIntensity),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: size * 0.38,
                        endRadius: size * 1.05
                    ))
                    .frame(width: size * 2.1, height: size * 2.1)
            }

            // Inner corona
            Circle()
                .fill(RadialGradient(
                    colors: [
                        entry.glowColor.opacity(0.28 * entry.glowIntensity),
                        entry.glowColor.opacity(0.09 * entry.glowIntensity),
                        Color.clear
                    ],
                    center: .center,
                    startRadius: size * 0.08,
                    endRadius: size * 0.62
                ))
                .frame(width: size * 1.4, height: size * 1.4)

            // Moon image from main app bundle, or SF Symbol fallback
            if let uiImage = moonImage(tithiNumber: entry.tithiNumber) {
                Image(uiImage: uiImage)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size * 1.14, height: size * 1.14)
                    .clipShape(Circle())
                    .blendMode(.screen)  // dissolves the NASA image's black background into the widget background
                    .frame(width: size, height: size)
            } else {
                Image(systemName: entry.moonSymbolName)
                    .font(.system(size: size * 0.72, weight: .thin))
                    .foregroundStyle(Color.white.opacity(0.92))
                    .shadow(color: entry.glowColor.opacity(0.55 * entry.glowIntensity), radius: size * 0.12)
                    .frame(width: size, height: size)
            }

            // Rim light
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.12 * entry.glowIntensity),
                            Color.clear,
                            Color.white.opacity(0.04 * entry.glowIntensity)
                        ],
                        startPoint: entry.paksha == "Shukla" ? .topTrailing : .topLeading,
                        endPoint: entry.paksha == "Shukla" ? .bottomLeading : .bottomTrailing
                    ),
                    lineWidth: size * 0.008
                )
                .frame(width: size, height: size)
        }
    }
}

// MARK: - Small Widget

struct TithiSmallView: View {
    let entry: TithiEntry
    private let gold = Color(red: 0.831, green: 0.686, blue: 0.216)

    var body: some View {
        ZStack {
            Color.black

            // Subtle deep-space nebula tint
            RadialGradient(
                colors: [
                    Color(red: 0.06, green: 0.04, blue: 0.14),
                    Color.black
                ],
                center: .center, startRadius: 0, endRadius: 130
            )

            // Moon — shifted up to leave clear space for text
            WidgetMoonView(entry: entry, size: 82)
                .offset(y: -18)

            // Bottom scrim — tall and dark enough to guarantee readability
            VStack {
                Spacer()
                Rectangle()
                    .fill(LinearGradient(
                        colors: [
                            Color.black.opacity(0.96),
                            Color.black.opacity(0.80),
                            Color.black.opacity(0.30),
                            Color.clear
                        ],
                        startPoint: .bottom, endPoint: .top
                    ))
                    .frame(height: 88)
            }

            // Text overlay — bottom
            VStack {
                Spacer()
                VStack(spacing: 3) {
                    // Status badge
                    if entry.fastActive {
                        HStack(spacing: 3) {
                            Image(systemName: "flame.fill").font(.system(size: 7))
                            Text("Fasting")
                                .font(.system(size: 8, weight: .semibold))
                        }
                        .foregroundStyle(gold)
                    } else if let festival = entry.festivalName {
                        Text(festival)
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(gold)
                            .lineLimit(1)
                    } else if entry.isFastingDay {
                        HStack(spacing: 3) {
                            Circle().fill(gold).frame(width: 4, height: 4)
                            Text("Fasting Day")
                                .font(.system(size: 8, weight: .semibold))
                                .foregroundStyle(gold)
                        }
                    }

                    // Tithi name
                    Text(entry.tithiName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.9), radius: 4, x: 0, y: 1)

                    // Paksha + illumination
                    Text("\(entry.paksha) · \(Int(entry.moonIllumination))%")
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.68))
                        .shadow(color: .black.opacity(0.7), radius: 2)
                }
                .padding(.bottom, 12)
            }

            // VRATA mark — top right
            VStack {
                HStack {
                    Spacer()
                    Text("VRATA")
                        .font(.system(size: 7, weight: .medium))
                        .foregroundStyle(gold.opacity(0.4))
                        .tracking(2)
                        .padding(.top, 9)
                        .padding(.trailing, 9)
                }
                Spacer()
            }
        }
    }
}

// MARK: - Medium Widget

struct TithiMediumView: View {
    let entry: TithiEntry
    private let gold = Color(red: 0.831, green: 0.686, blue: 0.216)

    var body: some View {
        ZStack {
            // Background — pure black matches NASA moon image background exactly
            Color.black

            // Centred glow so both halves of the widget feel uniform
            RadialGradient(
                colors: [
                    entry.glowColor.opacity(0.12 * entry.glowIntensity),
                    Color.clear
                ],
                center: .center,
                startRadius: 10,
                endRadius: 200
            )

            HStack(spacing: 0) {

                // ---- Left: Moon — fixed width, clipped ----
                ZStack {
                    WidgetMoonView(entry: entry, size: 95)
                }
                .frame(width: 142)
                .clipped()

                // Thin divider
                Color.white.opacity(0.08)
                    .frame(width: 0.5)

                // ---- Right: Info — gets all remaining width ----
                infoColumn
                    .padding(.horizontal, 13)
                    .padding(.vertical, 11)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            // VRATA watermark — top right corner
            VStack {
                HStack {
                    Spacer()
                    Text("V R A T A")
                        .font(.system(size: 6, weight: .medium))
                        .foregroundStyle(gold.opacity(0.22))
                        .tracking(2)
                        .padding(.top, 7)
                        .padding(.trailing, 8)
                }
                Spacer()
            }
        }
    }

    // MARK: - Info column

    private var infoColumn: some View {
        VStack(alignment: .leading, spacing: 0) {

            // Tithi name — largest element, always first
            Text(entry.tithiName)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            // Paksha · Lunar month
            Text("\(entry.paksha) · \(entry.lunarMonthName)")
                .font(.system(size: 9.5))
                .foregroundStyle(.white.opacity(0.55))
                .lineLimit(1)
                .padding(.top, 3)

            // Festival or fast badge
            fastBadge
                .padding(.top, 4)

            Spacer(minLength: 4).frame(maxHeight: 12)

            // Countdown or live timer
            bottomBlock

            // Moon illumination bar
            illuminationBar
                .padding(.top, 6)
        }
    }

    @ViewBuilder
    private var fastBadge: some View {
        if let festival = entry.festivalName {
            Text(festival)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(gold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        } else if entry.isFastingDay, let type = entry.fastingType {
            HStack(spacing: 3) {
                Circle().fill(gold).frame(width: 4, height: 4)
                Text("\(type.capitalized) Fast")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(gold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        } else {
            // Empty placeholder keeps layout stable
            Color.clear.frame(height: 10)
        }
    }

    @ViewBuilder
    private var bottomBlock: some View {
        if entry.fastActive, let start = entry.fastStartTime {
            // ── Active fast: live timer + streak fuel ──
            HStack(spacing: 3) {
                Image(systemName: "flame.fill").font(.system(size: 8)).foregroundStyle(gold)
                Text("Fasting").font(.system(size: 9, weight: .semibold)).foregroundStyle(gold)
                if entry.currentStreak > 1 {
                    Text("· \(entry.currentStreak) day streak")
                        .font(.system(size: 8)).foregroundStyle(gold.opacity(0.70))
                }
            }
            Text(start, style: .timer)
                .font(.system(size: 19, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .lineLimit(1)

        } else {
            // ── Streak row ──
            if entry.currentStreak > 0 {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(gold)
                    Text("\(entry.currentStreak)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(gold)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("day")
                        Text("streak")
                    }
                    .font(.system(size: 7.5, weight: .medium))
                    .foregroundStyle(.white.opacity(0.52))
                }
            } else if entry.totalFasts > 0 {
                // No streak yet — show total fasts as encouragement
                HStack(spacing: 3) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 9)).foregroundStyle(gold.opacity(0.8))
                    Text("\(entry.totalFasts) fasts completed")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundStyle(.white.opacity(0.62))
                }
            }

            // ── Next sacred day ──
            if let next = entry.nextSacredDayName, entry.nextSacredDayDaysAway > 0 {
                HStack(spacing: 0) {
                    Text(entry.nextSacredDayDaysAway == 1 ? "Tomorrow · " : "In \(entry.nextSacredDayDaysAway)d · ")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.white.opacity(0.46))
                    Text(next)
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.78))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .padding(.top, entry.currentStreak > 0 || entry.totalFasts > 0 ? 3 : 0)
            }

            // ── Level badge (shown when streak is 0 and no next fast info) ──
            if entry.currentStreak == 0 && entry.nextSacredDayDaysAway == 0 {
                HStack(spacing: 3) {
                    Image(systemName: "shield.fill")
                        .font(.system(size: 9)).foregroundStyle(gold.opacity(0.7))
                    Text(entry.levelName)
                        .font(.system(size: 9.5, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.65))
                }
            }
        }
    }

    private var illuminationBar: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("\(Int(entry.moonIllumination))% illuminated")
                .font(.system(size: 7.5))
                .foregroundStyle(.white.opacity(0.38))
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.08))
                        .frame(height: 2.5)
                    Capsule()
                        .fill(LinearGradient(
                            colors: [gold.opacity(0.5), gold],
                            startPoint: .leading, endPoint: .trailing
                        ))
                        .frame(
                            width: geo.size.width * CGFloat(entry.moonIllumination / 100.0),
                            height: 2.5
                        )
                }
            }
            .frame(height: 2.5)
        }
    }
}

// MARK: - Entry View

struct TithiWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: TithiEntry

    var body: some View {
        switch family {
        case .systemSmall: TithiSmallView(entry: entry)
        default:           TithiMediumView(entry: entry)
        }
    }
}

// MARK: - Widget

struct TithiHomeWidget: Widget {
    let kind = "TithiHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TithiProvider()) { entry in
            TithiWidgetEntryView(entry: entry)
                .containerBackground(Color.black, for: .widget)
        }
        .configurationDisplayName("Today's Tithi")
        .description("Moon phase, tithi, and fasting status at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Previews

#Preview(as: .systemSmall) {
    TithiHomeWidget()
} timeline: {
    TithiEntry.placeholder
}

#Preview(as: .systemMedium) {
    TithiHomeWidget()
} timeline: {
    TithiEntry.placeholder
}
