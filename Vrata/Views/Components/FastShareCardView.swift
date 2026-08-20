import SwiftUI

// MARK: - Fast Share Card View

/// A 390×390 shareable completion card rendered as a static image.
/// Designed for WhatsApp, Instagram Stories, and general share sheets.
struct FastShareCardView: View {
    let fastType: FastingType?
    let durationSeconds: Int
    let metabolicPhase: MetabolicPhase
    let tithiName: String
    let dateCompleted: Date

    // MARK: - Derived helpers

    private var typeColor: Color {
        fastType?.color ?? AppColors.gold
    }

    private var formattedDuration: String {
        let hours = durationSeconds / 3600
        let minutes = (durationSeconds % 3600) / 60
        if hours > 0 && minutes > 0 {
            return "\(hours) hr \(minutes) min"
        } else if hours > 0 {
            return "\(hours) hours"
        } else {
            return "\(minutes) minutes"
        }
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: dateCompleted)
    }

    private var milestoneLabel: String {
        switch metabolicPhase {
        case .fed:         return "Fast Initiated"
        case .earlyFast:   return "Glycogen Depleting"
        case .fatBurning:  return "Fat Burning Active"
        case .ketosis:     return "Ketosis Reached"
        case .deepKetosis: return "Deep Ketosis"
        case .autophagy:   return "Autophagy Reached"
        }
    }

    private var milestoneIcon: String {
        metabolicPhase.icon
    }

    private var insight: VedicInsight {
        VedicInsight.forFastType(fastType?.id)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            // ── Background ──────────────────────────────────────────────
            AppColors.background
                .ignoresSafeArea()

            // Radial gold glow centered behind the icon
            RadialGradient(
                colors: [
                    AppColors.gold.opacity(0.18),
                    AppColors.gold.opacity(0.06),
                    Color.clear
                ],
                center: .center,
                startRadius: 30,
                endRadius: 210
            )

            // ── Content ─────────────────────────────────────────────────
            VStack(spacing: 0) {

                // Top bar: watermark + crescent
                HStack(alignment: .center) {
                    Text("V R A T A")
                        .font(.system(size: 10, weight: .semibold, design: .default))
                        .tracking(4)
                        .foregroundStyle(AppColors.gold.opacity(0.55))

                    Spacer()

                    Image(systemName: "moon.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(AppColors.gold.opacity(0.5))
                }
                .padding(.horizontal, 22)
                .padding(.top, 20)

                Spacer()

                // Fast type icon circle
                ZStack {
                    // Outer glow ring
                    Circle()
                        .fill(typeColor.opacity(0.10))
                        .frame(width: 100, height: 100)

                    // Gold ring border
                    Circle()
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    AppColors.gold.opacity(0.80),
                                    AppColors.gold.opacity(0.30),
                                    AppColors.gold.opacity(0.60)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: 84, height: 84)

                    // Icon background
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    AppColors.gold.opacity(0.22),
                                    AppColors.gold.opacity(0.08)
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 40
                            )
                        )
                        .frame(width: 80, height: 80)

                    Image(systemName: fastType?.icon ?? "moon.haze")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(AppColors.gold)
                }
                .padding(.bottom, 16)

                // Fast type name — serif heading
                Text(fastType?.name ?? "Sacred Fast")
                    .font(.system(size: 28, weight: .bold, design: .serif))
                    .foregroundStyle(AppColors.textPrimary)
                    .multilineTextAlignment(.center)

                // Sanskrit / Hindi name
                Text(fastType?.hindiName ?? "")
                    .font(.system(size: 15, weight: .medium, design: .serif))
                    .foregroundStyle(AppColors.gold)
                    .padding(.top, 4)

                Spacer()

                // ── Stats row ──────────────────────────────────────────
                HStack(spacing: 0) {
                    // Duration
                    VStack(spacing: 3) {
                        Image(systemName: "clock")
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.textTertiary)
                        Text(formattedDuration)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("Duration")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)

                    // Divider
                    Rectangle()
                        .fill(AppColors.gold.opacity(0.20))
                        .frame(width: 1, height: 36)

                    // Milestone
                    VStack(spacing: 3) {
                        Image(systemName: milestoneIcon)
                            .font(.system(size: 12))
                            .foregroundStyle(metabolicPhase.color)
                        Text(milestoneLabel)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                            .multilineTextAlignment(.center)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        Text("Milestone")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)

                    // Divider
                    Rectangle()
                        .fill(AppColors.gold.opacity(0.20))
                        .frame(width: 1, height: 36)

                    // Date
                    VStack(spacing: 3) {
                        Image(systemName: "calendar")
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.textTertiary)
                        Text(formattedDate)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.75)
                        Text("Completed")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.04))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(AppColors.gold.opacity(0.15), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 22)

                Spacer()

                // ── Divider + Shloka ───────────────────────────────────
                VStack(spacing: 10) {
                    HStack(spacing: 8) {
                        Rectangle()
                            .fill(AppColors.gold.opacity(0.30))
                            .frame(height: 0.5)
                        Image(systemName: "seal.fill")
                            .font(.system(size: 8))
                            .foregroundStyle(AppColors.gold.opacity(0.45))
                        Rectangle()
                            .fill(AppColors.gold.opacity(0.30))
                            .frame(height: 0.5)
                    }
                    .padding(.horizontal, 22)

                    Text(insight.sanskrit)
                        .font(.system(size: 10, weight: .regular, design: .serif).italic())
                        .foregroundStyle(AppColors.gold.opacity(0.70))
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 28)
                        .lineLimit(3)
                }

                // Bottom: source attribution
                Text("— \(insight.source)")
                    .font(.system(size: 9))
                    .foregroundStyle(AppColors.textTertiary)
                    .padding(.top, 6)
                    .padding(.bottom, 18)
            }
        }
        .frame(width: 390, height: 390)
    }
}

// MARK: - Share Card Helper

enum ShareCardHelper {
    /// Renders a `FastShareCardView` to a UIImage at 3× resolution.
    /// Must be called on the main actor.
    @MainActor
    static func renderCard(_ view: FastShareCardView) async -> UIImage? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3.0
        return renderer.uiImage
    }
}

// MARK: - Activity View Controller (UIKit bridge)

struct ActivityViewControllerRepresentable: UIViewControllerRepresentable {
    let image: UIImage
    var onDismiss: (() -> Void)? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        controller.completionWithItemsHandler = { _, _, _, _ in
            onDismiss?()
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    FastShareCardView(
        fastType: FastingType.allTypes.first,
        durationSeconds: 94_440,
        metabolicPhase: .ketosis,
        tithiName: "Ekadashi",
        dateCompleted: Date()
    )
}
