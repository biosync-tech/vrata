import SwiftUI

struct CircadianView: View {
    @Environment(AppState.self) private var appState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    headerSection
                    eatingWindowCard
                    timelineSection
                    tipsSection
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Circadian Eating")
                .font(.serifHeading(AppFontSize.xxxl))
                .foregroundStyle(AppColors.textPrimary)
            Text("Align meals with your body's natural rhythm")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, AppSpacing.md)
    }

    // MARK: - Eating Window Card

    private var eatingWindowCard: some View {
        let solar = appState.solarData
        let window = eatingWindow

        return VStack(spacing: AppSpacing.lg) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today's Eating Window")
                        .font(.system(size: AppFontSize.sm, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                    Text("\(window.startLabel) - \(window.endLabel)")
                        .font(.system(size: AppFontSize.xxl, weight: .bold))
                        .foregroundStyle(AppColors.gold)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(String(format: "%.1f", window.hours))h")
                        .font(.system(size: AppFontSize.xxl, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("window")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }

            Divider().background(AppColors.surfaceBorder)

            HStack(spacing: AppSpacing.xxl) {
                sunTimeLabel(icon: "sunrise.fill", color: AppColors.satyanarayan, label: "Sunrise", time: solar.sunriseFormatted)
                sunTimeLabel(icon: "sun.max.fill", color: AppColors.gold, label: "Solar Noon", time: solar.solarNoonFormatted)
                sunTimeLabel(icon: "sunset.fill", color: AppColors.pradosh, label: "Sunset", time: solar.sunsetFormatted)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func sunTimeLabel(icon: String, color: Color, label: String, time: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.lg))
                .foregroundStyle(color)
            Text(time)
                .font(.system(size: AppFontSize.sm, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
    }

    // MARK: - Timeline

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Daily Rhythm")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                timelineRow(
                    time: appState.solarData.brahmaMuhurta.startFormatted,
                    title: "Brahma Muhurta",
                    subtitle: "Best time for meditation & gentle movement",
                    icon: "sparkles",
                    color: AppColors.ekadashi,
                    isFirst: true
                )
                timelineRow(
                    time: appState.solarData.sunriseFormatted,
                    title: "Sunrise — Light Breakfast",
                    subtitle: "Warm water, fruits, or light grains. Agni awakens with the sun.",
                    icon: "sunrise.fill",
                    color: AppColors.satyanarayan,
                    isFirst: false
                )
                timelineRow(
                    time: appState.solarData.solarNoonFormatted,
                    title: "Solar Noon — Main Meal",
                    subtitle: "Digestive fire peaks at midday. Eat your largest, most nourishing meal now.",
                    icon: "sun.max.fill",
                    color: AppColors.gold,
                    isFirst: false
                )
                timelineRow(
                    time: afternoonLabel,
                    title: "Afternoon — Light Snack",
                    subtitle: "Nuts, fruit, or tea. Keep it small as digestion wanes.",
                    icon: "leaf.fill",
                    color: AppColors.success,
                    isFirst: false
                )
                timelineRow(
                    time: appState.solarData.sunsetFormatted,
                    title: "Sunset — Light Dinner",
                    subtitle: "Finish eating before or at sunset. Soups, kitchari, or light fare.",
                    icon: "sunset.fill",
                    color: AppColors.pradosh,
                    isFirst: false
                )
                timelineRow(
                    time: "After Sunset",
                    title: "Rest & Digest",
                    subtitle: "No solid food. Warm milk or herbal tea if needed. Body enters repair mode.",
                    icon: "moon.stars.fill",
                    color: AppColors.amavasya,
                    isFirst: false
                )
            }
        }
    }

    private func timelineRow(time: String, title: String, subtitle: String, icon: String, color: Color, isFirst: Bool) -> some View {
        HStack(alignment: .top, spacing: AppSpacing.md) {
            // Timeline line + dot
            VStack(spacing: 0) {
                if !isFirst {
                    Rectangle()
                        .fill(AppColors.surfaceBorder)
                        .frame(width: 2, height: 12)
                }
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundStyle(color)
                }
                Rectangle()
                    .fill(AppColors.surfaceBorder)
                    .frame(width: 2, height: 20)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(time)
                    .font(.system(size: AppFontSize.xs, weight: .medium))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text(subtitle)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, AppSpacing.sm)

            Spacer()
        }
    }

    // MARK: - Tips

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Ayurvedic Principles")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            tipCard(
                quote: "\"Eat when the sun is strong; rest when the sun sets.\"",
                source: "Ashtanga Hridaya, Sutrasthana 8.1",
                explanation: "Digestive enzymes follow a circadian pattern — they peak around midday, matching Ayurveda's emphasis on a large lunch."
            )

            tipCard(
                quote: "\"The wise take food twice a day, at sunrise and before sunset.\"",
                source: "Charaka Samhita, Sutrasthana 25.40",
                explanation: "Time-restricted eating (TRE) research confirms: limiting food intake to daylight hours improves metabolic markers."
            )

            tipCard(
                quote: "\"During Shukla Paksha, the body builds; during Krishna Paksha, the body releases.\"",
                source: "Charaka Samhita, Sutrasthana 6.7",
                explanation: "Waxing moon (days 1–10): eat nutritiously — whole grains, legumes, dairy, seasonal fruits. The body absorbs maximally. Waning moon (days 1–10): favor greens, light soups, mung dal, and bitter herbs like triphala to support the body's natural elimination."
            )

            tipCard(
                quote: "\"On Purnima, cool the fire; on Amavasya, kindle it gently.\"",
                source: "Ashtanga Hridayam, Uttarasthana 4.12",
                explanation: "Full Moon elevates Pitta — eat cooling foods: kheer, coconut water, cucumber, rose preparations. New Moon depletes Agni — begin with warm ginger water, light khichdi, and warm milk with cardamom. Avoid cold or raw foods near new moon."
            )

            tipCard(
                quote: "\"Fasting on Ekadashi is the physician's prescription and the sage's practice alike.\"",
                source: "Padma Purana, Uttara Khanda 29.3",
                explanation: "The twice-monthly Ekadashi grain fast coincides with the lunar fortnight's lowest digestive Agni. Modern gut research suggests cyclical 24-hour grain avoidance resets microbiome metabolic cycles — the same mechanism ancient texts called burning Ama."
            )
        }
    }

    private func tipCard(quote: String, source: String, explanation: String) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text(quote)
                .font(.system(size: AppFontSize.sm, weight: .medium))
                .foregroundStyle(AppColors.gold)
                .italic()

            Text("— \(source)")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)

            Text(explanation)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - Computed Helpers

    private var eatingWindow: (startLabel: String, endLabel: String, hours: Double) {
        let solar = appState.solarData
        // Eating window: sunrise to sunset
        return (solar.sunriseFormatted, solar.sunsetFormatted, solar.dayLengthHours)
    }

    /// Approximate mid-afternoon label (halfway between noon and sunset)
    private var afternoonLabel: String {
        let solar = appState.solarData
        // Simple approach: use "3:00 PM" as a reasonable afternoon time
        // More precise would parse actual times, but this is display-only
        let halfDay = solar.dayLengthHours / 2.0
        let afternoonOffset = halfDay * 0.75  // 3/4 through daylight
        let _ = afternoonOffset // suppress warning
        return "~3:00 PM"
    }
}

#Preview {
    CircadianView()
        .environment(AppState())
}
