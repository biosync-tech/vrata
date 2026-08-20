import SwiftUI

struct ProfileView: View {
    @Environment(AppState.self) private var appState
    @State private var showPremium = false
    @State private var showNotificationDeniedAlert = false
    @State private var showHistory = false
    @State private var showHealthScreening = false
    @State private var showNotificationDetail = false
    @State private var showRecipes = false
    @State private var showGrocery = false
    @State private var showVidya = false
    @State private var showCircadian = false
    @State private var showHealthInsights = false
    @State private var showRegion = false
    @State private var showLunarBirthday = false
    @State private var calendarExportURL: URL? = nil
    @State private var showCalendarShare = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.xxl) {
                    // Header
                    headerSection

                    // Progress — level + streak + points in one card
                    progressCard

                    // Quick links — History + Health Profile
                    quickLinksSection

                    // Explore — all features in one place
                    exploreSection

                    // Analytics + Badges — single premium gate for free users
                    premiumProSection

                    // Notifications — collapsed by default
                    notificationSettingsSection

                    // Settings
                    settingsSection
                }
                .padding(.horizontal, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.huge)
            }
            .background(AppColors.background)
            .sheet(isPresented: $showPremium) { PremiumView() }
            .sheet(isPresented: $showHistory) { FastingHistoryView() }
            .sheet(isPresented: $showHealthScreening) { HealthScreeningView() }
            .sheet(isPresented: $showRecipes) { RecipesView() }
            .sheet(isPresented: $showGrocery) { GroceryView() }
            .sheet(isPresented: $showVidya) { VidyaView() }
            .sheet(isPresented: $showCircadian) { CircadianView() }
            .sheet(isPresented: $showHealthInsights) { HealthInsightsView() }
            .sheet(isPresented: $showRegion) { RegionPickerView() }
            .sheet(isPresented: $showLunarBirthday) { LunarBirthdayView() }
            .sheet(isPresented: $showCalendarShare, onDismiss: { calendarExportURL = nil }) {
                if let url = calendarExportURL {
                    CalendarShareSheet(url: url)
                }
            }
            .alert("Notifications Blocked", isPresented: $showNotificationDeniedAlert) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Enable notifications in Settings to receive fasting day reminders.")
            }
        }
    }
    
    // MARK: - Header
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("Your Journey")
                .font(.serifHeading(AppFontSize.xxxl))
                .foregroundStyle(AppColors.textPrimary)
            Text("Vrata · Tapas · Siddhi")
                .font(.system(size: AppFontSize.sm))
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, AppSpacing.md)
    }
    
    // MARK: - Progress Card (merged level + streak)
    private var progressCard: some View {
        VStack(spacing: AppSpacing.lg) {
            // Top row: level name + points
            HStack {
                HStack(spacing: AppSpacing.sm) {
                    Image(systemName: "shield.fill")
                        .foregroundStyle(AppColors.gold)
                    Text(appState.userStats.levelName)
                        .font(.system(size: AppFontSize.lg, weight: .bold))
                        .foregroundStyle(AppColors.textPrimary)
                    Text("Lv\(appState.userStats.level)")
                        .font(.system(size: AppFontSize.xs))
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Text("\(appState.userStats.totalPoints) pts")
                    .font(.system(size: AppFontSize.base, weight: .semibold))
                    .foregroundStyle(AppColors.gold)
            }

            // Level progress bar
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AppColors.surfaceHighlight)
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [AppColors.gold, AppColors.goldLight],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * appState.userStats.levelProgress, height: 6)
                    }
                }
                .frame(height: 6)

                Text("\(appState.userStats.totalPoints) / \(appState.userStats.nextLevelPoints) to next level")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }

            Divider().background(AppColors.surfaceBorder)

            // Stats row: paksha streak, best, total fasts, sacred
            HStack(spacing: 0) {
                profileStat(icon: "flame.fill", value: "\(appState.userStats.currentStreak)", label: "pakshas", color: AppColors.satyanarayan)
                profileStatDivider
                profileStat(icon: "trophy.fill", value: "\(appState.userStats.longestStreak)", label: "best", color: AppColors.gold)
                profileStatDivider
                profileStat(icon: "checkmark.circle.fill", value: "\(appState.userStats.totalFasts)", label: "vrats", color: AppColors.ekadashi)
                profileStatDivider
                profileStat(icon: "sparkles", value: "\(appState.userStats.sacredDayFasts)", label: "sacred", color: AppColors.purnima)
            }
        }
        .padding(AppSpacing.lg)
        .glassEffect(.regular, in: .rect(cornerRadius: AppRadius.lg))
        .shimmerBorder()
    }

    private func profileStat(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundStyle(color)
                Text(value)
                    .font(.system(size: AppFontSize.sm, weight: .bold))
                    .foregroundStyle(AppColors.textPrimary)
            }
            Text(label)
                .font(.system(size: 9))
                .foregroundStyle(AppColors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }

    private var profileStatDivider: some View {
        Rectangle()
            .fill(AppColors.surfaceBorder)
            .frame(width: 0.5, height: 24)
    }

    // MARK: - Quick Links (History + Health Profile)
    private var quickLinksSection: some View {
        VStack(spacing: 0) {
            quickLinkRow(
                icon: "chart.bar.fill",
                color: AppColors.ekadashi,
                title: "Fasting History",
                action: { showHistory = true }
            )
            Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
            quickLinkRow(
                icon: "heart.text.clipboard",
                color: AppColors.success,
                title: "Health Profile",
                trailing: appState.healthProfile.hasCompletedScreening ? "checkmark.circle.fill" : nil,
                trailingColor: AppColors.success,
                action: { showHealthScreening = true }
            )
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

    private func quickLinkRow(icon: String, color: Color, title: String, trailing: String? = nil, trailingColor: Color = AppColors.textTertiary, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(color)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: AppFontSize.base, weight: .medium))
                    .foregroundStyle(AppColors.textPrimary)
                Spacer()
                if let trailing {
                    Image(systemName: trailing)
                        .foregroundStyle(trailingColor)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 10))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
        }
    }
    
    // MARK: - Explore Section
    private var exploreSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Explore")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                quickLinkRow(icon: "book.fill", color: AppColors.success, title: "Fasting Recipes") {
                    showRecipes = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(icon: "basket.fill", color: AppColors.purnima, title: "Grocery Guide") {
                    showGrocery = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(icon: "text.book.closed.fill", color: AppColors.gold, title: "Daily Wisdom") {
                    showVidya = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(icon: "sun.horizon.fill", color: AppColors.satyanarayan, title: "Circadian Eating") {
                    showCircadian = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(icon: "heart.text.clipboard", color: AppColors.success, title: "Body Insights") {
                    showHealthInsights = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(
                    icon: "moon.stars.fill",
                    color: Color(hex: "#C084FC"),
                    title: "Janma Tithi · Lunar Birthday"
                ) {
                    showLunarBirthday = true
                }
                Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                quickLinkRow(
                    icon: "calendar.badge.plus",
                    color: AppColors.ekadashi,
                    title: "Export Sacred Days Calendar"
                ) {
                    exportCalendar()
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
    }

    // MARK: - Combined Premium Section
    private var premiumProSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Analytics & Achievements")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            if appState.isPremium {
                // Fasting breakdown
                HStack(spacing: AppSpacing.md) {
                    breakdownCard(label: "Ekadashi", count: appState.userStats.ekadashiCount, color: AppColors.ekadashi)
                    breakdownCard(label: "Purnima", count: appState.userStats.purnimaCount, color: AppColors.purnima)
                    breakdownCard(label: "Amavasya", count: appState.userStats.amavasyaCount, color: AppColors.amavasya)
                }

                // Badges grid — earned first, sorted by rarity (legendary → common)
                let earnedIds = Set(appState.userStats.earnedBadges)
                let sortedBadges = Badge.allBadges.map { b in
                    Badge(id: b.id, name: b.name, description: b.description, icon: b.icon, rarity: b.rarity, isEarned: earnedIds.contains(b.id))
                }.sorted {
                    if $0.isEarned != $1.isEarned { return $0.isEarned }
                    return BadgeRarity.allCases.firstIndex(of: $0.rarity)! > BadgeRarity.allCases.firstIndex(of: $1.rarity)!
                }

                Text("\(earnedIds.count)/\(Badge.allBadges.count) unlocked")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textSecondary)

                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: AppSpacing.md),
                    GridItem(.flexible(), spacing: AppSpacing.md),
                    GridItem(.flexible(), spacing: AppSpacing.md)
                ], spacing: AppSpacing.md) {
                    ForEach(sortedBadges) { badge in
                        badgeCard(badge)
                    }
                }
            } else {
                // Single unified upgrade card
                Button(action: { showPremium = true }) {
                    VStack(spacing: AppSpacing.lg) {
                        HStack(spacing: AppSpacing.md) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 28))
                                .foregroundStyle(AppColors.gold)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Unlock Vrata Pro")
                                    .font(.system(size: AppFontSize.base, weight: .bold))
                                    .foregroundStyle(AppColors.textPrimary)
                                Text("Full analytics and all achievements")
                                    .font(.system(size: AppFontSize.xs))
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundStyle(AppColors.textTertiary)
                        }

                        HStack(spacing: AppSpacing.xxl) {
                            proFeatureLabel(icon: "chart.bar.fill", label: "Fasting breakdown\nby type")
                            proFeatureLabel(icon: "trophy.fill", label: "10 badges &\nachievements")
                            proFeatureLabel(icon: "sparkles", label: "Sacred day\nanalytics")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(AppSpacing.lg)
                    .background(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .fill(AppColors.gold.opacity(0.08))
                            .overlay(
                                RoundedRectangle(cornerRadius: AppRadius.lg)
                                    .stroke(AppColors.gold.opacity(0.3), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func proFeatureLabel(icon: String, label: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: AppFontSize.lg))
                .foregroundStyle(AppColors.gold.opacity(0.7))
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(AppColors.textTertiary)
                .multilineTextAlignment(.center)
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
    
    private func badgeCard(_ badge: Badge) -> some View {
        let rarityColor = badge.isEarned ? badge.rarity.color : AppColors.textTertiary
        return VStack(spacing: AppSpacing.sm) {
            ZStack {
                // Rarity glow ring (earned only)
                if badge.isEarned {
                    Circle()
                        .strokeBorder(badge.rarity.color.opacity(badge.rarity.borderOpacity), lineWidth: badge.rarity == .legendary ? 2 : 1)
                        .frame(width: 54, height: 54)
                }
                Circle()
                    .fill(badge.isEarned ? badge.rarity.color.opacity(0.18) : AppColors.surfaceHighlight)
                    .frame(width: 48, height: 48)
                if badge.isEarned {
                    Image(systemName: badge.icon)
                        .font(.system(size: AppFontSize.xl))
                        .foregroundStyle(badge.rarity.color)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: AppFontSize.base))
                        .foregroundStyle(AppColors.textTertiary.opacity(0.4))
                }
            }

            Text(badge.name)
                .font(.system(size: AppFontSize.xs, weight: .semibold))
                .foregroundStyle(badge.isEarned ? AppColors.textPrimary : AppColors.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(badge.rarity.rawValue.uppercased())
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(rarityColor)
                .tracking(1)

            Text(badge.description)
                .font(.system(size: 9))
                .foregroundStyle(AppColors.textTertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(badge.isEarned ? badge.rarity.color.opacity(0.06) : AppColors.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.lg)
                        .stroke(badge.isEarned ? badge.rarity.color.opacity(badge.rarity.borderOpacity) : AppColors.surfaceBorder, lineWidth: 1)
                )
        )
    }
    
    // MARK: - Notification Settings
    private var notificationSettingsSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            Text("Reminders")
                .font(.serifHeading(AppFontSize.xl))
                .foregroundStyle(AppColors.textPrimary)

            VStack(spacing: 0) {
                // Master toggle
                notificationToggleRow(
                    icon: "bell.fill",
                    color: AppColors.gold,
                    title: "Fasting Reminders",
                    subtitle: appState.notificationService.preferences.isEnabled
                        ? "\(appState.notificationService.scheduledCount) reminders scheduled"
                        : "Off",
                    isOn: bindPref(\.isEnabled, onEnable: { await handleEnableNotifications() })
                )

                if appState.notificationService.preferences.isEnabled {
                    Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)

                    // Timing toggles — always visible
                    notificationToggleRow(
                        icon: "moon.stars.fill",
                        color: AppColors.amavasya,
                        title: "Evening Before",
                        subtitle: "7 PM the night before",
                        isOn: bindPref(\.eveningBeforeEnabled)
                    )

                    Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)

                    notificationToggleRow(
                        icon: "sunrise.fill",
                        color: AppColors.satyanarayan,
                        title: "Morning Of",
                        subtitle: "6 AM on fasting day",
                        isOn: bindPref(\.morningOfEnabled)
                    )

                    // Per-type toggles — collapsed
                    Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)

                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showNotificationDetail.toggle()
                        }
                    }) {
                        HStack {
                            Text("Customize by type")
                                .font(.system(size: AppFontSize.sm, weight: .medium))
                                .foregroundStyle(AppColors.gold)
                            Spacer()
                            Image(systemName: showNotificationDetail ? "chevron.up" : "chevron.down")
                                .font(.system(size: 10))
                                .foregroundStyle(AppColors.gold)
                        }
                        .padding(.horizontal, AppSpacing.lg)
                        .padding(.vertical, AppSpacing.md)
                    }

                    if showNotificationDetail {
                        notificationToggleRow(icon: "hands.and.sparkles.fill", color: AppColors.ekadashi, title: "Ekadashi", subtitle: "Lord Vishnu", isOn: bindPref(\.ekadashiEnabled))
                        Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                        notificationToggleRow(icon: "moon.fill", color: AppColors.purnima, title: "Purnima", subtitle: "Chandra Deva", isOn: bindPref(\.purnimaEnabled))
                        Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                        notificationToggleRow(icon: "moon.stars.fill", color: AppColors.amavasya, title: "Amavasya", subtitle: "Ancestors", isOn: bindPref(\.amavasyaEnabled))
                        Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                        notificationToggleRow(icon: "sparkle", color: AppColors.pradosh, title: "Pradosh", subtitle: "Lord Shiva", isOn: bindPref(\.pradoshEnabled))
                        Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                        notificationToggleRow(icon: "seal.fill", color: AppColors.ganesha, title: "Chaturthi", subtitle: "Lord Ganesha", isOn: bindPref(\.chaturthiEnabled))
                        Divider().background(AppColors.surfaceBorder).padding(.horizontal, AppSpacing.lg)
                        notificationToggleRow(icon: "star.fill", color: AppColors.gold, title: "Festivals", subtitle: "Sacred celebrations", isOn: bindPref(\.festivalsEnabled))
                    }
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
    }
    
    private func notificationToggleRow(icon: String, color: Color, title: String, subtitle: String, isOn: Binding<Bool>) -> some View {
        HStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: AppFontSize.sm))
                    .foregroundStyle(color)
            }
            
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: AppFontSize.base, weight: .medium))
                    .foregroundStyle(AppColors.textPrimary)
                Text(subtitle)
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textSecondary)
            }
            
            Spacer()
            
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(AppColors.gold)
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.md)
    }
    
    // MARK: - Notification Helpers
    
    private func bindPref(_ keyPath: WritableKeyPath<NotificationPreferences, Bool>, onEnable: (() async -> Void)? = nil) -> Binding<Bool> {
        Binding<Bool>(
            get: { appState.notificationService.preferences[keyPath: keyPath] },
            set: { newValue in
                appState.notificationService.preferences[keyPath: keyPath] = newValue
                appState.notificationService.savePreferences()
                
                if let onEnable, newValue {
                    Task { await onEnable() }
                } else {
                    appState.notificationService.scheduleNotifications(for: appState.upcomingEvents)
                }
            }
        )
    }
    
    private func handleEnableNotifications() async {
        let status = appState.notificationService.authorizationStatus
        
        if status == .notDetermined {
            let granted = await appState.notificationService.requestPermission()
            if granted {
                appState.notificationService.scheduleNotifications(for: appState.upcomingEvents)
            } else {
                appState.notificationService.preferences.isEnabled = false
                appState.notificationService.savePreferences()
            }
        } else if status == .denied {
            appState.notificationService.preferences.isEnabled = false
            appState.notificationService.savePreferences()
            showNotificationDeniedAlert = true
        } else {
            // Already authorized
            appState.notificationService.scheduleNotifications(for: appState.upcomingEvents)
        }
    }

    private func exportCalendar() {
        let year = Calendar.current.component(.year, from: Date())
        if let url = CalendarExportService.generateICS(events: appState.upcomingEvents, year: year) {
            calendarExportURL = url
            showCalendarShare = true
        }
    }

    // MARK: - Display Mode
    private var displayModeSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            Text("Display Mode")
                .font(.system(size: AppFontSize.sm, weight: .semibold))
                .foregroundStyle(AppColors.textSecondary)

            // Toggle
            HStack(spacing: 0) {
                ForEach(DisplayMode.allCases, id: \.self) { mode in
                    Button(action: {
                        HapticFeedback.selection()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            appState.displayMode = mode
                        }
                    }) {
                        VStack(spacing: 3) {
                            Text(mode.rawValue)
                                .font(.system(size: AppFontSize.sm, weight: appState.displayMode == mode ? .bold : .medium))
                                .foregroundStyle(appState.displayMode == mode ? AppColors.gold : AppColors.textSecondary)
                            Text(mode.description)
                                .font(.system(size: 9))
                                .foregroundStyle(AppColors.textTertiary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppSpacing.md)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md)
                                .fill(appState.displayMode == mode ? AppColors.gold.opacity(0.12) : Color.clear)
                        )
                    }
                }
            }
            .padding(4)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.lg)
                            .stroke(AppColors.surfaceBorder, lineWidth: 1)
                    )
            )

            // Live preview — shows exactly what changes
            VStack(spacing: 0) {
                displayModePreviewRow(
                    label: "Today",
                    traditional: "Ekadashi",
                    universal: "Day 11"
                )
                Divider().background(AppColors.surfaceBorder)
                displayModePreviewRow(
                    label: "Phase",
                    traditional: "Shukla Paksha",
                    universal: "Waxing Moon"
                )
                Divider().background(AppColors.surfaceBorder)
                displayModePreviewRow(
                    label: "Fast",
                    traditional: "Ekadashi Vrat",
                    universal: "Lunar Day 11 Fast"
                )
                Divider().background(AppColors.surfaceBorder)
                displayModePreviewRow(
                    label: "Deity",
                    traditional: "Lord Vishnu",
                    universal: "Preservation & Balance"
                )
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
    }

    private func displayModePreviewRow(label: String, traditional: String, universal: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: AppFontSize.xs))
                .foregroundStyle(AppColors.textTertiary)
                .frame(width: 52, alignment: .leading)

            Spacer()

            Text(appState.displayMode == .traditional ? traditional : universal)
                .font(.system(size: AppFontSize.sm, weight: .semibold))
                .foregroundStyle(AppColors.gold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .animation(.easeInOut(duration: 0.2), value: appState.displayMode)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
    }

    // MARK: - Settings
    private var settingsSection: some View {
        VStack(spacing: AppSpacing.md) {
            // Region
            VStack(spacing: 0) {
                quickLinkRow(
                    icon: "mappin.circle.fill",
                    color: AppColors.satyanarayan,
                    title: "Hindu Region",
                    action: { showRegion = true }
                )
            }
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surface)
                    .overlay(RoundedRectangle(cornerRadius: AppRadius.lg).stroke(AppColors.surfaceBorder, lineWidth: 1))
            )

            // Display Mode toggle
            displayModeSection

            if !appState.isPremium {
                Button(action: { showPremium = true }) {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(AppColors.gold)
                        Text("Upgrade to Vrata Pro")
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
            
            HStack {
                Text("Vrata")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
                Spacer()
                Text("v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                    .font(.system(size: AppFontSize.xs))
                    .foregroundStyle(AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.md)
        }
    }
}

// MARK: - Calendar Share Sheet

private struct CalendarShareSheet: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ProfileView()
        .environment(AppState())
}
