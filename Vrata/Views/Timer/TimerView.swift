import SwiftUI

struct TimerView: View {
    @Environment(AppState.self) private var appState
    @State private var timer: Foundation.Timer? = nil
    @State private var expandedFast: String? = nil
    @State private var showSafetyWarning = false
    @State private var pendingSafetyFast: FastingType? = nil
    @State private var currentSafetyWarning: SafetyWarning? = nil
    @State private var showHealthScreening = false
    @State private var showMetabolicDetail = false
    @State private var showPremium = false
    @State private var showCompletionInsight = false
    @State private var completedFastType: FastingType? = nil
    @State private var completedDuration: Int = 0
    @State private var completedPhase: MetabolicPhase = .fed
    @State private var showAlternatives = false
    @State private var currentMilestone: FastMilestone? = nil
    @State private var showMilestoneToast = false
    @State private var shownMilestoneHours: Set<Double> = []

    /// The recommended fast type for today based on panchang data.
    private var recommendedFast: FastingType? {
        guard appState.tithiData.isFastingDay,
              let typeId = appState.tithiData.fastingType else { return nil }
        return FastingType.allTypes.first { $0.id == typeId }
    }

    /// All fast types except the recommended one.
    private var alternativeFasts: [FastingType] {
        guard let rec = recommendedFast else { return FastingType.allTypes }
        return FastingType.allTypes.filter { $0.id != rec.id }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    if appState.activeFast != nil {
                        activeFastHeader
                        activeFastView
                            .onAppear {
                                if timer == nil { startTimer() }
                            }
                    } else {
                        selectionHeader
                        fastSelectionView
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .alert("Health Advisory", isPresented: $showSafetyWarning) {
                Button("Continue Anyway") {
                    if let fast = pendingSafetyFast {
                        confirmStartFast(fast)
                    }
                }
                Button("Cancel", role: .cancel) {
                    pendingSafetyFast = nil
                }
            } message: {
                if let warning = currentSafetyWarning {
                    Text("\(warning.title)\n\n\(warning.message)")
                }
            }
            .sheet(isPresented: $showHealthScreening) {
                HealthScreeningView()
            }
            .sheet(isPresented: $showCompletionInsight) {
                FastCompletionInsightView(
                    fastType: completedFastType,
                    durationSeconds: completedDuration,
                    metabolicPhase: completedPhase
                )
            }
        }
    }

    // MARK: - Headers

