import SwiftUI

struct HealthInsightsView: View {
    @Environment(AppState.self) private var appState
    @State private var isLoading = true
    @State private var hasAuthorized = false
    @State private var fastingDateSet: Set<Date> = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    headerSection

                    if !appState.healthKitService.isAvailable {
                        unavailableCard
                    } else if !hasAuthorized {
                        authorizationCard
                    } else if isLoading {
                        loadingView
                    } else {
                        biometricsSection
                        longTermTrendsSection
                        lunarChartSection
                        moonSleepSection
                        fastRecoverySection
                        correlationsSection
                        disclaimerSection
                    }
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            if appState.healthKitService.isAuthorized {
                hasAuthorized = true
                await loadData()
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Body Insights")
                .font(.serifHeading(AppFontSize.xxxl))
                .foregroundStyle(AppColors.textPrimary)
            Text("How the lunar cycle and fasting shape your body")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, AppSpacing.md)
    }

    // MARK: - Not Available

    private var unavailableCard: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "heart.slash")
                .font(.system(size: AppFontSize.huge))
                .foregroundStyle(AppColors.textTertiary)
            Text("HealthKit is not available on this device.")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
    }

    // MARK: - Authorization

    private var authorizationCard: some View {
        VStack(spacing: AppSpacing.lg) {
            Image(systemName: "heart.text.clipboard")
                .font(.system(size: AppFontSize.huge))
                .foregroundStyle(AppColors.success)

            Text("Connect Apple Health")
                .font(.system(size: AppFontSize.lg, weight: .semibold))
                .foregroundStyle(AppColors.textPrimary)

            Text("See how the lunar cycle and your fasts affect resting heart rate, HRV, and sleep — your body as the ultimate panchang.")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                Task {
                    let granted = await appState.healthKitService.requestAuthorization()
                    hasAuthorized = granted
                    if granted { await loadData() }
                }
            } label: {
                Text("Allow Access")
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(AppColors.gold)
                    )
            }
        }
        .padding(AppSpacing.xxl)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: AppSpacing.lg) {
            ProgressView()
                .tint(AppColors.gold)
            Text("Analyzing your health data...")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
    }

    // MARK: - Today's Biometrics

    private var biometricsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("Today's Snapshot", icon: "waveform.path.ecg.rectangle")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: AppSpacing.md) {
                biometricCard(
                    icon: "heart.fill",
                    color: AppColors.error,
                    label: "Resting HR",
                    value: appState.healthKitService.restingHeartRate.map { "\(Int($0))" } ?? "--",
                    unit: "bpm"
                )
                biometricCard(
                    icon: "waveform.path.ecg",
                    color: AppColors.ekadashi,
                    label: "HRV",
                    value: appState.healthKitService.heartRateVariability.map { "\(Int($0))" } ?? "--",
                    unit: "ms"
                )
                biometricCard(
                    icon: "scalemass",
                    color: AppColors.success,
                    label: "Weight",
                    value: appState.healthKitService.latestWeight.map { String(format: "%.1f", $0) } ?? "--",
                    unit: "kg"
                )
                biometricCard(
                    icon: "lungs.fill",
                    color: .blue,
                    label: "SpO₂",
                    value: appState.healthKitService.bloodOxygen.map { String(format: "%.0f%%", $0 * 100) } ?? "--",
                    unit: ""
                )
                biometricCard(
                    icon: "wind",
                    color: .cyan,
                    label: "Resp. Rate",
                    value: appState.healthKitService.respiratoryRate.map { "\(Int($0))" } ?? "--",
                    unit: "/min"
                )
                biometricCard(
                    icon: "flame.fill",
                    color: AppColors.warning,
                    label: "Active kcal",
                    value: appState.healthKitService.activeEnergyToday.map { "\(Int($0))" } ?? "--",
                    unit: "kcal"
                )
            }
        }
    }

    private func biometricCard(icon: String, color: Color, label: String, value: String, unit: String) -> some View {
        VStack(spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.lg))
                .foregroundStyle(color)
            Text(value)
                .font(.system(size: AppFontSize.xxl, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            Text(unit)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
            Text(label)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - 90-Day Trend Slopes

    private var longTermTrendsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("90-Day Trends", icon: "chart.line.uptrend.xyaxis")

            Text("Is your body getting stronger from consistent fasting?")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)

            HStack(spacing: AppSpacing.md) {
                trendCard(
                    label: "HRV Trend",
                    slope: appState.healthKitService.hrvTrendSlope,
                    unit: "ms/day",
                    higherIsBetter: true,
                    icon: "waveform.path.ecg",
                    color: AppColors.ekadashi
                )
                trendCard(
                    label: "Resting HR",
                    slope: appState.healthKitService.rhrTrendSlope,
                    unit: "bpm/day",
                    higherIsBetter: false,
                    icon: "heart.fill",
                    color: AppColors.error
                )
            }

            Text("Rising HRV + falling RHR over 90 days = growing cardiac resilience — the physiological mark of consistent sacred fasting.")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
                .italic()
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func trendCard(label: String, slope: Double?, unit: String, higherIsBetter: Bool, icon: String, color: Color) -> some View {
        let isImproving: Bool
        let isDecining: Bool
        let directionLabel: String
        let arrow: String

        if let s = slope {
            isImproving = higherIsBetter ? s > 0.02 : s < -0.02
            isDecining  = higherIsBetter ? s < -0.02 : s > 0.02
            if isImproving       { directionLabel = "Improving"; arrow = "arrow.up.right" }
            else if isDecining   { directionLabel = "Declining"; arrow = "arrow.down.right" }
            else                 { directionLabel = "Stable";    arrow = "arrow.right" }
        } else {
            isImproving = false; isDecining = false
            directionLabel = "No data"; arrow = "minus"
        }

        let trendColor: Color = isImproving ? AppColors.success : (isDecining ? AppColors.warning : AppColors.textTertiary)

        return VStack(spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.base))
                .foregroundStyle(color)
            HStack(spacing: 4) {
                Image(systemName: arrow)
                    .font(.system(size: AppFontSize.xs))
                Text(directionLabel)
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
            }
            .foregroundStyle(trendColor)
            if let s = slope {
                Text(String(format: "%+.3f %@", s, unit))
                    .font(.system(size: 9))
                    .foregroundStyle(AppColors.textTertiary)
            }
            Text(label)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.md))
    }

    // MARK: - Lunar Biorhythm Chart

    private var lunarChartSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("Lunar Biorhythm", icon: "moonphase.waxing.crescent")

            Text("Gold tint = Shukla Paksha (anabolic) · Dark = Krishna Paksha (catabolic) · Dots = fast days")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)

            LunarBiorhythmChartView(
                hrvData: appState.healthKitService.hrvTrend,
                rhrData: appState.healthKitService.rhrTrend,
                fastingDates: fastingDateSet,
                todayTithi: appState.tithiData.tithiNumber
            )

            Text("Ashtanga Hridayam 3.11 — Shukla Paksha: bṛṃhaṇa (anabolic). Krishna Paksha: laṅghana (catabolic).")
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
                .italic()
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - Moon & Sleep

    private var moonSleepSection: some View {
        let hk = appState.healthKitService
        return VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("Moon & Sleep", icon: "moon.zzz.fill")

            Text("Average sleep on Purnima and Amavasya nights vs your 30-night baseline")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)

            if let special = hk.avgSleepSpecialNights, let regular = hk.avgSleepRegularNights {
                HStack(spacing: AppSpacing.xxl) {
                    sleepStatView(
                        label: "Purnima · Amavasya",
                        hours: special,
                        icon: "moon.fill",
                        color: AppColors.gold
                    )

                    Divider()
                        .frame(height: 44)
                        .background(AppColors.surfaceBorder)

                    sleepStatView(
                        label: "All Other Nights",
                        hours: regular,
                        icon: "moon.stars",
                        color: AppColors.textTertiary
                    )

                    let diff = regular - special
                    if abs(diff) > 0.15 {
                        VStack(spacing: 4) {
                            Image(systemName: diff > 0 ? "arrow.down.circle.fill" : "checkmark.circle.fill")
                                .font(.system(size: AppFontSize.xl))
                                .foregroundStyle(diff > 0 ? AppColors.warning : AppColors.success)
                            Text(diff > 0
                                 ? String(format: "%.1fh less", diff)
                                 : String(format: "%.1fh more", abs(diff)))
                                .font(.system(size: AppFontSize.xs, weight: .semibold))
                                .foregroundStyle(diff > 0 ? AppColors.warning : AppColors.success)
                            Text("on sacred nights")
                                .font(.system(size: 9))
                                .foregroundStyle(AppColors.textTertiary)
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                Text("Charaka Samhita, Nidanasthana 7.15 — Full Moon heightens Pitta and Vata, disturbing the mind and sleep.")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
                    .italic()
            } else {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "moon.zzz")
                        .foregroundStyle(AppColors.textTertiary)
                    Text("No sleep data found. Enable sleep tracking on Apple Watch.")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.md)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func sleepStatView(label: String, hours: Double, icon: String, color: Color) -> some View {
        VStack(spacing: AppSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.base))
                .foregroundStyle(color)
            Text(String(format: "%.1fh", hours))
                .font(.system(size: AppFontSize.xxl, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Fast Recovery

    private var fastRecoverySection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("Fast Recovery", icon: "arrow.up.heart.fill")

            Text("Your HRV the day after each completed fast vs your 30-day average")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)

            let scores = appState.healthKitService.fastRecoveryScores
            let baseline = appState.healthKitService.avgHRVNonFasting

            if scores.isEmpty {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(AppColors.textTertiary)
                    Text("Complete a fast to see your recovery data here.")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppSpacing.md)
            } else {
                VStack(spacing: AppSpacing.sm) {
                    ForEach(scores.reversed()) { score in
                        recoveryRow(score: score, baseline: baseline)
                    }
                }
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func recoveryRow(score: FastRecoveryScore, baseline: Double?) -> some View {
        let fastName = FastingType.allTypes.first(where: { $0.id == score.typeId })?.name ?? score.typeId
        let liftPct: Double? = baseline.map { b in
            guard b > 0 else { return 0 }
            return ((score.nextDayHRV - b) / b) * 100
        }
        let isPositive = (liftPct ?? 0) >= 0

        return HStack(spacing: AppSpacing.md) {
            VStack(alignment: .leading, spacing: 2) {
                Text(fastName)
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text(score.fastDate, format: .dateTime.month(.abbreviated).day().year())
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(score.nextDayHRV)) ms")
                    .font(.system(size: AppFontSize.base, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
                if let pct = liftPct {
                    HStack(spacing: 2) {
                        Image(systemName: isPositive ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 9))
                        Text(String(format: "%.0f%%", abs(pct)))
                            .font(.system(size: AppFontSize.xs, weight: .semibold))
                    }
                    .foregroundStyle(isPositive ? AppColors.success : AppColors.warning)
                } else {
                    Text("next-day HRV")
                        .font(.system(size: 9))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.surfaceHighlight)
        )
    }

    // MARK: - Fasting vs Regular (existing)

    private var correlationsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            sectionHeader("Fasting vs Regular Days", icon: "chart.bar.xaxis")

            Text("30-day average comparison")
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)

            let hk = appState.healthKitService

            if hk.avgHRFasting == nil && hk.avgHRNonFasting == nil &&
               hk.avgHRVFasting == nil && hk.avgHRVNonFasting == nil {
                noDataCard
            } else {
                comparisonRow(
                    label: "Resting Heart Rate",
                    icon: "heart.fill",
                    fastingValue: hk.avgHRFasting,
                    regularValue: hk.avgHRNonFasting,
                    unit: "bpm",
                    lowerIsBetter: true
                )
                comparisonRow(
                    label: "Heart Rate Variability",
                    icon: "waveform.path.ecg",
                    fastingValue: hk.avgHRVFasting,
                    regularValue: hk.avgHRVNonFasting,
                    unit: "ms",
                    lowerIsBetter: false
                )
            }
        }
    }

    private var noDataCard: some View {
        VStack(spacing: AppSpacing.md) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: AppFontSize.xxl))
                .foregroundStyle(AppColors.textTertiary)
            Text("Complete a few fasts to see how your body responds on fasting days versus regular days.")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.xxl)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func comparisonRow(label: String, icon: String, fastingValue: Double?, regularValue: Double?, unit: String, lowerIsBetter: Bool) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.sm) {
                Image(systemName: icon)
                    .foregroundStyle(AppColors.gold)
                Text(label)
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
            }

            HStack(spacing: AppSpacing.xxl) {
                comparisonValue(title: "Fasting Days", value: fastingValue, unit: unit)
                comparisonValue(title: "Regular Days", value: regularValue, unit: unit)

                if let fv = fastingValue, let rv = regularValue {
                    let diff = fv - rv
                    let isGood = lowerIsBetter ? diff < 0 : diff > 0
                    VStack(spacing: 2) {
                        Image(systemName: isGood ? "arrow.down.right" : "arrow.up.right")
                            .font(.system(size: AppFontSize.lg))
                            .foregroundStyle(isGood ? AppColors.success : AppColors.warning)
                        Text(String(format: "%.1f", abs(diff)))
                            .font(.system(size: AppFontSize.xs, weight: .semibold))
                            .foregroundStyle(isGood ? AppColors.success : AppColors.warning)
                    }
                }
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func comparisonValue(title: String, value: Double?, unit: String) -> some View {
        VStack(spacing: 2) {
            Text(value.map { String(format: "%.1f", $0) } ?? "--")
                .font(.system(size: AppFontSize.xl, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            Text(unit)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
            Text(title)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textSecondary)
        }
    }

    // MARK: - Disclaimer

    private var disclaimerSection: some View {
        Text("For informational purposes only. Not medical advice. Consult a healthcare professional before making changes to your fasting routine.")
            .font(.system(size: 10))
            .foregroundStyle(AppColors.textTertiary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, AppSpacing.lg)
    }

    // MARK: - Shared helpers

    private func sectionHeader(_ title: String, icon: String) -> some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.base))
                .foregroundStyle(AppColors.gold)
            Text(title)
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)
        }
    }

    // MARK: - Data Loading

    private func loadData() async {
        isLoading = true

        // Today's full biometric snapshot (parallel)
        async let rhr    = appState.healthKitService.fetchRestingHeartRate(for: Date())
        async let hrv    = appState.healthKitService.fetchHRV(for: Date())
        async let weight = appState.healthKitService.fetchWeight()
        async let spo2   = appState.healthKitService.fetchBloodOxygen()
        async let rrate  = appState.healthKitService.fetchRespiratoryRate()
        async let energy = appState.healthKitService.fetchActiveEnergy(for: Date())
        let (rhrVal, hrvVal, weightVal, spo2Val, rrVal, energyVal) = await (rhr, hrv, weight, spo2, rrate, energy)

        await MainActor.run {
            appState.healthKitService.restingHeartRate = rhrVal
            appState.healthKitService.heartRateVariability = hrvVal
            appState.healthKitService.latestWeight = weightVal
            appState.healthKitService.bloodOxygen = spo2Val
            appState.healthKitService.respiratoryRate = rrVal
            appState.healthKitService.activeEnergyToday = energyVal
        }

        // 28-day trends for lunar chart + 90-day slopes in parallel
        async let hrvTrend = appState.healthKitService.fetchHRVTrend(days: 28)
        async let rhrTrend = appState.healthKitService.fetchRHRTrend(days: 28)
        let (hrvTrendData, rhrTrendData) = await (hrvTrend, rhrTrend)

        await MainActor.run {
            appState.healthKitService.hrvTrend = hrvTrendData
            appState.healthKitService.rhrTrend = rhrTrendData
        }

        // 90-day slope analysis (separate fetch so chart stays at 28 days)
        await appState.healthKitService.fetchLongTermTrends()

        // Fasting records — used for correlations, recovery, and chart markers
        let records = appState.fetchFastingRecords()
        let calendar = Calendar.current
        let fastDates = Set(records.map { calendar.startOfDay(for: $0.startDate) })
        await MainActor.run { fastingDateSet = fastDates }

        // Fasting vs non-fasting averages (30-day)
        await appState.healthKitService.computeCorrelations(fastingDates: fastDates)

        // Lunar sleep correlation
        let specialDates = appState.recentLunarSpecialDates()
        await appState.healthKitService.computeLunarSleepCorrelation(specialDates: specialDates)

        // Fast recovery scores
        let recentFasts = records.prefix(5).map { (endDate: $0.endDate, typeId: $0.fastingType) }
        await appState.healthKitService.computeFastRecoveryScores(completedFasts: Array(recentFasts))

        await MainActor.run { isLoading = false }
    }
}

#Preview {
    HealthInsightsView()
        .environment(AppState())
}
