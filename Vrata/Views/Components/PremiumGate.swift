import SwiftUI

struct PremiumGate: View {
    @Environment(AppState.self) private var appState
    let title: String
    let subtitle: String
    var showViewPlans: Bool = true
    var onViewPlans: (() -> Void)? = nil
    
    var body: some View {
        if !appState.isPremium {
            VStack(spacing: AppSpacing.lg) {
                // Lock icon
                ZStack {
                    Circle()
                        .fill(AppColors.goldDark.opacity(0.3))
                        .frame(width: 60, height: 60)
                    Image(systemName: "lock.fill")
                        .font(.title2)
                        .foregroundStyle(AppColors.gold)
                }
                
                Text(title)
                    .font(.system(size: AppFontSize.lg, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                
                Text(subtitle)
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                
                if showViewPlans {
                    Button(action: { onViewPlans?() }) {
                        Text("View Plans")
                            .font(.system(size: AppFontSize.base, weight: .semibold))
                            .foregroundStyle(AppColors.background)
                            .padding(.horizontal, AppSpacing.xxl)
                            .padding(.vertical, AppSpacing.md)
                            .background(AppColors.gold)
                            .clipShape(Capsule())
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.xxxl)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(AppColors.gold.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}
