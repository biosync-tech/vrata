import SwiftUI

struct AnalyticsView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var records: [FastingRecord] = []
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Trends
                    trendSection
                    
                    // Fasting type distribution
                    typeDistribution
                    
                    // HealthKit correlations (if authorized)
                    if appState.healthKitService.isAuthorized {
                        healthCorrelationsSection
                    } else if appState.healthKitService.isAvailable {
                        healthKitCTA
                    }
                    
                    // Weekly pattern
                    weeklyPattern
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Analytics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                }
            }
            .onAppear {
                records = appState.fetchFastingRecords()
            }
        }
    }
    
    // MARK: - Trends
    private var trendSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Trends")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            HStack(spacing: AppSpacing.md) {
                trendCard(
                    title: "Avg Duration",
                    value: averageDuration,
                    icon: "clock",
                    color: AppColors.ekadashi
                )
                trendCard(
                    title: "Avg Hydration",
                    value: averageHydration,
                    icon: "drop.fill",
                    color: .blue
                )
            }
            
            HStack(spacing: AppSpacing.md) {
                trendCard(
                    title: "This Month",
                    value: "\(thisMonthCount) fasts",
                    icon: "calendar",
                    color: AppColors.gold
                )
                trendCard(
                    title: "Sacred Day %",
                    value: sacredDayPercentage,
                    icon: "sparkle",
                    color: AppColors.purnima
                )
            }
        }
    }
    
    private func trendCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textSecondary)
            }
            Text(value)
                .font(.system(size: AppFontSize.lg, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }
    
    // MARK: - Type Distribution
    private var typeDistribution: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Fasting Types")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            let grouped = Dictionary(grouping: records, by: \.fastingType)
            let sorted = grouped.sorted { $0.value.count > $1.value.count }
            
            ForEach(sorted, id: \.key) { typeId, typeRecords in
                let fastType = FastingType.allTypes.first(where: { $0.id == typeId })
                let color = fastType?.color ?? AppColors.gold
                let percentage = records.isEmpty ? 0.0 : Double(typeRecords.count) / Double(records.count)
                
                HStack(spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(color.opacity(0.15))
                            .frame(width: 32, height: 32)
                        Image(systemName: fastType?.icon ?? "moon.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(color)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(fastType?.name ?? typeId)
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(AppColors.surfaceHighlight)
                                    .frame(height: 6)
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(color)
                                    .frame(width: max(6, geo.size.width * percentage), height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                    
                    Text("\(typeRecords.count)")
                        .font(.system(size: AppFontSize.base, weight: .bold))
                        .foregroundStyle(color)
                }
            }
        }
    }
    
    // MARK: - HealthKit Correlations
    private var healthCorrelationsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Health Insights")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            let hk = appState.healthKitService
            
            if let fastHR = hk.avgHRFasting, let nonFastHR = hk.avgHRNonFasting {
                correlationRow(
                    label: "Resting Heart Rate",
                    fastingValue: String(format: "%.0f bpm", fastHR),
                    nonFastingValue: String(format: "%.0f bpm", nonFastHR),
                    isBetter: fastHR < nonFastHR
                )
            }
            
            if let fastHRV = hk.avgHRVFasting, let nonFastHRV = hk.avgHRVNonFasting {
                correlationRow(
                    label: "Heart Rate Variability",
                    fastingValue: String(format: "%.0f ms", fastHRV),
                    nonFastingValue: String(format: "%.0f ms", nonFastHRV),
                    isBetter: fastHRV > nonFastHRV
                )
            }
            
            if hk.avgHRFasting == nil && hk.avgHRVFasting == nil {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(AppColors.textTertiary)
                    Text("Complete a few more fasts to see health correlations.")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .padding(AppSpacing.md)
            }
        }
    }
    
    private func correlationRow(label: String, fastingValue: String, nonFastingValue: String, isBetter: Bool) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.sm) {
            Text(label)
                .font(.system(size: AppFontSize.sm, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)
            
            HStack {
                VStack(spacing: 2) {
                    Text("Fasting Days")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.textTertiary)
                    Text(fastingValue)
                        .font(.system(size: AppFontSize.base, weight: .bold))
                        .foregroundStyle(isBetter ? AppColors.success : AppColors.textPrimary)
                }
                .frame(maxWidth: .infinity)
                
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
                
                VStack(spacing: 2) {
                    Text("Non-Fasting")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.textTertiary)
                    Text(nonFastingValue)
                        .font(.system(size: AppFontSize.base, weight: .bold))
                        .foregroundStyle(!isBetter ? AppColors.success : AppColors.textPrimary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }
    
    // MARK: - HealthKit CTA
    private var healthKitCTA: some View {
        Button(action: {
            Task {
                await appState.healthKitService.requestAuthorization()
            }
        }) {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: "heart.fill")
                    .foregroundStyle(.red)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Connect Health")
                        .font(.system(size: AppFontSize.base, weight: .semibold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("See how fasting affects your biometrics")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(AppSpacing.lg)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(AppColors.surfaceBorder, lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Weekly Pattern
    private var weeklyPattern: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Weekly Pattern")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            let weekdays = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
            let counts = weekdayCounts()
            let maxCount = counts.max() ?? 1
            
            HStack(alignment: .bottom, spacing: AppSpacing.sm) {
                ForEach(0..<7, id: \.self) { day in
                    VStack(spacing: 4) {
                        Text("\(counts[day])")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(counts[day] > 0 ? AppColors.gold : AppColors.textTertiary)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(counts[day] > 0 ? AppColors.gold.opacity(0.6) : AppColors.surfaceHighlight)
                            .frame(height: max(8, CGFloat(counts[day]) / CGFloat(maxCount) * 80))
                        
                        Text(weekdays[day])
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 120)
        }
    }
    
    // MARK: - Computed
    
    private var averageDuration: String {
        guard !records.isEmpty else { return "0h" }
        let avg = records.reduce(0) { $0 + $1.durationSeconds } / records.count
        return "\(avg / 3600)h \((avg % 3600) / 60)m"
    }
    
    private var averageHydration: String {
        guard !records.isEmpty else { return "0" }
        let avg = records.reduce(0) { $0 + $1.waterGlasses } / records.count
        return "\(avg) glasses"
    }
    
    private var thisMonthCount: Int {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        return records.filter { $0.startDate >= startOfMonth }.count
    }
    
    private var sacredDayPercentage: String {
        guard !records.isEmpty else { return "0%" }
        let sacred = records.filter(\.wasSacredDay).count
        return "\(Int(Double(sacred) / Double(records.count) * 100))%"
    }
    
    private func weekdayCounts() -> [Int] {
        var counts = Array(repeating: 0, count: 7)
        let calendar = Calendar.current
        for record in records {
            let weekday = calendar.component(.weekday, from: record.startDate) - 1 // 0=Sun
            counts[weekday] += 1
        }
        return counts
    }
}

#Preview {
    AnalyticsView()
        .environment(AppState())
}
