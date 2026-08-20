//
//  MoonHealthCardView.swift
//  Vrata
//
//  Displays a single MoonHealthCard with title, source,
//  health domain badge, and body text.
//

import SwiftUI

struct MoonHealthCardView: View {
    let card: MoonHealthCard

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            // Health domain badge
            Text(card.healthDomain)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(badgeColor)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, 3)
                .background(
                    Capsule()
                        .fill(badgeColor.opacity(0.15))
                )

            // Title
            Text(card.title)
                .font(.serifHeading(AppFontSize.sm))
                .foregroundStyle(AppColors.textPrimary)

            // Body
            Text(card.body)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            // Source attribution
            Text("— \(card.source)")
                .font(.system(size: 10, weight: .medium).italic())
                .foregroundStyle(AppColors.gold.opacity(0.8))
                .padding(.top, 2)
        }
        .padding(AppSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private var badgeColor: Color {
        switch card.pakshaTag {
        case .ekadashi: return AppColors.ekadashi
        case .purnima: return AppColors.purnima
        case .amavasya: return AppColors.amavasya
        case .shukla: return AppColors.gold
        case .krishna: return Color(hex: "#8E8E93")
        case .any: return AppColors.pradosh
        }
    }
}
