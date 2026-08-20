import SwiftUI

struct RecipesView: View {
    @Environment(AppState.self) private var appState
    @State private var selectedCategory = "All"
    @State private var selectedRecipe: Recipe? = nil
    @State private var showPremium = false
    
    private let categories = ["All", "Ekadashi", "Purnima", "Seasonal"]

    private var filteredRecipes: [Recipe] {
        switch selectedCategory {
        case "All":
            return Recipe.sampleRecipes
        case "Seasonal":
            let currentRitu = Ritu.today.rawValue.lowercased()
            return Recipe.sampleRecipes.filter { $0.ritu == currentRitu }
        default:
            return Recipe.sampleRecipes.filter { $0.category.lowercased() == selectedCategory.lowercased() }
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Header
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text("Vrata Recipes")
                            .font(.serifHeading(AppFontSize.xxxl))
                            .foregroundStyle(AppColors.textPrimary)
                        Text("Nourishment for body & soul")
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Ritucharya seasonal banner
                    rituchariyaBanner

                    // Category filter
                    categoryFilter
                    
                    // Recipe cards
                    LazyVStack(spacing: AppSpacing.lg) {
                        ForEach(Array(filteredRecipes.enumerated()), id: \.element.id) { index, recipe in
                            let isLocked = index >= 3 && !appState.isPremium
                            recipeCard(recipe, isLocked: isLocked)
                                .onTapGesture {
                                    if isLocked {
                                        showPremium = true
                                    } else {
                                        selectedRecipe = recipe
                                    }
                                }
                        }
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .sheet(item: $selectedRecipe) { recipe in
                RecipeDetailView(recipe: recipe)
            }
            .sheet(isPresented: $showPremium) {
                PremiumView()
            }
        }
    }
    
    // MARK: - Ritucharya Banner

    private var rituchariyaBanner: some View {
        let ritu = Ritu.today
        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(alignment: .top, spacing: AppSpacing.md) {
                Text(ritu.icon)
                    .font(.system(size: 34))
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(ritu.rawValue) · \(ritu.englishName)")
                        .font(.serifHeading(AppFontSize.lg))
                        .foregroundStyle(AppColors.textPrimary)
                    Text(ritu.dateRange)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Text(ritu.dosha)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(ritu.accentColor)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 90)
            }

            Text(ritu.fastingGuidance)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(3)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppSpacing.xs) {
                    Text("Favor:")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppColors.textTertiary)
                    ForEach(ritu.foodsToFavor, id: \.self) { food in
                        Text(food)
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textSecondary)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(ritu.accentColor.opacity(0.15)))
                    }
                }
            }

            Button {
                withAnimation { selectedCategory = "Seasonal" }
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: AppFontSize.xs))
                    Text("See \(ritu.rawValue) Seasonal Recipes")
                        .font(.system(size: AppFontSize.xs, weight: .semibold))
                }
                .foregroundStyle(ritu.accentColor)
            }
        }
        .padding(AppSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(ritu.accentColor.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .strokeBorder(ritu.accentColor.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Category Filter
    private var categoryFilter: some View {
        HStack(spacing: AppSpacing.sm) {
            ForEach(categories, id: \.self) { category in
                Button(action: {
                    withAnimation { selectedCategory = category }
                }) {
                    Text(category)
                        .font(.system(size: AppFontSize.sm, weight: selectedCategory == category ? .semibold : .regular))
                        .foregroundStyle(selectedCategory == category ? AppColors.background : AppColors.textSecondary)
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.sm)
                        .glassEffect(
                            selectedCategory == category ? .regular.tint(.yellow) : .regular,
                            in: .capsule
                        )
                }
            }
            Spacer()
        }
    }
    
    // MARK: - Recipe Card
    private func recipeCard(_ recipe: Recipe, isLocked: Bool) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            // Category badge
            HStack {
                Spacer()
                Text(recipe.category.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                    .tracking(1)
            }
            
            // Recipe icon
            Text(recipe.icon)
                .font(.system(size: 44))
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.sm)
            
            // Name
            Text(recipe.name)
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            Text(recipe.hindiName)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.gold)
            
            // Description
            Text(recipe.description)
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(2)
            
            // Meta info
            HStack(spacing: AppSpacing.lg) {
                metaItem(icon: "clock", text: recipe.cookingTime)
                metaItem(icon: "flame", text: "\(recipe.calories) kcal")
                metaItem(icon: "person.2", text: "\(recipe.servings) servings")
            }
            
            // Tags
            HStack(spacing: AppSpacing.sm) {
                ForEach(recipe.tags, id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(AppColors.textSecondary)
                        .padding(.horizontal, AppSpacing.sm)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(AppColors.surfaceHighlight)
                        )
                }
            }
            
            // Lock overlay
            if isLocked {
                HStack {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(AppColors.gold)
                    Text("Unlock with Vrata Pro")
                        .font(.system(size: AppFontSize.xs, weight: .medium))
                        .foregroundStyle(AppColors.gold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.sm)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
        .opacity(isLocked ? 0.6 : 1.0)
    }
    
    private func metaItem(icon: String, text: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
            Text(text)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
        }
    }
}

// MARK: - Recipe Detail View
struct RecipeDetailView: View {
    let recipe: Recipe
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    // Header
                    VStack(spacing: AppSpacing.md) {
                        Text(recipe.icon)
                            .font(.system(size: 60))
                        
                        Text(recipe.name)
                            .font(.serifHeading(AppFontSize.xxl))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text(recipe.hindiName)
                            .font(.system(size: AppFontSize.lg))
                            .foregroundStyle(AppColors.gold)
                        
                        Text(recipe.description)
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    
                    // Meta
                    HStack(spacing: 0) {
                        detailMeta(icon: "clock", value: recipe.cookingTime, label: "Time")
                        detailMeta(icon: "flame", value: "\(recipe.calories)", label: "Calories")
                        detailMeta(icon: "person.2", value: "\(recipe.servings)", label: "Servings")
                        detailMeta(icon: "chart.bar", value: recipe.difficulty, label: "Level")
                    }
                    .padding(AppSpacing.lg)
                    .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
                    
                    // Ingredients
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Ingredients")
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        ForEach(recipe.ingredients, id: \.self) { ingredient in
                            HStack(alignment: .top, spacing: AppSpacing.md) {
                                Image(systemName: "circle.fill")
                                    .font(.system(size: 5))
                                    .foregroundStyle(AppColors.gold)
                                    .padding(.top, 7)
                                
                                Text(ingredient)
                                    .font(.system(size: AppFontSize.sm))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                    }
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Instructions")
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: AppSpacing.md) {
                                Text("\(index + 1)")
                                    .font(.system(size: AppFontSize.sm, weight: .bold))
                                    .foregroundStyle(AppColors.gold)
                                    .frame(width: 24)
                                
                                Text(step)
                                    .font(.system(size: AppFontSize.sm))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                    }
                }
                .padding(AppSpacing.xl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                }
            }
        }
    }
    
    private func detailMeta(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(AppColors.gold)
                .font(.system(size: AppFontSize.sm))
            Text(value)
                .font(.system(size: AppFontSize.sm, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    RecipesView()
        .environment(AppState())
}
