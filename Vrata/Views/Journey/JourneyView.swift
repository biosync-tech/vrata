import SwiftUI

struct JourneyView: View {
    @Environment(AppState.self) private var appState
    @State private var showPremium = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Header
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Your Journey")
                            .font(.system(size: AppFontSize.xxxl, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("Spiritual Progress & Achievements")
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Level card
                    levelCard
                    
                    // Streak card
                    streakCard
                    
                    // Fasting breakdown
                    fastingBreakdownSection
                    
                    // Badges section
                    badgesSection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .sheet(isPresented: $showPremium) {
                PremiumView()
            }
        }
    }
    
    // MARK: - Level Card
    private var levelCard: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                // Level icon
                ZStack {
                    Circle()
                        .fill(AppColors.gold.opacity(0.15))
                        .frame(width: 44, height: 44)
                    Image(systemName: "shield.fill")
                        .foregroundStyle(AppColors.gold)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(appState.userStats.levelName)
                        .font(.system(size: AppFontSize.lg, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Level \(appState.userStats.level)")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(appState.userStats.totalPoints)")
                        .font(.system(size: AppFontSize.xxl, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("pts")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            
            // Progress bar
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppColors.surfaceHighlight)
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [AppColors.gold, AppColors.goldLight]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * appState.userStats.levelProgress, height: 8)
                    }
                }
                .frame(height: 8)
                
                Text("\(appState.userStats.totalPoints) / \(appState.userStats.nextLevelPoints) points to next level")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }
    
    // MARK: - Streak Card
    private var streakCard: some View {
        VStack(spacing: AppSpacing.xl) {
            VStack(spacing: AppSpacing.sm) {
                Image(systemName: "flame.fill")
                    .font(.system(size: AppFontSize.xxl))
                    .foregroundStyle(AppColors.satyanarayan)
                
                Text("\(appState.userStats.currentStreak)")
                    .font(.system(size: AppFontSize.mega, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
                
                Text("Day Streak")
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(AppColors.textSecondary)
            }
            
            Divider()
                .background(AppColors.surfaceBorder)
            
            HStack {
                statRow(label: "Longest Streak", value: "\(appState.userStats.longestStreak) days")
                Spacer()
                statRow(label: "Total Fasts", value: "\(appState.userStats.totalFasts)", alignment: .trailing)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }
    
    private func statRow(label: String, value: String, alignment: HorizontalAlignment = .leading) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(label)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
            Text(value)
                .font(.system(size: AppFontSize.base, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
        }
    }
    
    // MARK: - Fasting Breakdown
    private var fastingBreakdownSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Fasting Breakdown")
                .font(.system(size: AppFontSize.xl, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            
            if appState.isPremium {
                HStack(spacing: AppSpacing.md) {
                    breakdownCard(
                        label: "Ekadashi",
                        count: appState.userStats.ekadashiCount,
                        color: AppColors.ekadashi
                    )
                    breakdownCard(
                        label: "Purnima",
                        count: appState.userStats.purnimaCount,
                        color: AppColors.purnima
                    )
                    breakdownCard(
                        label: "Amavasya",
                        count: appState.userStats.amavasyaCount,
                        color: AppColors.amavasya
                    )
                }
            } else {
                PremiumGate(
                    title: "Vrata Pro",
                    subtitle: "Unlock detailed fasting analytics",
                    onViewPlans: { showPremium = true }
                )
            }
        }
    }
    
    private func breakdownCard(label: String, count: Int, color: Color) -> some View {
        VStack(spacing: AppSpacing.sm) {
            Text("\(count)")
                .font(.system(size: AppFontSize.xxl, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Badges Section
    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Badges & Achievements")
                .font(.system(size: AppFontSize.xl, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            
            if appState.isPremium {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: AppSpacing.md),
                    GridItem(.flexible(), spacing: AppSpacing.md)
                ], spacing: AppSpacing.md) {
                    ForEach(Badge.allBadges) { badge in
                        badgeCard(badge)
                    }
                }
            } else {
                PremiumGate(
                    title: "Vrata Pro",
                    subtitle: "Unlock all 10 badges and achievements",
                    onViewPlans: { showPremium = true }
                )
            }
        }
    }
    
    private func badgeCard(_ badge: Badge) -> some View {
        VStack(spacing: AppSpacing.sm) {
            ZStack {
                Circle()
                    .fill(badge.isEarned ? AppColors.gold.opacity(0.2) : AppColors.surfaceHighlight)
                    .frame(width: 48, height: 48)
                
                Image(systemName: badge.icon)
                    .font(.system(size: AppFontSize.xl))
                    .foregroundStyle(badge.isEarned ? AppColors.gold : AppColors.textTertiary)
            }
            
            Text(badge.name)
                .font(.system(size: AppFontSize.xs, weight: .semibold))
                .foregroundStyle(badge.isEarned ? AppColors.textPrimary : AppColors.textTertiary)
            
            Text(badge.description)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(badge.isEarned ? AppColors.gold.opacity(0.3) : AppColors.surfaceBorder, lineWidth: 1)
                )
        )
    }
}

#Preview {
    JourneyView()
        .environment(AppState())
}
