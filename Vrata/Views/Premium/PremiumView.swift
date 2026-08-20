//
//  PremiumView.swift
//  Vrata
//
//  Full-screen paywall using Apple's SubscriptionStoreView for the purchase flow
//  (guarantees correct IAP behavior in review) with custom marketing content.
//

import SwiftUI
import StoreKit

struct PremiumView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    private var store: StoreManager { appState.storeManager }

    var body: some View {
        NavigationStack {
            SubscriptionStoreView(productIDs: VrataProduct.allIDs) {
                VStack(spacing: 0) {
                    headerSection
                    featuresSection
                    savingsSection
                }
                .padding(.bottom, AppSpacing.xl)
            }
            .subscriptionStoreControlStyle(.buttons)
            .subscriptionStorePolicyDestination(url: URL(string: "https://sites.google.com/view/vrataapp/home")!, for: .termsOfService)
            .subscriptionStorePolicyDestination(url: URL(string: "https://sites.google.com/view/vrataapp/home")!, for: .privacyPolicy)
            .storeButton(.visible, for: .restorePurchases)
            .storeButton(.visible, for: .redeemCode)
            .subscriptionStoreButtonLabel(.action)
            .tint(AppColors.gold)
            .background(AppColors.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
            }
            .onInAppPurchaseCompletion { _, result in
                if case .success(.success(_)) = result {
                    await store.updateSubscriptionStatus()
                    dismiss()
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: AppSpacing.lg) {
            // Pro badge
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.gold, AppColors.goldLight],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: "flame.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(.white)
            }
            .shadow(color: AppColors.gold.opacity(0.3), radius: 20, y: 8)

            Text("Vrata Pro")
                .font(.serifHeading(AppFontSize.huge))
                .foregroundStyle(AppColors.gold)

            Text("Deepen your spiritual practice with\nfull access to every feature")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            // Active subscription badge
            if store.isPremium {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(AppColors.success)
                    Text("Active")
                        .font(.system(size: AppFontSize.xs, weight: .semibold))
                        .foregroundStyle(AppColors.success)
                    if !store.renewalInfo.isEmpty {
                        Text("·")
                            .foregroundStyle(AppColors.textSecondary)
                        Text(store.renewalInfo)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.sm)
                .background(AppColors.success.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.top, AppSpacing.xxl)
        .padding(.bottom, AppSpacing.xxxl)
    }

    // MARK: - Features

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(proFeatures.enumerated()), id: \.element.title) { index, feature in
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(feature.color.opacity(0.15))
                            .frame(width: 40, height: 40)

                        Image(systemName: feature.icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(feature.color)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(feature.title)
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)

                        Text(feature.subtitle)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                    }

                    Spacer()

                    Image(systemName: store.isPremium ? "checkmark.circle.fill" : "lock.fill")
                        .font(.subheadline)
                        .foregroundStyle(store.isPremium ? AppColors.success : AppColors.textTertiary)
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 20)

                if index < proFeatures.count - 1 {
                    Divider()
                        .overlay(AppColors.surfaceBorder)
                        .padding(.leading, 74)
                }
            }
        }
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
        .padding(.horizontal, 20)
    }

    // MARK: - Savings Comparison
    
    private var savingsSection: some View {
        VStack(spacing: AppSpacing.md) {
            Text("Choose Your Plan")
                .font(.system(size: AppFontSize.base, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            
            HStack(spacing: AppSpacing.md) {
                // Monthly plan
                planCard(
                    title: "Monthly",
                    price: "$2.99",
                    period: "/month",
                    detail: "$35.88/year",
                    badge: nil,
                    isHighlighted: false
                )
                
                // Annual plan
                planCard(
                    title: "Annual",
                    price: "$29.99",
                    period: "/year",
                    detail: "$2.50/month",
                    badge: "SAVE 16%",
                    isHighlighted: true
                )
            }
            
            Text("Subscribe below to get started")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
        }
        .padding(.top, AppSpacing.xxl)
        .padding(.horizontal, 20)
    }
    
    private func planCard(
        title: String,
        price: String,
        period: String,
        detail: String,
        badge: String?,
        isHighlighted: Bool
    ) -> some View {
        VStack(spacing: AppSpacing.sm) {
            if let badge {
                Text(badge)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
                    .padding(.horizontal, AppSpacing.sm)
                    .padding(.vertical, 3)
                    .background(
                        Capsule().fill(AppColors.surfaceHighlight)
                    )
            }
            
            Text(title)
                .font(.system(size: AppFontSize.sm, weight: .semibold))
                .foregroundStyle(AppColors.textSecondary)
            
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                Text(price)
                    .font(.system(size: AppFontSize.xxl, weight: .bold))
                    .foregroundStyle(isHighlighted ? AppColors.gold : AppColors.textPrimary)
                Text(period)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }
            
            Text(detail)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(isHighlighted ? AppColors.gold.opacity(0.4) : AppColors.surfaceBorder, lineWidth: 1)
                )
        )
    }
    
    // MARK: - Feature Data

    private var proFeatures: [ProFeatureInfo] {
        [
            ProFeatureInfo(
                icon: "fork.knife",
                title: "All Recipes & Meal Plans",
                subtitle: "Complete sattvic recipe collection for every fast",
                color: AppColors.success
            ),
            ProFeatureInfo(
                icon: "chart.bar.fill",
                title: "Detailed Analytics",
                subtitle: "Track your fasting patterns and spiritual progress",
                color: AppColors.ekadashi
            ),
            ProFeatureInfo(
                icon: "medal.fill",
                title: "Badges & Achievements",
                subtitle: "Earn rewards for maintaining your practice",
                color: AppColors.gold
            ),
            ProFeatureInfo(
                icon: "clock.arrow.circlepath",
                title: "Full Fasting History",
                subtitle: "Review and reflect on your complete journey",
                color: AppColors.pradosh
            ),
            ProFeatureInfo(
                icon: "headphones",
                title: "Priority Support",
                subtitle: "Direct access to guidance and help",
                color: AppColors.satyanarayan
            ),
        ]
    }
}

// MARK: - Feature Info Model

private struct ProFeatureInfo {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
}

#Preview {
    PremiumView()
        .environment(AppState())
}
