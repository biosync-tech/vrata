import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showPremium = false
    @State private var showPanchang = false
    @State private var showSacredDays = false
    @State private var showRecipes = false
    @State private var showHistory = false
    @State private var showVidya = false
    @State private var showCircadian = false
    @State private var showHealthInsights = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.md) {
                    // 1. Header
                    headerSection

                    // 2. Hero card — moon + tithi + nakshatra + hours left
                    heroCard

                    // 2b. Transition note — diaspora awareness
                    if let note = appState.tithiData.transitionNote {
                        HStack(spacing: 6) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.gold.opacity(0.7))
                            Text(note)
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.textTertiary)
                                .lineLimit(2)
                        }
                        .padding(.horizontal, AppSpacing.md)
                        .padding(.vertical, AppSpacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(AppColors.gold.opacity(0.05))
                        )
                    }

                    // 3. Begin / End Fast CTA
                    fastCTA

                    // 3b. Stats — streak, fasts, level
                    statsRow

                    // 4. Discovery — contextual
                    discoverySection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .sheet(isPresented: $showPremium) { PremiumView() }
            .sheet(isPresented: $showPanchang) { fullPanchangSheet }
            .sheet(isPresented: $showSacredDays) { sacredDaysSheet }
            .sheet(isPresented: $showRecipes) { RecipesView() }
            .sheet(isPresented: $showHistory) { FastingHistoryView() }
            .sheet(isPresented: $showVidya) { VidyaView() }
            .sheet(isPresented: $showCircadian) { CircadianView() }
            .sheet(isPresented: $showHealthInsights) { HealthInsightsView() }
            .overlay {
                if appState.pendingLevelUp {
                    LevelUpOverlayView(
                        newLevel: appState.userStats.level,
                        newLevelName: appState.pendingLevelName,
                        newLevelSubtitle: appState.pendingLevelSubtitle
                    ) {
                        appState.pendingLevelUp = false
                    }
                    .zIndex(200)
                }
            }
            .task {
                appState.loadDailyChallenges()
            }
        }
    }
    
    // MARK: - 1. Header
    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Vrata")
                    .font(.serifHeading(AppFontSize.xxxl))
                    .foregroundStyle(AppColors.gold)
                Text("Fast with the moon")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }

            Spacer()
            
            Button(action: { showPremium = true }) {
                Text("PRO")
                    .font(.system(size: AppFontSize.xs, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                    .padding(.horizontal, AppSpacing.md)
                    .padding(.vertical, AppSpacing.sm)
            }
            .buttonStyle(.glass(.regular))
        }
        .padding(.top, AppSpacing.md)
    }
    
    // MARK: - 2. Hero Card
    private var isFasting: Bool { appState.activeFast != nil }

    private var heroCard: some View {
        Button(action: { showPanchang = true }) {
            HStack(spacing: AppSpacing.lg) {
                // Moon with progress ring
                ZStack {
                    ProgressRing(
                        progress: isFasting ? appState.fastProgress : pakshaProgress,
                        lineWidth: 5,
                        size: 120,
                        gradientColors: isFasting
                            ? [AppColors.gold, AppColors.goldLight]
                            : pakshaRingColors,
                        trackColor: isFasting
                            ? AppColors.gold.opacity(0.18)
                            : pakshaRingTrackColor
                    )
                    .shadow(color: pakshaRingGlowColor.opacity(0.25), radius: 4, x: 0, y: 0)

                    MoonPhaseView(
                        tithiNumber: appState.tithiData.tithiNumber,
                        illumination: appState.tithiData.moonIllumination,
                        size: 100
                    )
                }

                // Right side — tithi + metadata
                VStack(alignment: .leading, spacing: 6) {
                    // Tithi name
                    Text(appState.displayMode.tithiName(appState.tithiData.tithiName))
                        .font(.serifHeading(AppFontSize.xl))
                        .foregroundStyle(AppColors.textPrimary)

                    // Paksha journey bar
                    HStack(spacing: 6) {
                        Image(systemName: isShukla ? "moonphase.new.moon" : "moonphase.full.moon")
                            .font(.system(size: 10))
                            .foregroundStyle(isShukla ? AppColors.textTertiary : AppColors.gold)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(isShukla
                                          ? AppColors.gold.opacity(0.15)
                                          : AppColors.textTertiary.opacity(0.2))
                                    .frame(height: 3)
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: isShukla
                                                ? [AppColors.textTertiary.opacity(0.5), AppColors.gold]
                                                : [AppColors.gold, AppColors.textTertiary.opacity(0.5)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(3, geo.size.width * pakshaJourneyProgress), height: 3)
                                Circle()
                                    .fill(journeyDotColor)
                                    .frame(width: 7, height: 7)
                                    .shadow(color: journeyDotColor.opacity(0.5), radius: 2)
                                    .offset(x: max(0, geo.size.width * pakshaJourneyProgress - 3.5))
                            }
                        }
                        .frame(height: 3)

                        Image(systemName: isShukla ? "moonphase.full.moon" : "moonphase.new.moon")
                            .font(.system(size: 10))
                            .foregroundStyle(isShukla ? AppColors.gold : AppColors.textTertiary)
                    }

                    // Compact metadata line: day-of-15 · paksha · live countdown
                    HStack(spacing: 4) {
                        Text(pakshaPositionLabel)
                            .foregroundStyle(AppColors.textTertiary)
                        Text("·")
                            .foregroundStyle(AppColors.textTertiary)
                        Text(appState.displayMode.pakshaName(appState.tithiData.paksha))
                            .foregroundStyle(AppColors.textTertiary)
                        Text("·")
                            .foregroundStyle(AppColors.textTertiary)
                        TimelineView(.periodic(from: .now, by: 60)) { context in
                            if let nextDate = appState.tithiData.nextTithiDate {
                                let remaining = nextDate.timeIntervalSince(context.date)
                                Text(tithiCountdownText(remaining: remaining))
                                    .foregroundStyle(remaining < 900 ? AppColors.error : AppColors.gold)
                            } else {
                                let h = appState.tithiData.hoursToNextTithi
                                Text(h < 1 ? "< 1h left" : "\(Int(h))h left")
                                    .foregroundStyle(AppColors.gold)
                            }
                        }
                    }
                    .font(.system(size: 10))

                    // Festival badge
                    if let festivalName = appState.tithiData.festivalName {
                        Text(festivalName)
                            .font(.system(size: AppFontSize.xs, weight: .bold))
                            .foregroundStyle(AppColors.gold)
                            .padding(.horizontal, AppSpacing.sm)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(AppColors.gold.opacity(0.15))
                                    .overlay(Capsule().stroke(AppColors.gold.opacity(0.3), lineWidth: 1))
                            )
                    }

                    // Fasting status
                    if appState.activeFast != nil {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(AppColors.gold)
                                .frame(width: 6, height: 6)
                            Text("Fasting · \(Int(appState.fastProgress * 100))%")
                                .font(.system(size: AppFontSize.xs, weight: .semibold))
                                .foregroundStyle(AppColors.gold)
                        }
                    }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.xl)
                .stroke(AppColors.gold.opacity(isFasting ? 0.35 : 0), lineWidth: 1.5)
        )
        .shimmerBorder(cornerRadius: AppRadius.xl)
        .opacity(appState.isLoadingPanchang ? 0 : 1)
    }
    
    /// Human-readable countdown string from a TimeInterval (seconds remaining).
    /// Examples: "2h 15m left", "45m left", "Changing soon"
    private func tithiCountdownText(remaining: TimeInterval) -> String {
        guard remaining > 0 else { return "Changing now" }
        let totalMinutes = Int(remaining / 60)
        if totalMinutes < 15 { return "Changing soon" }
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 { return "\(minutes)m left" }
        if minutes == 0 { return "\(hours)h left" }
        return "\(hours)h \(minutes)m left"
    }

    /// Position within the current Paksha (fortnight) as 0–1.
    ///
    /// Uses the tithi number directly: tithi 1 of 15 = ~1/15, tithi 5 = ~5/15.
    /// A small intra-tithi offset (based on hoursToNextTithi) smooths the
    /// movement within a single day but is clamped to avoid the unknown-
    /// tithi-duration problem.
    ///
    /// Shukla (waxing): ring FILLS from 0→1 as light grows toward Purnima.
    /// Krishna (waning): ring DRAINS from 1→0 as light recedes toward Amavasya.
    private var pakshaProgress: Double {
        let forward = pakshaForwardProgress
        // Shukla: ring fills (0→1). Krishna: ring drains (1→0).
        return isShukla ? forward : (1.0 - forward)
    }
    
    /// Raw forward progress through the paksha (always 0→1).
    /// Used for the journey bar which should always fill left-to-right.
    /// Tithi 5 with ~7h left → (4 + ~0.7) / 15 ≈ 0.31 — but we simplify
    /// to use the tithi midpoint: tithi 5 = 4.5 / 15 = 0.30 so the ring
    /// reads cleanly as "5 of 15 done". The intra-tithi hours add a small
    /// smooth offset so it doesn't jump.
    private var pakshaJourneyProgress: Double {
        pakshaForwardProgress
    }
    
    /// Core calculation shared by ring and journey bar.
    private var pakshaForwardProgress: Double {
        let tithiNum = appState.tithiData.tithiNumber
        // 1-based position within the paksha (1–15)
        let posInPaksha: Int
        if tithiNum <= 15 {
            posInPaksha = tithiNum       // 1–15
        } else {
            posInPaksha = tithiNum - 15  // 1–15
        }
        
        // Base: centre of the current tithi slot → (pos - 0.5) / 15
        // e.g. Panchami (pos 5) → 4.5 / 15 = 0.30 → visually "one-third"
        let base = (Double(posInPaksha) - 0.5) / 15.0
        
        // Small intra-tithi tweak so the dot moves during the day.
        // hoursToNextTithi ranges roughly 0–30. We map it to ±0.5 tithi.
        // Many hours left → near start of slot; few hours → near end.
        let hoursLeft = appState.tithiData.hoursToNextTithi
        let intraTithiOffset: Double
        if hoursLeft <= 0 {
            intraTithiOffset = 0.5 / 15.0   // end of slot
        } else if hoursLeft >= 30 {
            intraTithiOffset = -0.5 / 15.0  // start of slot
        } else {
            // linear: 30h left → -0.5/15, 0h left → +0.5/15
            intraTithiOffset = ((30.0 - hoursLeft) / 30.0 - 0.5) / 15.0
        }
        
        return min(max(base + intraTithiOffset, 0), 1.0)
    }
    
    /// Human-readable position label, e.g. "Day 5 of 15"
    private var pakshaPositionLabel: String {
        let pos = appState.tithiData.tithiNumber <= 15
            ? appState.tithiData.tithiNumber
            : appState.tithiData.tithiNumber - 15
        return "Day \(pos) of 15"
    }
    
    /// Whether we're in Shukla (waxing) paksha.
    private var isShukla: Bool {
        appState.tithiData.tithiNumber <= 15
    }
    
    /// Ring colors — gold for Shukla (waxing light), silver/gray for Krishna (waning light).
    private var pakshaRingColors: [Color] {
        if isShukla {
            return [AppColors.gold, AppColors.goldLight]
        } else {
            return [Color(hex: "#8E8E93"), Color(hex: "#636366")]
        }
    }
    
    /// Ring track (unfilled background) color.
    private var pakshaRingTrackColor: Color {
        if isShukla {
            return AppColors.gold.opacity(0.18)
        } else {
            return Color(hex: "#8E8E93").opacity(0.18)
        }
    }
    
    /// Ring glow color — warm gold or cool silver.
    private var pakshaRingGlowColor: Color {
        isShukla ? AppColors.gold : Color(hex: "#8E8E93")
    }
    
    /// Journey dot color — interpolated between gray and gold based on position.
    private var journeyDotColor: Color {
        if isShukla {
            // Starts gray, ends gold
            return pakshaJourneyProgress > 0.5 ? AppColors.gold : AppColors.textSecondary
        } else {
            // Starts gold, ends gray
            return pakshaJourneyProgress < 0.5 ? AppColors.gold : AppColors.textSecondary
        }
    }
    
    // MARK: - 3b. Stats Row
    private var statsRow: some View {
        Button(action: { appState.selectedTab = 2 }) {
        HStack(spacing: 0) {
            statItem(
                icon: "flame.fill",
                value: "\(appState.userStats.currentStreak)",
                label: "streak",
                color: AppColors.satyanarayan
            )
            statDivider
            statItem(
                icon: "checkmark.circle.fill",
                value: "\(appState.userStats.totalFasts)",
                label: "vrats",
                color: AppColors.gold
            )
            statDivider
            statItem(
                icon: "shield.fill",
                value: "Lv\(appState.userStats.level)",
                label: appState.userStats.levelName,
                color: AppColors.ekadashi
            )
        }
        .padding(.vertical, AppSpacing.md)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        }
        .buttonStyle(.plain)
    }

    private func statItem(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundStyle(color)
                Text(value)
                    .font(.system(size: AppFontSize.base, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(label)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(AppColors.surfaceBorder)
            .frame(width: 0.5, height: 24)
    }

    // MARK: - 3. Begin / End Fast CTA
    private var fastCTA: some View {
        Group {
            if appState.activeFast != nil {
                Button(action: {
                    HapticFeedback.notification(.success)
                    appState.stopFast()
                }) {
                    HStack {
                        Image(systemName: "stop.fill")
                        Text("End Fast")
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                    }
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(AppColors.gold)
                    )
                }
                .softShadow()
            } else {
                Button(action: {
                    HapticFeedback.impact(.medium)
                    appState.selectedTab = 1
                }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Begin Fast")
                            .font(.system(size: AppFontSize.lg, weight: .bold))
                    }
                    .foregroundStyle(AppColors.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [AppColors.gold, AppColors.goldLight]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                }
                .softShadow()
            }
        }
    }
    
    // MARK: - 6. Discovery Section (Contextual)

    /// Picks the most relevant hero card based on current state.
    private var contextualHero: (icon: String, title: String, subtitle: String, color: Color, action: () -> Void) {
        // Fasting day → Recipes
        if appState.tithiData.isFastingDay && appState.activeFast == nil {
            return ("book.fill", "Fasting Day Recipes",
                    "\(appState.displayMode.tithiName(appState.tithiData.tithiName))-friendly meals for today",
                    AppColors.success, { showRecipes = true })
        }
        // Active fast → Body Insights
        if appState.activeFast != nil {
            return ("heart.text.clipboard", "Body Insights",
                    "See how fasting is affecting your body",
                    AppColors.success, { showHealthInsights = true })
        }
        // Morning (before noon) → Circadian
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return ("sun.horizon.fill", "Circadian Eating",
                    "Align today's meals with \(appState.solarData.sunriseFormatted) sunrise",
                    AppColors.satyanarayan, { showCircadian = true })
        }
        // Default → Daily Wisdom
        return ("text.book.closed.fill", "Daily Wisdom",
                appState.tithiData.contemplation.prefix(60) + "...",
                AppColors.gold, { showVidya = true })
    }

    // MARK: - Daily Challenge Card

    private var dailyChallengeCard: some View {
        let challenges = appState.dailyChallenges
        let completed = challenges.filter { $0.isCompleted }.count
        let totalSP = challenges.map { $0.spReward }.reduce(0, +)
        let earnedSP = challenges.filter { $0.isCompleted }.map { $0.spReward }.reduce(0, +)

        return VStack(alignment: .leading, spacing: AppSpacing.md) {
            // Header
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12))
                            .foregroundStyle(AppColors.gold)
                        Text("Tapas")
                            .font(.serifHeading(AppFontSize.base))
                            .foregroundStyle(AppColors.gold)
                    }
                    Text("today's sacred discipline")
                        .font(.system(size: 9))
                        .foregroundStyle(AppColors.textTertiary)
                }
                Spacer()
                Text("\(earnedSP)/\(totalSP) SP")
                    .font(.system(size: AppFontSize.xs, weight: .semibold))
                    .foregroundStyle(AppColors.gold)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(AppColors.surfaceHighlight)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(LinearGradient(colors: [AppColors.gold, AppColors.goldLight], startPoint: .leading, endPoint: .trailing))
                        .frame(width: challenges.isEmpty ? 0 : geo.size.width * CGFloat(completed) / CGFloat(challenges.count), height: 4)
                }
            }
            .frame(height: 4)

            // Challenge rows
            VStack(spacing: AppSpacing.sm) {
                ForEach(challenges) { challenge in
                    HStack(spacing: AppSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(challenge.isCompleted ? AppColors.success.opacity(0.15) : AppColors.surfaceHighlight)
                                .frame(width: 30, height: 30)
                            Image(systemName: challenge.isCompleted ? "checkmark" : challenge.icon)
                                .font(.system(size: 12, weight: challenge.isCompleted ? .bold : .regular))
                                .foregroundStyle(challenge.isCompleted ? AppColors.success : AppColors.textTertiary)
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            Text(challenge.title)
                                .font(.system(size: AppFontSize.xs, weight: .medium))
                                .foregroundStyle(challenge.isCompleted ? AppColors.textTertiary : AppColors.textPrimary)
                                .strikethrough(challenge.isCompleted)
                            Text(challenge.description)
                                .font(.system(size: 9))
                                .foregroundStyle(AppColors.textTertiary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Text("+\(challenge.spReward) SP")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(challenge.isCompleted ? AppColors.textTertiary : AppColors.gold)

                        // Manual completion for honor-system challenges
                        if !challenge.isCompleted && (challenge.type == .readWisdom || challenge.type == .checkPanchang) {
                            Button {
                                appState.markChallengeCompleted(id: challenge.id)
                            } label: {
                                Text("Done")
                                    .font(.system(size: 9, weight: .semibold))
                                    .foregroundStyle(AppColors.background)
                                    .padding(.horizontal, AppSpacing.sm)
                                    .padding(.vertical, 3)
                                    .background(Capsule().fill(AppColors.gold))
                            }
                        }
                    }
                }
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private var discoverySection: some View {
        VStack(spacing: AppSpacing.md) {
            // Daily challenge card
            if !appState.dailyChallenges.isEmpty {
                dailyChallengeCard
            }

            // Contextual hero card
            let hero = contextualHero
            Button(action: hero.action) {
                HStack(spacing: AppSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(hero.color.opacity(0.15))
                            .frame(width: 44, height: 44)
                        Image(systemName: hero.icon)
                            .font(.system(size: 18))
                            .foregroundStyle(hero.color)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(hero.title)
                            .font(.system(size: AppFontSize.sm, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        Text(hero.subtitle)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(2)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11))
                        .foregroundStyle(AppColors.textTertiary)
                }
                .padding(AppSpacing.md)
                .glassEffect(.regular.interactive(), in: .rect(cornerRadius: AppRadius.lg))
                .shimmerBorder()
            }

            // Next fast banner
            if let next = appState.upcomingEvents.first(where: { $0.daysAway > 0 }) {
                Button(action: { showSacredDays = true }) {
                    HStack(spacing: AppSpacing.md) {
                        Image(systemName: "moon.stars.fill")
                            .font(.system(size: 14))
                            .foregroundStyle(AppColors.gold)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Next fast")
                                .font(.system(size: AppFontSize.xs))
                                .foregroundStyle(AppColors.textTertiary)
                            Text(next.daysAway == 1
                                 ? "\(next.festivalName ?? appState.displayMode.tithiName(next.tithiName)) · Tomorrow"
                                 : "\(next.festivalName ?? appState.displayMode.tithiName(next.tithiName)) · in \(next.daysAway) days")
                                .font(.system(size: AppFontSize.sm, weight: .medium))
                                .foregroundStyle(AppColors.textPrimary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .padding(AppSpacing.md)
                    .glassEffect(.regular.interactive(), in: .rect(cornerRadius: AppRadius.lg))
                }
            }

            // Moon health card — tithi-specific Vedic insight
            let paksha: PakshaTag = appState.tithiData.tithiNumber <= 15 ? .shukla : .krishna
            let healthCards = MoonHealthCardSelector.cards(
                for: appState.tithiData.tithiNumber,
                paksha: paksha
            )
            if let card = healthCards.first {
                Button(action: { showPanchang = true }) {
                    MoonHealthCardView(card: card)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Full Panchang Sheet
    private var fullPanchangSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Sun times
                    VStack(spacing: AppSpacing.md) {
                        Text("Sun")
                            .font(.serifHeading(AppFontSize.xl))
                            .foregroundStyle(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack(spacing: 0) {
                            panchangMetric(icon: "sunrise.fill", iconColor: AppColors.purnima, value: appState.solarData.sunriseFormatted, label: "Sunrise")
                            panchangMetric(icon: "sun.max.fill", iconColor: AppColors.gold, value: appState.solarData.solarNoonFormatted, label: "Solar Noon")
                            panchangMetric(icon: "sunset.fill", iconColor: AppColors.satyanarayan, value: appState.solarData.sunsetFormatted, label: "Sunset")
                        }
                    }
                    
                    // Moon times
                    VStack(spacing: AppSpacing.md) {
                        Text("Moon")
                            .font(.serifHeading(AppFontSize.xl))
                            .foregroundStyle(AppColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack(spacing: 0) {
                            panchangMetric(
                                icon: "moonrise.fill",
                                iconColor: Color(hex: "#C8C8D4"),
                                value: appState.solarData.moonriseFormatted ?? "—",
                                label: "Moonrise"
                            )
                            panchangMetric(
                                icon: "moonset.fill",
                                iconColor: Color(hex: "#A0A0B0"),
                                value: appState.solarData.moonsetFormatted ?? "—",
                                label: "Moonset"
                            )
                            panchangMetric(
                                icon: "moon.fill",
                                iconColor: AppColors.gold,
                                value: "\(Int(appState.tithiData.moonIllumination))%",
                                label: "Illumination"
                            )
                        }
                    }
                    
                    // Brahma Muhurta
                    HStack {
                        Image(systemName: "sparkles")
                            .foregroundStyle(AppColors.ekadashi)
                            .font(.system(size: AppFontSize.sm))
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Brahma Muhurta")
                                .font(.system(size: AppFontSize.sm, weight: .semibold))
                                .foregroundStyle(AppColors.success)
                            
                            Text("\(appState.solarData.brahmaMuhurta.startFormatted) — \(appState.solarData.brahmaMuhurta.endFormatted) \(appState.solarData.timezone)")
                                .font(.system(size: AppFontSize.xs))
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        Spacer()
                    }
                    .padding(AppSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.md)
                            .fill(AppColors.surfaceHighlight)
                    )
                    
                    // Dietary Guidance
                    VStack(alignment: .leading, spacing: AppSpacing.lg) {
                        Text("Dietary Guidance")
                            .font(.serifHeading(AppFontSize.xl))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text(appState.dietaryRules.title)
                            .font(.system(size: AppFontSize.base, weight: .semibold))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        Text(appState.dietaryRules.description)
                            .font(.system(size: AppFontSize.sm))
                            .foregroundStyle(AppColors.textSecondary)
                        
                        // Timing
                        HStack(alignment: .top, spacing: AppSpacing.sm) {
                            Image(systemName: "clock")
                                .font(.system(size: 11))
                                .foregroundStyle(AppColors.gold)
                                .padding(.top, 2)
                            Text(appState.dietaryRules.timing)
                                .font(.system(size: AppFontSize.xs))
                                .foregroundStyle(AppColors.textSecondary)
                        }
                        .padding(AppSpacing.sm)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.sm)
                                .fill(AppColors.gold.opacity(0.08))
                        )
                        
                        // Warnings (critical / caution / info banners)
                        if !appState.dietaryRules.warnings.isEmpty {
                            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                                ForEach(appState.dietaryRules.warnings) { warning in
                                    HStack(alignment: .top, spacing: AppSpacing.sm) {
                                        Image(systemName: warning.systemImage)
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(warning.color)
                                            .frame(width: 20)
                                        Text(warning.message)
                                            .font(.system(size: AppFontSize.xs))
                                            .foregroundStyle(AppColors.textPrimary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    .padding(AppSpacing.md)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(
                                        RoundedRectangle(cornerRadius: AppRadius.md)
                                            .fill(warning.color.opacity(0.10))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: AppRadius.md)
                                                    .stroke(warning.color.opacity(0.30), lineWidth: 1)
                                            )
                                    )
                                }
                            }
                        }

                        // Allowed foods
                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(AppColors.success)
                                    .font(.system(size: AppFontSize.sm))
                                Text("Allowed (\(appState.dietaryRules.allowedCount))")
                                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                                    .foregroundStyle(AppColors.success)
                            }
                            
                            FlowLayout(spacing: 6) {
                                ForEach(appState.dietaryRules.allowed, id: \.self) { item in
                                    Text(item)
                                        .font(.system(size: AppFontSize.xs))
                                        .foregroundStyle(AppColors.textPrimary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            Capsule()
                                                .fill(AppColors.success.opacity(0.1))
                                                .overlay(Capsule().stroke(AppColors.success.opacity(0.2), lineWidth: 0.5))
                                        )
                                }
                            }
                        }
                        
                        // Prohibited foods
                        VStack(alignment: .leading, spacing: AppSpacing.sm) {
                            HStack(spacing: 4) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppColors.error)
                                    .font(.system(size: AppFontSize.sm))
                                Text("Prohibited (\(appState.dietaryRules.prohibitedCount))")
                                    .font(.system(size: AppFontSize.sm, weight: .semibold))
                                    .foregroundStyle(AppColors.error)
                            }
                            
                            FlowLayout(spacing: 6) {
                                ForEach(appState.dietaryRules.prohibited, id: \.self) { item in
                                    Text(item)
                                        .font(.system(size: AppFontSize.xs))
                                        .foregroundStyle(AppColors.textPrimary)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(
                                            Capsule()
                                                .fill(AppColors.error.opacity(0.1))
                                                .overlay(Capsule().stroke(AppColors.error.opacity(0.2), lineWidth: 0.5))
                                        )
                                }
                            }
                        }
                        
                        // Scripture reference
                        HStack(alignment: .top, spacing: AppSpacing.sm) {
                            Image(systemName: "book.closed")
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.gold)
                                .padding(.top, 2)
                            Text(appState.dietaryRules.scriptureRef)
                                .font(.system(size: 10).italic())
                                .foregroundStyle(AppColors.textTertiary)
                        }
                    }
                    
                    // Vedic Moon & Health
                    VStack(alignment: .leading, spacing: AppSpacing.lg) {
                        Text("Vedic Moon & Health")
                            .font(.serifHeading(AppFontSize.xl))
                            .foregroundStyle(AppColors.textPrimary)
                        
                        let paksha: PakshaTag = appState.tithiData.tithiNumber <= 15 ? .shukla : .krishna
                        let cards = MoonHealthCardSelector.cards(
                            for: appState.tithiData.tithiNumber,
                            paksha: paksha
                        )
                        
                        ForEach(cards) { card in
                            MoonHealthCardView(card: card)
                        }
                    }
                    
                    // Location info
                    HStack(spacing: AppSpacing.sm) {
                        Image(systemName: appState.locationManager.isUsingGPS ? "location.fill" : "location.slash")
                            .font(.system(size: 12))
                        Text(appState.locationManager.cityName)
                            .font(.system(size: AppFontSize.sm, weight: .medium))
                        Spacer()
                        Text(appState.solarData.timezone)
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textTertiary)
                        Text("·")
                            .foregroundStyle(AppColors.textTertiary)
                        Text(formatDayLength(appState.solarData.dayLengthHours))
                            .font(.system(size: AppFontSize.xs))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                    .foregroundStyle(appState.locationManager.isUsingGPS ? AppColors.success : AppColors.warning)
                    
                    // Data source attribution
                    if let source = appState.solarData.dataSource {
                        HStack(spacing: 4) {
                            Image(systemName: source == "Apple Weather"
                                  ? "cloud.sun.fill" : "function")
                                .font(.system(size: 10))
                            Text("Data from \(source)")
                                .font(.system(size: AppFontSize.xs))
                        }
                        .foregroundStyle(AppColors.textTertiary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, AppSpacing.sm)
                    }
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Full Panchang")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { showPanchang = false }
                        .foregroundStyle(AppColors.gold)
                }
            }
        }
    }
    
    // MARK: - Sacred Days Sheet
    private var sacredDaysSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    Text("\(futureEvents.count) sacred days in the next 30 days")
                        .font(.system(size: AppFontSize.sm))
                        .foregroundStyle(AppColors.textSecondary)
                        .padding(.horizontal, AppSpacing.xxl)
                    
                    ForEach(futureEvents) { event in
                        sacredDayRow(event)
                            .padding(.horizontal, AppSpacing.xxl)
                    }
                }
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .navigationTitle("Sacred Days")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { showSacredDays = false }
                        .foregroundStyle(AppColors.gold)
                }
            }
        }
    }
    
    private var futureEvents: [UpcomingEvent] {
        appState.upcomingEvents.filter { $0.daysAway > 0 }
    }
    
    private func sacredDayRow(_ event: UpcomingEvent) -> some View {
        HStack(spacing: AppSpacing.md) {
            MoonPhaseView(
                tithiNumber: event.tithiNumber,
                illumination: event.moonIllumination,
                size: 36
            )
            
            VStack(alignment: .leading, spacing: 3) {
                if let festivalName = event.festivalName {
                    Text(festivalName)
                        .font(.system(size: AppFontSize.sm, weight: .bold))
                        .foregroundStyle(AppColors.gold)
                    
                    if !event.alternateNames.isEmpty {
                        Text(event.alternateNames.joined(separator: " · "))
                            .font(.system(size: 10))
                            .foregroundStyle(AppColors.textTertiary)
                    }
                }
                
                HStack(spacing: AppSpacing.sm) {
                    Text(appState.displayMode.tithiName(event.tithiName))
                        .font(.system(size: event.isFestival ? AppFontSize.xs : AppFontSize.sm,
                                      weight: event.isFestival ? .medium : .semibold))
                        .foregroundStyle(event.isFestival ? AppColors.textSecondary : AppColors.textPrimary)
                    
                    Text(appState.displayMode.deityLabel(event.deity))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(event.deityColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(event.deityColor.opacity(0.15)))
                }
                
                HStack(spacing: AppSpacing.sm) {
                    Text(event.date)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                    Text("·")
                        .foregroundStyle(AppColors.textTertiary)
                    Text(event.lunarMonthName)
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textTertiary)
                }
            }
            
            Spacer()
            
            VStack(spacing: 1) {
                Text("\(event.daysAway)")
                    .font(.system(size: AppFontSize.xl, weight: .bold))
                    .foregroundStyle(AppColors.gold)
                Text("days")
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
                        .stroke(event.isFestival ? AppColors.gold.opacity(0.3) : AppColors.surfaceBorder,
                                lineWidth: event.isFestival ? 1.5 : 1)
                )
        )
    }
    
    // MARK: - Helpers
    private func panchangMetric(icon: String, iconColor: Color, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundStyle(iconColor)
                .font(.system(size: 14))
            Text(value)
                .font(.system(size: AppFontSize.xs, weight: .bold))
                .foregroundStyle(AppColors.textPrimary)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func formatDayLength(_ hours: Double) -> String {
        let h = Int(hours)
        let m = Int((hours - Double(h)) * 60)
        return "\(h)h \(m)m"
    }
}

// MARK: - Flow Layout (wrapping tag chips)

struct FlowLayout: Layout {
    var spacing: CGFloat = 6
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        
        return CGSize(width: width, height: y + rowHeight)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    HomeView()
        .environment(AppState())
}
