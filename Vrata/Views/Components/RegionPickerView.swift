import SwiftUI

struct RegionPickerView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.xl) {
                    Text("Festivals in the Hindu calendar vary by region. Select your cultural region to see the most relevant festivals and their local names.")
                        .font(.system(size: AppFontSize.sm))
                        .foregroundStyle(AppColors.textSecondary)
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.top, AppSpacing.md)

                    VStack(spacing: AppSpacing.sm) {
                        ForEach(HinduRegion.allCases) { region in
                            regionRow(region)
                        }
                    }
                    .padding(.horizontal, AppSpacing.lg)
                }
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Festival Region")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                }
            }
        }
    }

    private func regionRow(_ region: HinduRegion) -> some View {
        let isSelected = appState.selectedRegion == region

        return Button {
            appState.selectedRegion = region
            // Recalculate panchang with new region
            Task {
                await appState.loadPanchangData()
            }
            dismiss()
        } label: {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? AppColors.gold : AppColors.textTertiary)
                    .font(.system(size: AppFontSize.xl))

                VStack(alignment: .leading, spacing: 2) {
                    Text(region.displayName)
                        .font(.system(size: AppFontSize.base, weight: isSelected ? .bold : .regular))
                        .foregroundStyle(isSelected ? AppColors.gold : AppColors.textPrimary)

                    Text(regionDescription(region))
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(2)
                }

                Spacer()
            }
            .padding(AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(isSelected ? AppColors.gold.opacity(0.08) : AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(isSelected ? AppColors.gold.opacity(0.3) : AppColors.surfaceBorder, lineWidth: 1)
                    )
            )
        }
    }

    private func regionDescription(_ region: HinduRegion) -> String {
        switch region {
        case .panIndia:
            return "Show all festivals from every region. Best if you follow multiple traditions."
        case .northIndia:
            return "UP, Rajasthan, MP, Bihar, Delhi, Haryana, Punjab. Karva Chauth, Chhath, Govardhan Puja."
        case .maharashtraGujarat:
            return "Gudi Padwa as New Year. Grand Ganeshotsav. Ashadhi Ekadashi Pandharpur pilgrimage."
        case .southIndia:
            return "Karnataka, Andhra, Telangana. Ugadi as New Year. Vaikuntha Ekadashi highly celebrated."
        case .tamilNadu:
            return "Puthandu (Tamil New Year). Thai Pongal. Karthigai Deepam. Aadi Perukku."
        case .kerala:
            return "Vishu (solar new year). Thiruvonam. Distinct festival calendar."
        case .bengalEast:
            return "Durga Puja paramount. Kali Puja on Diwali. Pohela Boishakh. Jagaddhatri Puja."
        }
    }
}

#Preview {
    RegionPickerView()
        .environment(AppState())
}
