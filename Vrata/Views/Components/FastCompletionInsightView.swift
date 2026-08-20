import SwiftUI

/// A minimal completion sheet showing a Vedic shloka relevant to the completed fast.
/// Shown once at the high-receptivity moment when the user finishes a fast.
struct FastCompletionInsightView: View {
    @Environment(\.dismiss) private var dismiss
    let fastType: FastingType?
    var durationSeconds: Int = 0
    var metabolicPhase: MetabolicPhase = .fed

    @State private var shareImage: UIImage? = nil
    @State private var isPreparingShare = false
    @State private var showShareSheet = false

    private var insight: VedicInsight {
        VedicInsight.forFastType(fastType?.id)
    }

    var body: some View {
        VStack(spacing: AppSpacing.xxl) {
            Spacer()

            // Completion mark
            ZStack {
                Circle()
                    .fill(AppColors.gold.opacity(0.15))
                    .frame(width: 80, height: 80)
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(AppColors.gold)
            }

            Text("Fast Complete")
                .font(.serifHeading(AppFontSize.xxl))
                .foregroundStyle(AppColors.textPrimary)

            // Shloka
            VStack(spacing: AppSpacing.md) {
                Text(insight.sanskrit)
                    .font(.serifHeading(AppFontSize.sm).italic())
                    .foregroundStyle(AppColors.gold)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)

                Text(insight.translation)
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)

                Text("— \(insight.source)")
                    .font(.system(size: AppFontSize.xs).italic())
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.xxl)

            Spacer()

            // Share Achievement button
            Button {
                Task {
                    isPreparingShare = true
                    let card = FastShareCardView(
                        fastType: fastType,
                        durationSeconds: durationSeconds,
                        metabolicPhase: metabolicPhase,
                        tithiName: fastType?.hindiName ?? "",
                        dateCompleted: Date()
                    )
                    if let uiImage = await ShareCardHelper.renderCard(card) {
                        shareImage = uiImage
                        showShareSheet = true
                    }
                    isPreparingShare = false
                }
            } label: {
                HStack(spacing: AppSpacing.sm) {
                    if isPreparingShare {
                        ProgressView()
                            .tint(AppColors.gold)
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: AppFontSize.base, weight: .semibold))
                    }
                    Text(isPreparingShare ? "Preparing..." : "Share Achievement")
                        .font(.system(size: AppFontSize.base, weight: .semibold))
                }
                .foregroundStyle(AppColors.gold)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .strokeBorder(AppColors.gold, lineWidth: 1)
                )
            }
            .disabled(isPreparingShare)
            .padding(.horizontal, AppSpacing.xxl)

            // Continue button
            Button(action: { dismiss() }) {
                Text("Continue")
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(AppColors.gold)
                    )
            }
            .padding(.horizontal, AppSpacing.xxl)
            .padding(.bottom, AppSpacing.xxl)
        }
        .background(AppColors.background)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showShareSheet, onDismiss: { shareImage = nil }) {
            if let img = shareImage {
                ActivityViewControllerRepresentable(image: img) {
                    showShareSheet = false
                }
                .ignoresSafeArea()
                .presentationDetents([.medium, .large])
            }
        }
    }
}

// MARK: - Vedic Insight Data

struct VedicInsight {
    let sanskrit: String
    let translation: String
    let source: String

    /// Returns a shloka matched to the fasting type. All sourced from scripture.
    static func forFastType(_ id: String?) -> VedicInsight {
        switch id {
        case "ekadashi":
            return VedicInsight(
                sanskrit: "एकादश्यां तु कर्तव्यम् उपवासं विशेषतः।\nन तत्र विद्यते पापं यत् पापं व्रतिनां भवेत्॥",
                translation: "One who observes the Ekadashi fast with devotion is freed from sin. There is no penance equal to fasting on this day.",
                source: "Padma Purana, Uttara Khanda 23.2"
            )
        case "purnima":
            return VedicInsight(
                sanskrit: "पूर्णिमायां तु यो भुङ्क्ते मासस्यैकं दिनं व्रती।\nस लभेत् सर्वकामानि विष्णुलोकं च गच्छति॥",
                translation: "One who fasts on the full moon day with faith attains all desires and reaches the abode of Vishnu.",
                source: "Skanda Purana, Vaishnava Khanda 17.44"
            )
        case "amavasya":
            return VedicInsight(
                sanskrit: "अमावास्यायां तु यो भक्त्या पितॄन् संतर्पयेन्नरः।\nपितरस्तस्य तुष्यन्ति प्रयच्छन्ति शुभं फलम्॥",
                translation: "One who honors the ancestors with devotion on the new moon receives their blessings and auspicious fruits.",
                source: "Matsya Purana 17.38"
            )
        case "pradosh":
            return VedicInsight(
                sanskrit: "प्रदोषे शिवपूजायां विधिना यः समाचरेत्।\nसर्वपापविनिर्मुक्तो शिवलोकं स गच्छति॥",
                translation: "One who worships Shiva during Pradosh with proper observance is freed from all sins and attains Shiva's abode.",
                source: "Skanda Purana, Shiva Rahasya Khanda 11.18"
            )
        case "somvar":
            return VedicInsight(
                sanskrit: "सोमवारे व्रतं कृत्वा शिवं सम्पूज्य भक्तितः।\nसर्वदुःखविनिर्मुक्तो लभते शिवसायुज्यम्॥",
                translation: "By observing the Monday fast and worshipping Shiva with devotion, one is freed from all sorrows.",
                source: "Shiva Purana, Vidyeshvara Samhita 12.8"
            )
        case "satyanarayan":
            return VedicInsight(
                sanskrit: "सत्यनारायणं देवं यो भजेत् सततं नरः।\nसर्वसिद्धिमवाप्नोति विष्णुलोकं च गच्छति॥",
                translation: "One who worships Lord Satyanarayan with steady devotion attains all success and reaches the divine realm.",
                source: "Skanda Purana, Reva Khanda 27.1"
            )
        default:
            return VedicInsight(
                sanskrit: "तपसा ब्रह्म विजिज्ञासस्व।\nतपो ब्रह्मेति।",
                translation: "Seek to know Brahman through tapas (austerity). Tapas is Brahman.",
                source: "Taittiriya Upanishad 3.2"
            )
        }
    }
}

#Preview {
    FastCompletionInsightView(fastType: FastingType.allTypes.first)
        .environment(AppState())
}
