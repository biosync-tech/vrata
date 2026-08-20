import SwiftUI
import FoundationModels

// MARK: - Structured Output Schema
// @Generable guarantees the on-device model always returns these four fields —
// no JSON parsing, no structural hallucinations.

@Generable
struct FastingInsight {
    @Guide(description: "One sentence bridging this exact lunar day and the user's current body state. Warm, specific — never generic.")
    var insight: String

    @Guide(description: "A Sanskrit or Vedic term that names this moment (2–4 words, original script preferred)")
    var sanskritTerm: String

    @Guide(description: "English meaning of the Sanskrit term, as a short phrase")
    var termMeaning: String

    @Guide(description: "Ancient text citation, e.g. 'Charaka Samhita, Sutrasthana 22.36'")
    var source: String
}

// MARK: - Generator
// Observable class — cache by (tithiName + phase + calendar day) so the model
// runs at most once per meaningful state change, not on every view appear.

@Observable
final class InsightGenerator {
    var insight: FastingInsight?
    var isGenerating = false

    private let model = SystemLanguageModel.default
    private var lastCacheKey = ""

    func generateIfNeeded(tithi: TithiData, fastingPhase: MetabolicPhase?) async {
        let today = Calendar.current.startOfDay(for: Date()).timeIntervalSinceReferenceDate
        let newKey = "\(tithi.tithiName)|\(tithi.paksha)|\(fastingPhase?.rawValue ?? "none")|\(today)"
        guard newKey != lastCacheKey else { return }

        guard case .available = model.availability else { return }

        isGenerating = true
        lastCacheKey = newKey
        defer { isGenerating = false }

        let instructions = Instructions("""
            You are a Vedic wellness guide for a Hindu fasting app. \
            Bridge ancient lunar wisdom with modern metabolic science. \
            Be specific to the exact tithi and fasting phase — never generic. \
            Keep each field concise. Use correct Sanskrit where possible.
            """)

        var phaseContext = ""
        if let phase = fastingPhase {
            phaseContext = "Current metabolic phase: \(phase.rawValue) — \(phase.description). Vedic parallel: \(phase.vedicParallel.meaning)."
        }

        let promptText = """
            Lunar day: \(tithi.tithiName), \(tithi.paksha) Paksha, month of \(tithi.lunarMonthName).
            Nakshatra: \(tithi.nakshatraName).
            \(tithi.isFastingDay ? "Today is a sacred fasting day (\(tithi.fastingType ?? "vrata"))." : "Regular day — sattvic diet.")
            \(phaseContext)
            Traditional contemplation: \(tithi.contemplation)
            Generate a personalized insight for this exact moment.
            """

        let session = LanguageModelSession(instructions: instructions)
        if let response = try? await session.respond(to: Prompt(promptText), generating: FastingInsight.self) {
            insight = response.content
        }
    }
}

// MARK: - View

struct FastingInsightView: View {
    let tithi: TithiData
    let fastingPhase: MetabolicPhase?

    @State private var generator = InsightGenerator()

    var body: some View {
        Group {
            if generator.isGenerating {
                loadingCard
            } else if let insight = generator.insight {
                aiInsightCard(insight)
            } else {
                contemplationCard
            }
        }
        .task {
            await generator.generateIfNeeded(tithi: tithi, fastingPhase: fastingPhase)
        }
        .onChange(of: tithi.tithiName) { _, _ in
            Task { await generator.generateIfNeeded(tithi: tithi, fastingPhase: fastingPhase) }
        }
        .onChange(of: fastingPhase?.rawValue) { _, _ in
            Task { await generator.generateIfNeeded(tithi: tithi, fastingPhase: fastingPhase) }
        }
    }

    // MARK: - Loading

    private var loadingCard: some View {
        HStack(spacing: AppSpacing.md) {
            ProgressView()
                .tint(AppColors.gold)
                .scaleEffect(0.8)
            VStack(alignment: .leading, spacing: 4) {
                Text("Generating insight…")
                    .font(.system(size: AppFontSize.xs, weight: .medium))
                    .foregroundStyle(AppColors.gold)
                Text("Apple Intelligence · On-device")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textSecondary)
            }
            Spacer()
        }
        .padding(AppSpacing.md)
        .glassEffect(.regular)
    }

    // MARK: - AI Insight Card

    private func aiInsightCard(_ insight: FastingInsight) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            // Header badge
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                Text("Vedic Insight")
                    .font(.system(size: AppFontSize.xs, weight: .semibold))
                    .foregroundStyle(AppColors.gold)
                Spacer()
                Text("Apple Intelligence")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(AppColors.textSecondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(AppColors.textSecondary.opacity(0.12))
                    )
            }

            // Main insight
            Text(insight.insight)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)

            Divider()
                .background(Color.white.opacity(0.08))

            // Sanskrit term + source
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(insight.sanskritTerm)
                        .font(.system(size: AppFontSize.xs, weight: .semibold, design: .serif))
                        .foregroundStyle(AppColors.gold)
                    Text(insight.termMeaning)
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Text(insight.source)
                    .font(.system(size: 9))
                    .foregroundStyle(AppColors.textSecondary.opacity(0.7))
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 120)
            }
        }
        .padding(AppSpacing.md)
        .glassEffect(.regular)
    }

    // MARK: - Fallback Card (Apple Intelligence unavailable)
    // Falls back to the curated contemplation built into TithiData —
    // every user sees value regardless of device eligibility.

    private var contemplationCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: "quote.opening")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(AppColors.gold)
                Text("Today's Contemplation")
                    .font(.system(size: AppFontSize.xs, weight: .semibold))
                    .foregroundStyle(AppColors.gold)
            }
            Text(tithi.contemplation)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
        }
        .padding(AppSpacing.md)
        .glassEffect(.regular)
    }
}