    private var selectionHeader: some View {
        Text("Sacred Fast")
            .font(.serifHeading(AppFontSize.xxxl))
            .foregroundStyle(AppColors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var activeFastHeader: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Sacred Fast")
                .font(.serifHeading(AppFontSize.xxxl))
                .foregroundStyle(AppColors.textPrimary)
            Text(appState.displayMode.fastingTypeName(appState.activeFast?.name ?? ""))
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(appState.activeFast?.color ?? AppColors.gold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Fast Selection

    private var fastSelectionView: some View {
        VStack(spacing: AppSpacing.lg) {
            // Hero recommendation card (when today is a fasting day)
            if let rec = recommendedFast {
                todayRecommendationCard(rec)
            }

            // Alternative fasts — compact rows
            VStack(spacing: 0) {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showAlternatives.toggle()
                    }
                }) {
                    HStack {
                        Text(recommendedFast != nil ? "Other Practices" : "Choose a Practice")
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.textSecondary)
                        Spacer()
                        Image(systemName: showAlternatives || recommendedFast == nil ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .padding(.vertical, AppSpacing.md)
                }
                .buttonStyle(.plain)

                if showAlternatives || recommendedFast == nil {
                    VStack(spacing: AppSpacing.sm) {
                        ForEach(alternativeFasts) { fastType in
                            if expandedFast == fastType.id {
                                expandedFastCard(fastType)
                            } else {
                                compactFastRow(fastType)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Today's Recommendation Card

    private func todayRecommendationCard(_ fastType: FastingType) -> some View {
        let rules = TithiCalculator.dietaryRules(
            forFastingType: fastType.id,
            festivalName: appState.tithiData.festivalName
        )

        return VStack(spacing: 0) {
            // "Today's Practice" label
            HStack(spacing: AppSpacing.sm) {
                Circle()
                    .fill(AppColors.success)
                    .frame(width: 6, height: 6)
                Text("Today's Practice")
                    .font(.system(size: AppFontSize.xs, weight: .semibold))
                    .foregroundStyle(AppColors.success)
                Spacer()
                if let festival = appState.tithiData.festivalName {
                    Text(festival)
                        .font(.system(size: AppFontSize.xs, weight: .medium))
                        .foregroundStyle(AppColors.gold)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.sm)

            // Fast details
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(fastType.color.opacity(0.15))
                        .frame(width: 52, height: 52)
                    Image(systemName: fastType.icon)
                        .font(.system(size: 22))
                        .foregroundStyle(fastType.color)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: AppSpacing.sm) {
                        Text(appState.displayMode.fastingTypeName(fastType.name))
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text(fastType.hindiName)
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(fastType.color)
                    }
                    Text(fastType.description)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                        .lineLimit(2)

                    HStack(spacing: AppSpacing.sm) {
                        Text("\(fastType.durationHours)h")
                            .font(.system(size: AppFontSize.xs, weight: .medium))
                            .foregroundStyle(AppColors.textTertiary)
                        Text("·")
                            .foregroundStyle(AppColors.textTertiary)
                        Text(rules.subtitle)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(fastType.color.opacity(0.8))
                    }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.bottom, AppSpacing.sm)

            // Critical / caution warnings (e.g. Nirjala Ekadashi water prohibition)
            if let critical = rules.warnings.first(where: { $0.level == .critical }) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    Image(systemName: critical.systemImage)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(critical.color)
                        .frame(width: 18)
                    Text(critical.message)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(AppSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.sm)
                        .fill(critical.color.opacity(0.10))
                        .overlay(RoundedRectangle(cornerRadius: AppRadius.sm).stroke(critical.color.opacity(0.30), lineWidth: 1))
                )
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.sm)
            }

            // Begin button
            Button(action: { startFast(fastType) }) {
                Text("Begin Fast")
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(fastType.color)
                    )
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.bottom, AppSpacing.lg)
        }
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - Compact Fast Row

    private func compactFastRow(_ fastType: FastingType) -> some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(fastType.color.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: fastType.icon)
                    .font(.system(size: 14))
                    .foregroundStyle(fastType.color)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(appState.displayMode.fastingTypeName(fastType.name))
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                    .foregroundStyle(AppColors.textPrimary)
                Text("\(fastType.durationHours)h · \(fastType.hindiName)")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer()

            // Info button
            Button(action: {
                withAnimation(.easeInOut(duration: 0.25)) {
                    expandedFast = fastType.id
                }
            }) {
                Image(systemName: "info.circle")
                    .font(.system(size: 16))
                    .foregroundStyle(AppColors.textTertiary)
            }

            // Play button
            Button(action: { startFast(fastType) }) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(fastType.color)
            }
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
    }

    // MARK: - Expanded Fast Card (dietary details)

    private func expandedFastCard(_ fastType: FastingType) -> some View {
        let rules = TithiCalculator.dietaryRules(
            forFastingType: fastType.id,
            festivalName: appState.tithiData.festivalName
        )

        return VStack(spacing: 0) {
            // Header — same as compact but with collapse action
            HStack(spacing: AppSpacing.md) {
                ZStack {
                    Circle()
                        .fill(fastType.color.opacity(0.15))
                        .frame(width: 36, height: 36)
                    Image(systemName: fastType.icon)
                        .font(.system(size: 14))
                        .foregroundStyle(fastType.color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: AppSpacing.sm) {
                        Text(appState.displayMode.fastingTypeName(fastType.name))
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text(fastType.hindiName)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(fastType.color)
                    }
                    Text(fastType.description)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }

                Spacer()

                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        expandedFast = nil
                    }
                }) {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            .padding(AppSpacing.lg)

            Divider()
                .background(AppColors.surfaceBorder)
                .padding(.horizontal, AppSpacing.lg)

            // Dietary details
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                        .foregroundStyle(AppColors.gold)
                        .padding(.top, 2)
                    Text(rules.timing)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }

                // Warnings (Nirjala prohibition, Sankashti moonrise rule, etc.)
                ForEach(rules.warnings) { warning in
                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                        Image(systemName: warning.systemImage)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(warning.color)
                            .frame(width: 16)
                        Text(warning.message)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(AppSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.sm)
                            .fill(warning.color.opacity(0.10))
                            .overlay(RoundedRectangle(cornerRadius: AppRadius.sm).stroke(warning.color.opacity(0.25), lineWidth: 1))
                    )
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.success)
                        Text("Allowed")
                            .font(.system(size: AppFontSize.xs, weight: .semibold))
                            .foregroundStyle(AppColors.success)
                    }
                    Text(rules.allowed.joined(separator: " · "))
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textSecondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.error)
                        Text("Avoid")
                            .font(.system(size: AppFontSize.xs, weight: .semibold))
                            .foregroundStyle(AppColors.error)
                    }
                    Text(rules.prohibited.joined(separator: " · "))
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textSecondary)
                }

                HStack(alignment: .top, spacing: AppSpacing.sm) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 9))
                        .foregroundStyle(AppColors.gold)
                        .padding(.top, 2)
                    Text(rules.scriptureRef)
                        .font(.system(size: 10).italic())
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)

            // Start button
            Button(action: { startFast(fastType) }) {
                Text("Begin Fast")
                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(fastType.color)
                    )
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.bottom, AppSpacing.lg)
        }
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    // MARK: - Active Fast View

    private var activeFastView: some View {
        VStack(spacing: AppSpacing.xxl) {
            // Timer ring
            ZStack {
                ProgressRing(
                    progress: appState.fastProgress,
                    lineWidth: 8,
                    size: 220,
                    gradientColors: [
                        appState.activeFast?.color ?? AppColors.gold,
                        appState.activeFast?.color.opacity(0.6) ?? AppColors.goldLight
                    ]
                )

                VStack(spacing: AppSpacing.sm) {
                    Text(formatTime(appState.fastElapsedSeconds))
                        .font(.system(size: AppFontSize.huge, weight: .bold, design: .monospaced))
                        .foregroundStyle(AppColors.textPrimary)

                    Text("\(Int(appState.fastProgress * 100))% Complete")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            .padding(.vertical, AppSpacing.xl)

            // Metabolic phase
            metabolicPhaseCard

            // Compact hydration row
            hydrationRow

            // Action buttons
            HStack(spacing: AppSpacing.lg) {
                Button(action: stopFast) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("End Fast")
                    }
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.error)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(AppColors.error, lineWidth: 1)
                    )
                }

                if appState.fastProgress >= 1.0 {
                    Button(action: completeFast) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("Complete")
                        }
                        .font(.system(size: AppFontSize.base, weight: .semibold))
                        .foregroundStyle(AppColors.background)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.lg)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.lg)
                                .fill(AppColors.success)
                        )
                    }
                }
            }
        }
        .onAppear {
            // Pre-populate so a restored mid-fast doesn't re-show past milestones
            let currentHours = Double(appState.fastElapsedSeconds) / 3600.0
            for m in FastMilestone.all where m.hours <= currentHours {
                shownMilestoneHours.insert(m.hours)
            }
        }
        .onChange(of: appState.fastElapsedSeconds) { old, new in
            if let milestone = FastMilestone.check(previousSeconds: old, currentSeconds: new),
               !shownMilestoneHours.contains(milestone.hours) {
                shownMilestoneHours.insert(milestone.hours)
                // Award inline milestone SP
                appState.userStats.totalPoints += milestone.spBonus
                appState.saveUserStats()
                HapticFeedback.notification(.success)
                currentMilestone = milestone
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    showMilestoneToast = true
                }
                Task {
                    try? await Task.sleep(for: .seconds(9))
                    withAnimation(.easeOut(duration: 0.3)) { showMilestoneToast = false }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if showMilestoneToast, let milestone = currentMilestone {
                MilestoneToastView(milestone: milestone) {
                    withAnimation(.easeOut(duration: 0.3)) { showMilestoneToast = false }
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .padding(.bottom, AppSpacing.xxl)
                .zIndex(100)
            }
        }
    }

    // MARK: - Compact Hydration Row

    /// True when the active fast is Ekadashi on a Nirjala Ekadashi day — water is prohibited.
    private var isNirjalaFast: Bool {
        appState.activeFast?.id == "ekadashi" && appState.dietaryRules.fastingGuidance == "nirjala"
    }

    private var hydrationRow: some View {
        Group {
            if isNirjalaFast {
                HStack(spacing: AppSpacing.md) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(AppColors.error)
                        .font(.system(size: 16))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Water is prohibited")
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.error)
                        Text("Nirjala Ekadashi — complete abstinence from food and water until Parana on Dwadashi.")
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .fill(AppColors.error.opacity(0.08))
                        .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.error.opacity(0.25), lineWidth: 1))
                )
            } else {
                HStack(spacing: AppSpacing.md) {
                    Image(systemName: "drop.fill")
                        .foregroundStyle(.blue)

                    Text("\(appState.waterGlasses) glasses")
                        .font(.system(size: AppFontSize.sm, weight: .medium))
                        .foregroundStyle(AppColors.textPrimary)

                    Text("·")
                        .foregroundStyle(AppColors.textTertiary)

                    Text("\(appState.waterGlasses * 250)ml")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)

                    Spacer()

                    Button(action: {
                        HapticFeedback.impact(.light)
                        appState.addWaterGlass()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus")
                                .font(.system(size: 12, weight: .bold))
                            Text("Add")
                                .font(.system(size: AppFontSize.xs, weight: .semibold))
                        }
                        .foregroundStyle(.blue)
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.12))
                        )
                    }
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.vertical, AppSpacing.md)
                .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
            }
        }
    }

    // MARK: - Metabolic Phase Card

    private var metabolicPhaseCard: some View {
        VStack(spacing: 0) {
            Button(action: {
                if appState.isPremium {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showMetabolicDetail.toggle()
                    }
                } else {
                    showPremium = true
                }
            }) {
                HStack(spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(appState.metabolicPhase.color.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: appState.metabolicPhase.icon)
                            .foregroundStyle(appState.metabolicPhase.color)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: AppSpacing.sm) {
                            Text(appState.metabolicPhase.rawValue)
                                .font(.system(size: AppFontSize.base, weight: .semibold))
                                .foregroundStyle(AppColors.textPrimary)
                            Text(appState.metabolicPhase.hourRange)
                                .font(.system(size: AppFontSize.xs))
                                .foregroundStyle(appState.metabolicPhase.color)
                        }
                        Text(appState.metabolicPhase.description)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                    }

                    Spacer()

                    if appState.isPremium {
                        Image(systemName: showMetabolicDetail ? "chevron.up" : "chevron.down")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(AppColors.textTertiary)
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.gold.opacity(0.6))
                    }
                }
                .padding(AppSpacing.lg)
            }
            .buttonStyle(.plain)

            if showMetabolicDetail && appState.isPremium {
                VStack(alignment: .leading, spacing: 0) {
                    Divider()
                        .background(AppColors.surfaceBorder)
                        .padding(.horizontal, AppSpacing.lg)

                    metabolicTimeline
                        .padding(AppSpacing.lg)
                }
            }
        }
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
        .sheet(isPresented: $showPremium) { PremiumView() }
    }

    // MARK: - Metabolic Timeline

    private var metabolicTimeline: some View {
        let currentPhase = appState.metabolicPhase
        let elapsedHours = Double(appState.fastElapsedSeconds) / 3600.0

        return VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(MetabolicPhase.allCases.enumerated()), id: \.element) { index, phase in
                let isActive = phase == currentPhase
                let isPast = elapsedHours >= phase.startHour && !isActive
                    ? (index + 1 < MetabolicPhase.allCases.count
                       ? elapsedHours >= MetabolicPhase.allCases[index + 1].startHour
                       : false)
                    : false
                let isFuture = !isActive && !isPast

                HStack(alignment: .top, spacing: AppSpacing.md) {
                    VStack(spacing: 0) {
                        Circle()
                            .fill(isFuture ? AppColors.surfaceBorder : phase.color)
                            .frame(width: isActive ? 10 : 7, height: isActive ? 10 : 7)
                            .shadow(color: isActive ? phase.color.opacity(0.5) : .clear, radius: 4)

                        if index < MetabolicPhase.allCases.count - 1 {
                            Rectangle()
                                .fill(isFuture ? AppColors.surfaceBorder : phase.color.opacity(0.3))
                                .frame(width: 1.5)
                                .frame(minHeight: isActive ? 60 : 24)
                        }
                    }
                    .frame(width: 12)

                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: AppSpacing.sm) {
                            Image(systemName: phase.icon)
                                .font(.system(size: 10))
                                .foregroundStyle(isFuture ? AppColors.textTertiary : phase.color)
                            Text(phase.rawValue)
                                .font(.system(size: AppFontSize.xs, weight: isActive ? .bold : .medium))
                                .foregroundStyle(isFuture ? AppColors.textTertiary : AppColors.textPrimary)
                            Text(phase.hourRange)
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.textTertiary)
                        }

                        if isActive {
                            Text(phase.detail)
                                .font(.system(size: 11))
                                .foregroundStyle(AppColors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 2)

                            HStack(spacing: 4) {
                                Image(systemName: "book.closed")
                                    .font(.system(size: 8))
                                Text(phase.citation)
                                    .font(.system(size: 9).italic())
                            }
                            .foregroundStyle(AppColors.textTertiary)
                            .padding(.top, 2)

                            let vedic = phase.vedicParallel
                            VStack(alignment: .leading, spacing: 4) {
                                Text(vedic.sanskrit)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(AppColors.gold)
                                Text(vedic.meaning)
                                    .font(.system(size: 11))
                                    .foregroundStyle(AppColors.textSecondary)
                                    .fixedSize(horizontal: false, vertical: true)
                                Text("— \(vedic.source)")
                                    .font(.system(size: 9).italic())
                                    .foregroundStyle(AppColors.gold.opacity(0.6))
                            }
                            .padding(AppSpacing.sm)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: AppRadius.sm)
                                    .fill(AppColors.gold.opacity(0.05))
                            )
                            .padding(.top, 4)
                        }
                    }
                    .padding(.bottom, isActive ? AppSpacing.sm : 4)
                }
            }
        }
    }

    // MARK: - Actions

    private func startFast(_ type: FastingType) {
        if !appState.healthProfile.hasCompletedScreening {
            pendingSafetyFast = type
            showHealthScreening = true
            return
        }

        if let warning = appState.healthProfile.safetyWarning(forDurationHours: type.durationHours) {
            currentSafetyWarning = warning
            pendingSafetyFast = type
            showSafetyWarning = true
            return
        }

        confirmStartFast(type)
    }

    private func confirmStartFast(_ type: FastingType) {
        HapticFeedback.impact(.medium)
        appState.startFast(type)
        appState.notificationService.scheduleHydrationReminders()
        startTimer()
        pendingSafetyFast = nil
    }

    private func stopFast() {
        timer?.invalidate()
        timer = nil
        appState.notificationService.cancelHydrationReminders()
        appState.stopFast()
    }

    private func completeFast() {
        HapticFeedback.notification(.success)
        completedFastType = appState.activeFast
        completedDuration = appState.fastElapsedSeconds
        completedPhase = appState.metabolicPhase
        timer?.invalidate()
        timer = nil
        appState.notificationService.cancelHydrationReminders()
        appState.stopFast()
        showCompletionInsight = true
    }

    private func startTimer() {
        timer?.invalidate()
        let t = Foundation.Timer(timeInterval: 1.0, repeats: true) { [weak appState] _ in
            guard let appState, let start = appState.fastStartTime else { return }
            DispatchQueue.main.async {
                // Always compute from start time — never accumulate.
                // This self-corrects after backgrounding, kill+restore, or any pause.
                appState.fastElapsedSeconds = Int(Date().timeIntervalSince(start))
            }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

#Preview {
    TimerView()
        .environment(AppState())
}
