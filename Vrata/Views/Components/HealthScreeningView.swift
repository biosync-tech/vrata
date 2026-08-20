import SwiftUI

struct HealthScreeningView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    
    @State private var conditions: Set<HealthCondition> = []
    @State private var isPregnantOrNursing = false
    @State private var ageGroup: AgeGroup = .adult
    @State private var takingMedication = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xxl) {
                    // Header
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        Image(systemName: "heart.text.clipboard")
                            .font(.system(size: AppFontSize.xxxl))
                            .foregroundStyle(AppColors.gold)
                        
                        Text("Health Profile")
                            .font(.serifHeading(AppFontSize.xxxl))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text("Help us personalize safety guidance for your fasts. This information stays on your device.")
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                    }
                    
                    // Age Group
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Age Group")
                            .font(.system(size: AppFontSize.base, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        ForEach(AgeGroup.allCases) { group in
                            Button(action: { ageGroup = group }) {
                                HStack {
                                    Text(group.rawValue)
                                        .font(.system(size: AppFontSize.base))
                                        .foregroundStyle(AppColors.textPrimary)
                                    Spacer()
                                    if ageGroup == group {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(AppColors.gold)
                                    } else {
                                        Image(systemName: "circle")
                                            .foregroundStyle(AppColors.textTertiary)
                                    }
                                }
                                .padding(AppSpacing.md)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.lg)
                                        .stroke(AppColors.surfaceBorder, lineWidth: 1)
                                )
                        )
                    }
                    
                    // Health Conditions
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Text("Health Conditions")
                            .font(.system(size: AppFontSize.base, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text("Select any that apply")
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                        
                        ForEach(HealthCondition.allCases) { condition in
                            Button(action: {
                                if conditions.contains(condition) {
                                    conditions.remove(condition)
                                } else {
                                    conditions.insert(condition)
                                }
                            }) {
                                HStack(spacing: AppSpacing.md) {
                                    ZStack {
                                        Circle()
                                            .fill(conditions.contains(condition) ? AppColors.gold.opacity(0.15) : AppColors.surfaceHighlight)
                                            .frame(width: 36, height: 36)
                                        Image(systemName: condition.icon)
                                            .font(.system(size: AppFontSize.sm))
                                            .foregroundStyle(conditions.contains(condition) ? AppColors.gold : AppColors.textTertiary)
                                    }
                                    
                                    Text(condition.rawValue)
                                        .font(.system(size: AppFontSize.base))
                                        .foregroundStyle(AppColors.textPrimary)
                                    
                                    Spacer()
                                    
                                    if conditions.contains(condition) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(AppColors.gold)
                                    }
                                }
                                .padding(AppSpacing.md)
                            }
                        }
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.lg)
                                        .stroke(AppColors.surfaceBorder, lineWidth: 1)
                                )
                        )
                    }
                    
                    // Pregnancy / Nursing
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        Toggle(isOn: $isPregnantOrNursing) {
                            HStack(spacing: AppSpacing.md) {
                                Image(systemName: "figure.and.child.holdinghands")
                                    .foregroundStyle(AppColors.purnima)
                                Text("Pregnant or Nursing")
                                    .font(.system(size: AppFontSize.base))
                                    .foregroundStyle(AppColors.textPrimary)
                            }
                        }
                        .tint(AppColors.gold)
                        .padding(AppSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.lg)
                                        .stroke(AppColors.surfaceBorder, lineWidth: 1)
                                )
                        )
                        
                        Toggle(isOn: $takingMedication) {
                            HStack(spacing: AppSpacing.md) {
                                Image(systemName: "pills.fill")
                                    .foregroundStyle(AppColors.ekadashi)
                                Text("Taking Medication")
                                    .font(.system(size: AppFontSize.base))
                                    .foregroundStyle(AppColors.textPrimary)
                            }
                        }
                        .tint(AppColors.gold)
                        .padding(AppSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.lg)
                                        .stroke(AppColors.surfaceBorder, lineWidth: 1)
                                )
                        )
                    }
                    
                    // Disclaimer
                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                        Image(systemName: "info.circle")
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textTertiary)
                        Text("This is not medical advice. Always consult your healthcare provider before fasting, especially with existing health conditions.")
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .padding(AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.surfaceHighlight)
                    )
                    
                    // Save Button
                    Button(action: saveProfile) {
                        Text("Save Health Profile")
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                            .foregroundStyle(AppColors.background)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppSpacing.lg)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.lg)
                                    .fill(AppColors.gold)
                            )
                    }
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") {
                        // Mark as completed with default (safe) profile
                        var profile = HealthProfile()
                        profile.hasCompletedScreening = true
                        appState.healthProfile = profile
                        profile.save()
                        dismiss()
                    }
                    .foregroundStyle(AppColors.textTertiary)
                }
            }
            .onAppear {
                // Pre-fill if editing
                let profile = appState.healthProfile
                conditions = profile.conditions
                isPregnantOrNursing = profile.isPregnantOrNursing
                ageGroup = profile.ageGroup
                takingMedication = profile.takingMedication
            }
        }
    }
    
    private func saveProfile() {
        var profile = HealthProfile()
        profile.hasCompletedScreening = true
        profile.conditions = conditions
        profile.isPregnantOrNursing = isPregnantOrNursing
        profile.ageGroup = ageGroup
        profile.takingMedication = takingMedication
        
        appState.healthProfile = profile
        profile.save()
        
        HapticFeedback.notification(.success)
        dismiss()
    }
}

#Preview {
    HealthScreeningView()
        .environment(AppState())
}
