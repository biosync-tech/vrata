import SwiftUI

/// Slides up from the bottom of the screen when a fast milestone is crossed.
struct MilestoneToastView: View {
    let milestone: FastMilestone
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            // Header row
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(milestone.color.opacity(0.2))
                        .frame(width: 44, height: 44)
                    Image(systemName: milestone.icon)
                        .font(.system(size: 18))
                        .foregroundStyle(milestone.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: AppSpacing.sm) {
                        Text(milestone.title)
                            .font(.system(size: AppFontSize.base, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("+ \(milestone.spBonus) SP")
                            .font(.system(size: AppFontSize.xs, weight: .semibold))
                            .foregroundStyle(AppColors.gold)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(AppColors.gold.opacity(0.15)))
                    }
                    Text(String(format: "%.0fh milestone reached", milestone.hours))
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(milestone.color)
                }

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppColors.textTertiary)
                        .padding(AppSpacing.sm)
                }
            }

            Divider().background(AppColors.surfaceBorder)

            // Vedic wisdom
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                Image(systemName: "om")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.gold)
                    .padding(.top, 2)
                Text(milestone.vedic)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Science
            HStack(alignment: .top, spacing: AppSpacing.sm) {
                Image(systemName: "flask.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.cyan)
                    .padding(.top, 2)
                Text(milestone.science)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .strokeBorder(milestone.color.opacity(0.4), lineWidth: 1)
                )
        )
        .shadow(color: milestone.color.opacity(0.2), radius: 12, x: 0, y: 4)
        .padding(.horizontal, AppSpacing.lg)
    }
}
