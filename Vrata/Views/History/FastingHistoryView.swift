import SwiftUI
import SwiftData

struct FastingHistoryView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss
    @State private var records: [FastingRecord] = []
    @State private var showAnalytics = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Summary strip
                    summaryStrip
                    
                    // Analytics CTA
                    if appState.isPremium {
                        Button(action: { showAnalytics = true }) {
                            HStack {
                                Image(systemName: "chart.xyaxis.line")
                                    .foregroundStyle(AppColors.gold)
                                Text("View Analytics")
                                    .font(.system(size: AppFontSize.base, weight: .semibold))
                                    .foregroundStyle(AppColors.gold)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(AppColors.textTertiary)
                            }
                            .padding(AppSpacing.lg)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.lg)
                                    .fill(AppColors.gold.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AppRadius.lg)
                                            .stroke(AppColors.gold.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        }
                    }
                    
                    // Calendar heatmap
                    calendarHeatmap
                    
                    // Recent fasts list
                    if records.isEmpty {
                        emptyState
                    } else {
                        fastingList
                    }
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Fasting History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppColors.gold)
                }
            }
            .sheet(isPresented: $showAnalytics) {
                AnalyticsView()
            }
            .onAppear {
                records = appState.fetchFastingRecords()
            }
        }
    }
    
    // MARK: - Summary Strip
    private var summaryStrip: some View {
        HStack(spacing: AppSpacing.md) {
            summaryCard(value: "\(records.count)", label: "Total Fasts", color: AppColors.gold)
            summaryCard(value: totalHoursFormatted, label: "Total Hours", color: AppColors.ekadashi)
            summaryCard(value: "\(totalWaterGlasses)", label: "Water Glasses", color: .blue)
        }
    }
    
    private var totalHoursFormatted: String {
        let totalSeconds = records.reduce(0) { $0 + $1.durationSeconds }
        let hours = totalSeconds / 3600
        return "\(hours)"
    }
    
    private var totalWaterGlasses: Int {
        records.reduce(0) { $0 + $1.waterGlasses }
    }
    
    private func summaryCard(value: String, label: String, color: Color) -> some View {
        VStack(spacing: AppSpacing.sm) {
            Text(value)
                .font(.system(size: AppFontSize.xxl, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }
    
    // MARK: - Calendar Heatmap (last 30 days)
    private var calendarHeatmap: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Last 30 Days")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let fastDays = Set(records.map { calendar.startOfDay(for: $0.startDate) })
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(0..<30, id: \.self) { dayOffset in
                    let date = calendar.date(byAdding: .day, value: -(29 - dayOffset), to: today)!
                    let dayStart = calendar.startOfDay(for: date)
                    let hasFast = fastDays.contains(dayStart)
                    let dayNumber = calendar.component(.day, from: date)
                    
                    ZStack {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(hasFast ? AppColors.gold.opacity(0.6) : AppColors.surfaceHighlight)
                            .frame(height: 32)
                        
                        Text("\(dayNumber)")
                            .font(.system(size: 10, weight: hasFast ? .bold : .regular))
                            .foregroundStyle(hasFast ? AppColors.textPrimary : AppColors.textTertiary)
                    }
                }
            }
        }
    }
    
    // MARK: - Recent Fasts
    private var fastingList: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Recent Fasts")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
            
            ForEach(records.prefix(20), id: \.id) { record in
                fastingRow(record)
            }
        }
    }
    
    private func fastingRow(_ record: FastingRecord) -> some View {
        let fastType = FastingType.allTypes.first(where: { $0.id == record.fastingType })
        let color = fastType?.color ?? AppColors.gold
        
        return HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: fastType?.icon ?? "moon.fill")
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                Text(appState.displayMode.fastingTypeName(fastType?.name ?? record.fastingType))
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                
                HStack(spacing: AppSpacing.sm) {
                    Text(formatDuration(record.durationSeconds))
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                    
                    if record.waterGlasses > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "drop.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(.blue)
                            Text("\(record.waterGlasses)")
                                .font(.system(size: AppFontSize.xs))
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                    
                    if record.wasSacredDay {
                        Image(systemName: "sparkle")
                            .font(.system(size: 8))
                            .foregroundStyle(AppColors.gold)
                    }
                }
                
                Text(record.startDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("+\(record.pointsEarned)")
                    .font(.system(size: AppFontSize.sm, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                Text("pts")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }
        }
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
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "moon.haze")
                .font(.system(size: AppFontSize.mega))
                .foregroundStyle(AppColors.textTertiary)
            Text("No fasts yet")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textSecondary)
            Text("Complete your first fast and it will appear here.")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, AppSpacing.huge)
    }
    
    private func formatDuration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        return "\(hours)h \(minutes)m"
    }
}

#Preview {
    FastingHistoryView()
        .environment(AppState())
}
