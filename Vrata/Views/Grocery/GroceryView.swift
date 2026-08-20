import SwiftUI

struct GroceryView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedTab = 0 // 0 = Allowed, 1 = Prohibited
    
    /// Determines the correct food set based on:
    /// 1. Active fast (user started a timer for a specific type)
    /// 2. Today's tithi-based fasting type (auto-detected)
    /// 3. Regular day (default sattvic guidance)
    private var currentFoodSet: ObservanceFoodSet {
        // If user has an active fast, use that fasting type
        if let activeFast = appState.activeFast {
            return GroceryData.foodSet(forFastingType: activeFast.id)
        }
        // Otherwise, use today's detected fasting type
        return GroceryData.foodSet(forFastingType: appState.tithiData.fastingType)
    }
    
    private var currentAllowed: [FoodItem] { currentFoodSet.allowed }
    private var currentProhibited: [FoodItem] { currentFoodSet.prohibited }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Header
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Vrata Grocery")
                            .font(.serifHeading(AppFontSize.xxxl))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text(currentFoodSet.dietarySummary)
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Guidance card
                    guidanceCard
                    
                    // Tab selector
                    tabSelector
                    
                    // Food list
                    if selectedTab == 0 {
                        foodList(items: currentAllowed, isAllowed: true)
                    } else {
                        foodList(items: currentProhibited, isAllowed: false)
                    }
                    
                    // Salt notice
                    saltNotice
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
        }
    }
    
    // MARK: - Guidance Card
    private var guidanceCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: AppSpacing.sm) {
                Text(currentFoodSet.observanceName)
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.success)
                Text(currentFoodSet.hindiName)
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(AppColors.gold)
            }
            
            Text(currentFoodSet.dietarySummary)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(AppColors.gold.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Tab Selector
    private var tabSelector: some View {
        HStack(spacing: AppSpacing.md) {
            tabButton(
                title: "Allowed (\(currentAllowed.count))",
                isSelected: selectedTab == 0,
                color: AppColors.success
            ) {
                withAnimation { selectedTab = 0 }
            }
            
            tabButton(
                title: "Prohibited (\(currentProhibited.count))",
                isSelected: selectedTab == 1,
                color: AppColors.error
            ) {
                withAnimation { selectedTab = 1 }
            }
        }
    }
    
    private func tabButton(title: String, isSelected: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: isSelected
                      ? (color == AppColors.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                      : (color == AppColors.success ? "checkmark.circle" : "xmark.circle"))
                    .foregroundStyle(isSelected ? color : AppColors.textTertiary)
                    .font(.system(size: AppFontSize.sm))
                
                Text(title)
                    .font(.system(size: AppFontSize.sm, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? color : AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .background(
                Capsule()
                    .fill(isSelected ? color.opacity(0.12) : Color.clear)
                    .overlay(
                        Capsule()
                            .stroke(isSelected ? color.opacity(0.3) : AppColors.surfaceBorder, lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Food List
    private func foodList(items: [FoodItem], isAllowed: Bool) -> some View {
        VStack(spacing: AppSpacing.sm) {
            ForEach(items) { item in
                foodRow(item, isAllowed: isAllowed)
            }
        }
    }
    
    private func foodRow(_ item: FoodItem, isAllowed: Bool) -> some View {
        HStack(spacing: AppSpacing.md) {
            Image(systemName: isAllowed ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(isAllowed ? AppColors.success : AppColors.error)
                .font(.system(size: AppFontSize.xl))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                
                HStack(spacing: AppSpacing.sm) {
                    Text(item.category)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                    
                    Text("·")
                        .foregroundStyle(AppColors.textTertiary)
                    
                    Text(item.note)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
            
            Spacer()
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
    }
    
    // MARK: - Salt Notice
    private var saltNotice: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppColors.warning)
                .font(.system(size: AppFontSize.sm))
            
            Text("Always use Sendha Namak (Rock Salt) only during fasts. Common salt is prohibited.")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.warning.opacity(0.08))
        )
    }
}

#Preview {
    GroceryView()
        .environment(AppState())
}
