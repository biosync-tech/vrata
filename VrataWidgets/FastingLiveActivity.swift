import ActivityKit
import WidgetKit
import SwiftUI

// MARK: - Attributes (mirror of main app's FastingActivityAttributes)
// Must be structurally identical to the definition in FastingActivityService.swift.
struct FastingActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var metabolicPhaseName: String
        var metabolicPhaseIcon: String
        var fastTypeName: String
        var fastTypeIcon: String
        var fastColorHex: String
        var progress: Double
        var fastDurationHours: Int
    }

    var fastTypeId: String
    var fastHindiName: String
    var startTime: Date
}

// MARK: - Live Activity Widget

struct FastingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FastingActivityAttributes.self) { context in
            // Lock screen / StandBy / banner view
            FastingLockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: context.state.fastTypeIcon)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(hex: context.state.fastColorHex))
                        VStack(alignment: .leading, spacing: 1) {
                            Text(context.state.fastTypeName)
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                            Text(context.attributes.fastHindiName)
                                .font(.system(size: 9))
                                .foregroundStyle(Color(hex: context.state.fastColorHex))
                        }
                    }
                    .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 1) {
                        if context.state.metabolicPhaseName == "Complete" {
                            Text("Complete ✓")
                                .font(.caption.bold())
                                .foregroundStyle(Color(hex: "#10B981"))
                        } else {
                            let endDate = context.attributes.startTime.addingTimeInterval(
                                Double(context.state.fastDurationHours) * 3600
                            )
                            Text(timerInterval: context.attributes.startTime...endDate, countsDown: false)
                                .monospacedDigit()
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.white)
                        }
                        Text(context.state.metabolicPhaseName)
                            .font(.system(size: 9))
                            .foregroundStyle(Color(hex: context.state.fastColorHex))
                    }
                    .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 4) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color.white.opacity(0.15))
                                    .frame(height: 3)
                                RoundedRectangle(cornerRadius: 2)
                                    .fill(Color(hex: context.state.fastColorHex))
                                    .frame(width: geo.size.width * context.state.progress, height: 3)
                            }
                        }
                        .frame(height: 3)

                        HStack {
                            Image(systemName: context.state.metabolicPhaseIcon)
                                .font(.system(size: 9))
                                .foregroundStyle(Color(hex: context.state.fastColorHex))
                            Text(context.state.metabolicPhaseName)
                                .font(.system(size: 10))
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            Text("\(Int(context.state.progress * 100))%")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Color(hex: context.state.fastColorHex))
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.bottom, 4)
                }
            } compactLeading: {
                HStack(spacing: 3) {
                    Image(systemName: "moon.haze")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: context.state.fastColorHex))
                    Text(context.state.fastTypeName)
                        .font(.caption2.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }
            } compactTrailing: {
                if context.state.metabolicPhaseName == "Complete" {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: "#10B981"))
                } else {
                    let endDate = context.attributes.startTime.addingTimeInterval(
                        Double(context.state.fastDurationHours) * 3600
                    )
                    Text(timerInterval: context.attributes.startTime...endDate, countsDown: false)
                        .monospacedDigit()
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(minWidth: 44)
                }
            } minimal: {
                Image(systemName: context.state.metabolicPhaseIcon)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: context.state.fastColorHex))
            }
        }
    }
}

// MARK: - Lock Screen View

private struct FastingLockScreenView: View {
    let context: ActivityViewContext<FastingActivityAttributes>

    var body: some View {
        HStack(spacing: 14) {
            // Left: icon circle
            ZStack {
                Circle()
                    .fill(Color(hex: context.state.fastColorHex).opacity(0.18))
                    .frame(width: 48, height: 48)
                Image(systemName: context.state.fastTypeIcon)
                    .font(.system(size: 20))
                    .foregroundStyle(Color(hex: context.state.fastColorHex))
            }

            // Middle: fast name + phase
            VStack(alignment: .leading, spacing: 3) {
                Text(context.state.fastTypeName)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)

                HStack(spacing: 4) {
                    Image(systemName: context.state.metabolicPhaseIcon)
                        .font(.system(size: 10))
                        .foregroundStyle(Color(hex: context.state.fastColorHex))
                    Text(context.state.metabolicPhaseName)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.7))
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.12))
                            .frame(height: 3)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(hex: context.state.fastColorHex))
                            .frame(width: geo.size.width * context.state.progress, height: 3)
                    }
                }
                .frame(height: 3)
            }

            Spacer()

            // Right: elapsed timer or complete badge
            VStack(alignment: .trailing, spacing: 2) {
                if context.state.metabolicPhaseName == "Complete" {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(Color(hex: "#10B981"))
                } else {
                    let endDate = context.attributes.startTime.addingTimeInterval(
                        Double(context.state.fastDurationHours) * 3600
                    )
                    Text(timerInterval: context.attributes.startTime...endDate, countsDown: false)
                        .monospacedDigit()
                        .font(.system(size: 18, weight: .bold).monospacedDigit())
                        .foregroundStyle(.white)
                }
                Text("\(Int(context.state.progress * 100))%")
                    .font(.system(size: 11))
                    .foregroundStyle(Color(hex: context.state.fastColorHex))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(hex: "#050505"))
    }
}

// MARK: - Color Hex (local to widget extension)
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}
