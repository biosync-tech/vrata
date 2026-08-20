import SwiftUI
import SwiftData
import StoreKit
import Observation
import ActivityKit
import AppIntents

@Observable
class AppState {
    var storeManager = StoreManager()
    let locationManager = LocationManager()
    var notificationService = NotificationService()
    let healthKitService = HealthKitService()
    var selectedTab: Int = 0
    /// Set by StartFastIntent when launched from Siri — TimerView reads this to pre-select a fast type.
    var intentFastTypeId: String? = nil

    /// User's preferred Hindu region. Determines which festivals are shown
    /// and how they are named (e.g., Ugadi vs Gudi Padwa vs Nav Samvatsar).
    var selectedRegion: HinduRegion = .panIndia

    /// Display mode: Traditional (Sanskrit/Vedic terms) or Universal (secular language)
    var displayMode: DisplayMode = DisplayMode.load() {
        didSet { displayMode.save() }
    }
    
    var isPremium: Bool {
        storeManager.isPremium
    }
    
    // Tithi data
    var tithiData: TithiData = .sample
    var dietaryRules: DietaryRules = .regularDay
    var solarData: SolarData = .sample
    var upcomingEvents: [UpcomingEvent] = UpcomingEvent.sampleEvents
    
    // Loading state
    var isLoadingPanchang: Bool = true
    private var lastCalculationDate: String = ""
    private var lastCalculationTime: Date = .distantPast
    
    // User stats (loaded from SwiftData on launch)
    var userStats: UserStats = .sample

    // Gamification state
    var pendingLevelUp: Bool = false
    var pendingLevelName: String = ""
    var pendingLevelSubtitle: String = ""
    var newlyEarnedBadgeId: String? = nil
    var dailyChallenges: [DailyChallenge] = []

    // Active fast
    var activeFast: FastingType? = nil
    var fastStartTime: Date? = nil
    var fastElapsedSeconds: Int = 0 {
        didSet {
            guard activeFast != nil else { return }
            let currentPhase = metabolicPhase
            if currentPhase != _lastLiveActivityPhase {
                _lastLiveActivityPhase = currentPhase
                FastingActivityService.shared.updateActivity(
                    phase: currentPhase,
                    progress: fastProgress
                )
            }
        }
    }
    private var _lastLiveActivityPhase: MetabolicPhase = .fed

    // Hydration tracking
    var waterGlasses: Int = 0 {
        didSet { if activeFast != nil { ActiveFastStore.saveWaterCount(waterGlasses) } }
    }
    
    // Health profile (persisted in UserDefaults)
    var healthProfile: HealthProfile = HealthProfile.load()
    
    // SwiftData — container must be retained for context lifetime
    private var modelContainer: ModelContainer?
    var modelContext: ModelContext?
    
    // Computed
    var fastProgress: Double {
        guard let fast = activeFast else { return 0 }
        let totalSeconds = Double(fast.durationHours * 3600)
        return min(Double(fastElapsedSeconds) / totalSeconds, 1.0)
    }
    
    var metabolicPhase: MetabolicPhase {
        let hours = Double(fastElapsedSeconds) / 3600.0
        switch hours {
        case 0..<4: return .fed
        case 4..<12: return .earlyFast
        case 12..<18: return .fatBurning
        case 18..<24: return .ketosis
        case 24..<36: return .deepKetosis
        default: return .autophagy
        }
    }
    
    // MARK: - SwiftData Persistence
    
    /// Initialize the SwiftData container and context.
    func setupPersistence() {
        guard modelContainer == nil else { return }
        do {
            let container = try ModelContainer(for: FastingRecord.self, UserProfile.self)
            modelContainer = container
            modelContext = container.mainContext
        } catch {
            // SwiftData init failed — app works without persistence
        }
    }
    
    /// Load user stats from SwiftData on launch.
    func loadUserStats() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<UserProfile>()
        if let profile = try? context.fetch(descriptor).first {
            userStats = profile.toUserStats()
        }
    }
    
    /// Save current userStats to SwiftData.
    func saveUserStats() {
        guard let context = modelContext else { return }
        let descriptor = FetchDescriptor<UserProfile>()
        let profile: UserProfile
        if let existing = try? context.fetch(descriptor).first {
            profile = existing
        } else {
            profile = UserProfile()
            context.insert(profile)
        }
        profile.apply(from: userStats)
        try? context.save()
        // Push updated stats to widget
        WidgetDataStore.saveUserStats(
            currentStreak: userStats.currentStreak,
            totalFasts: userStats.totalFasts,
            levelName: userStats.levelName
        )
    }
    
    /// Restore an active fast from UserDefaults (survives app kill).
    func restoreActiveFast() {
        guard let saved = ActiveFastStore.load() else { return }
        if let fastType = FastingType.allTypes.first(where: { $0.id == saved.fastTypeId }) {
            activeFast = fastType
            fastStartTime = saved.startTime
            waterGlasses = saved.waterGlasses
            fastElapsedSeconds = Int(Date().timeIntervalSince(saved.startTime))
        }
    }
    
    // MARK: - Hydration

    func addWaterGlass() {
        waterGlasses += 1
        ActiveFastStore.saveWaterCount(waterGlasses)
        userStats.waterGlassesLifetime += 1

        // Badge: first water glass ever
        if userStats.waterGlassesLifetime == 1 {
            userStats.earnedBadges.append("first_water")
            newlyEarnedBadgeId = "first_water"
        }
        // Badge: 8 glasses in a single fast
        if waterGlasses >= 8 && !userStats.earnedBadges.contains("water_8") {
            userStats.earnedBadges.append("water_8")
            newlyEarnedBadgeId = "water_8"
        }
        // Auto-complete hydration daily challenge
        if waterGlasses >= 8 {
            completeDailyChallenge(type: .logWater)
        }
    }

    // MARK: - Daily Challenges

    func loadDailyChallenges() {
        dailyChallenges = DailyChallengeStore.loadOrGenerate(isFastingDay: tithiData.isFastingDay)
    }

    func completeDailyChallenge(type: DailyChallengeType) {
        guard let idx = dailyChallenges.firstIndex(where: { $0.type == type && !$0.isCompleted }) else { return }
        dailyChallenges[idx].isCompleted = true
        let reward = dailyChallenges[idx].spReward
        userStats.totalPoints += reward
        userStats.refreshLevel()
        DailyChallengeStore.markCompleted(id: dailyChallenges[idx].id)
        saveUserStats()
    }

    func markChallengeCompleted(id: String) {
        guard let idx = dailyChallenges.firstIndex(where: { $0.id == id && !$0.isCompleted }) else { return }
        dailyChallenges[idx].isCompleted = true
        let reward = dailyChallenges[idx].spReward
        userStats.totalPoints += reward
        userStats.refreshLevel()
        DailyChallengeStore.markCompleted(id: id)
        saveUserStats()
    }
    
    // MARK: - Panchang Calculation
    
    /// Load panchang data using current location.
    @MainActor
    func loadPanchangData() async {
        isLoadingPanchang = true
        
        let result = await PanchangService.calculateToday(
            latitude: locationManager.latitude,
            longitude: locationManager.longitude,
            region: selectedRegion
        )
        
        tithiData = result.tithiData
        solarData = result.solarData
        dietaryRules = result.dietaryRules
        upcomingEvents = result.upcomingEvents
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        lastCalculationDate = formatter.string(from: Date())
        lastCalculationTime = Date()
        
        isLoadingPanchang = false

        // Update widget data
        WidgetDataStore.saveTithiData(
            tithiNumber: tithiData.tithiNumber,
            tithiName: tithiData.tithiName,
            paksha: tithiData.paksha,
            moonIllumination: tithiData.moonIllumination,
            hoursToNextTithi: tithiData.hoursToNextTithi,
            nextTithiName: tithiData.nextTithiName,
            isFastingDay: tithiData.isFastingDay,
            fastingType: tithiData.fastingType,
            festivalName: tithiData.festivalName,
            lunarMonthName: tithiData.lunarMonthName,
            contemplation: tithiData.contemplation
        )
        if let nextEvent = upcomingEvents.first(where: { $0.daysAway > 0 }) {
            WidgetDataStore.saveNextSacredDay(
                name: nextEvent.festivalName ?? nextEvent.tithiName,
                date: nextEvent.date,
                daysAway: nextEvent.daysAway,
                tithiNumber: nextEvent.tithiNumber
            )
        }
        WidgetDataStore.saveFastState(
            active: activeFast != nil,
            typeName: activeFast?.name,
            startTime: fastStartTime,
            durationHours: activeFast?.durationHours
        )
        WidgetDataStore.reloadWidgets()

        notificationService.scheduleNotifications(for: upcomingEvents)
    }
    
    /// Refresh if the day has changed since last calculation.
    @MainActor
    func refreshIfNeeded() async {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: Date())
        
        let hoursSinceLast = Date().timeIntervalSince(lastCalculationTime) / 3600
        if today != lastCalculationDate || hoursSinceLast > 2 {
            await loadPanchangData()
        }
    }
    
    func startFast(_ type: FastingType) {
        let now = Date()
        activeFast = type
        fastStartTime = now
        fastElapsedSeconds = 0
        waterGlasses = 0
        // All three stores use the same timestamp — widget and app timer stay in sync.
        ActiveFastStore.save(fastTypeId: type.id, startTime: now, waterGlasses: 0)
        WidgetDataStore.saveFastState(active: true, typeName: type.name, startTime: now, durationHours: type.durationHours)
        WidgetDataStore.reloadWidgets()
        notificationService.scheduleFastMilestoneNotifications(fastStartTime: now)
        _lastLiveActivityPhase = .fed
        FastingActivityService.shared.startActivity(fast: type, startTime: now)
    }
    
    func stopFast() {
        guard let fast = activeFast, let startTime = fastStartTime else { return }

        let today = Calendar.current.startOfDay(for: Date())
        let durationSeconds = Int(Date().timeIntervalSince(startTime))
        let isSacredDay = tithiData.festivalName != nil
        let isFirstEver = userStats.totalFasts == 0

        // --- Enhanced Sadhana Points ---
        let points = SadhanaPoints.calculate(
            fast: fast,
            durationSeconds: durationSeconds,
            isSacredDay: isSacredDay,
            currentStreak: userStats.currentStreak,
            waterGlasses: waterGlasses,
            isFirstEver: isFirstEver
        )
        let previousLevel = userStats.level
        userStats.totalPoints += points
        userStats.totalFasts += 1

        // --- Longest fast tracking ---
        userStats.longestFastSeconds = max(userStats.longestFastSeconds, durationSeconds)

        // --- Streak (paksha-based: gap ≤ 16 days keeps streak alive) ---
        if let lastDate = userStats.lastFastDate {
            let lastDay = Calendar.current.startOfDay(for: lastDate)
            let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0
            if daysBetween == 0 {
                // Same day — don't double-count streak
            } else if daysBetween <= 16 {
                userStats.currentStreak += 1
            } else {
                userStats.currentStreak = 1
            }
        } else {
            userStats.currentStreak = 1
        }
        userStats.longestStreak = max(userStats.longestStreak, userStats.currentStreak)
        userStats.lastFastDate = Date()

        // --- Sacred day tracking ---
        if isSacredDay { userStats.sacredDayFasts += 1 }
        switch fast.id {
        case "ekadashi": userStats.ekadashiCount += 1
        case "purnima":  userStats.purnimaCount += 1
        case "amavasya": userStats.amavasyaCount += 1
        default: break
        }

        // --- Fasting type variety ---
        userStats.triedFastTypes.insert(fast.id)

        // --- Level up (detect before and after) ---
        userStats.refreshLevel()
        if userStats.level > previousLevel {
            pendingLevelName = userStats.levelName
            pendingLevelSubtitle = userStats.levelSubtitle
            pendingLevelUp = true
        }

        // --- Badges ---
        let badgesBefore = Set(userStats.earnedBadges)
        userStats.refreshBadges()
        let newBadge = userStats.earnedBadges.first { !badgesBefore.contains($0) }
        if newBadge != nil { newlyEarnedBadgeId = newBadge }

        // --- Auto-complete fasting daily challenge ---
        completeDailyChallenge(type: isSacredDay ? .sacredDay : .completeFast)
        
        // --- Save fasting record to SwiftData ---
        if let context = modelContext {
            let record = FastingRecord(
                fastingType: fast.id,
                startDate: startTime,
                endDate: Date(),
                durationSeconds: durationSeconds,
                pointsEarned: points,
                wasSacredDay: isSacredDay,
                metabolicPhaseReached: metabolicPhase.rawValue,
                waterGlasses: waterGlasses
            )
            context.insert(record)
            try? context.save()
        }
        
        // --- Persist user stats ---
        saveUserStats()
        
        // --- Write water to HealthKit ---
        if waterGlasses > 0 {
            Task {
                await healthKitService.saveFastingWater(glasses: waterGlasses, date: Date())
            }
        }
        
        // --- Request review after 3rd completed fast ---
        if userStats.totalFasts == 3 {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(1.5))
                if let scene = UIApplication.shared.connectedScenes
                    .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
                    AppStore.requestReview(in: scene)
                }
            }
        }

        // --- Cancel all fast-related notifications ---
        notificationService.cancelFastMilestoneNotifications()
        notificationService.cancelHydrationReminders()  // also called from TimerView, safe to double-cancel

        // --- Clear active fast persistence ---
        ActiveFastStore.clear()

        // --- End Live Activity ---
        FastingActivityService.shared.endActivity()

        // --- Donate to Siri — learns fasting habits for proactive suggestions ---
        Task {
            _ = try? await IntentDonationManager.shared.donate(intent: StartFastIntent())
        }

        // --- Update widget ---
        WidgetDataStore.saveFastState(active: false, typeName: nil, startTime: nil, durationHours: nil)
        WidgetDataStore.reloadWidgets()

        // --- Reset fast state ---
        activeFast = nil
        fastStartTime = nil
        fastElapsedSeconds = 0
        waterGlasses = 0
    }
    
    // MARK: - Lunar Calendar Helpers

    /// Returns approximate calendar dates of recent Purnima (tithi 15) and Amavasya (tithi 30)
    /// within the last `lookback` days, using the current known tithi as an anchor.
    /// Accuracy ~±1 day — sufficient for sleep correlation analysis.
    func recentLunarSpecialDates(lookback: Int = 35) -> [Date] {
        guard tithiData.tithiNumber > 0 else { return [] }
        let daysPerTithi = 29.53 / 30.0
        let today = Calendar.current.startOfDay(for: Date())
        var dates: [Date] = []

        for specialTithi in [15, 30] {
            let tithisBack = Double((tithiData.tithiNumber - specialTithi + 30) % 30)
            var daysBack = tithisBack * daysPerTithi
            while daysBack <= Double(lookback) {
                if let date = Calendar.current.date(byAdding: .day, value: -Int(daysBack.rounded()), to: today) {
                    dates.append(Calendar.current.startOfDay(for: date))
                }
                daysBack += 29.53
            }
        }
        return dates
    }

    // MARK: - Fasting History Helpers

    func fetchFastingRecords() -> [FastingRecord] {
        guard let context = modelContext else { return [] }
        var descriptor = FetchDescriptor<FastingRecord>(
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        descriptor.fetchLimit = 200
        return (try? context.fetch(descriptor)) ?? []
    }
}

enum MetabolicPhase: String, CaseIterable {
    case fed = "Fed State"
    case earlyFast = "Early Fasting"
    case fatBurning = "Fat Burning"
    case ketosis = "Ketosis"
    case deepKetosis = "Deep Ketosis"
    case autophagy = "Autophagy"

    /// Brief summary shown in the card header.
    var description: String {
        switch self {
        case .fed: return "Glucose is your primary fuel"
        case .earlyFast: return "Glycogen stores depleting"
        case .fatBurning: return "Body switches to fat oxidation"
        case .ketosis: return "Ketone bodies fueling the brain"
        case .deepKetosis: return "Cellular recycling accelerates"
        case .autophagy: return "Deep cellular renewal underway"
        }
    }

    /// Detailed, scientifically sourced explanation (premium content).
    var detail: String {
        switch self {
        case .fed:
            return "Insulin rises to shuttle glucose into cells. Nutrients from your last meal are being absorbed and stored as glycogen in liver and muscle."
        case .earlyFast:
            return "Insulin drops and your liver begins breaking down glycogen (glycogenolysis) to maintain blood glucose. Glucagon rises, signaling the shift away from storage."
        case .fatBurning:
            return "Liver glycogen is largely depleted. Adipose tissue releases fatty acids via lipolysis. The liver converts these into ketone bodies — an efficient alternative fuel."
        case .ketosis:
            return "Blood ketone levels (beta-hydroxybutyrate) rise significantly. Your brain begins using ketones for up to 75% of its energy needs, often reported as improved mental clarity."
        case .deepKetosis:
            return "Sustained low insulin suppresses mTOR, activating autophagy — your cells' recycling system that degrades damaged proteins and organelles. Growth hormone rises to preserve lean mass."
        case .autophagy:
            return "Autophagy is now fully engaged. Cells are actively clearing misfolded proteins and damaged mitochondria. AMPK activation promotes mitochondrial biogenesis — the creation of new, efficient mitochondria."
        }
    }

    /// Peer-reviewed source for the phase description.
    var citation: String {
        switch self {
        case .fed:
            return "Cahill, Fuel Metabolism in Starvation, Annual Review of Nutrition, 2006"
        case .earlyFast:
            return "Cahill, Fuel Metabolism in Starvation, Annual Review of Nutrition, 2006"
        case .fatBurning:
            return "Anton et al., Flipping the Metabolic Switch, Obesity, 2018"
        case .ketosis:
            return "de Cabo & Mattson, Effects of Intermittent Fasting, NEJM, 2019"
        case .deepKetosis:
            return "Longo & Mattson, Fasting: Molecular Mechanisms, Cell Metabolism, 2014"
        case .autophagy:
            return "Bagherniya et al., The Effect of Fasting on Autophagy, Nutrition Reviews, 2018"
        }
    }

    /// Vedic parallel — bridging ancient wisdom with modern metabolic science.
    /// Sanskrit term + translation + source text.
    var vedicParallel: (sanskrit: String, meaning: String, source: String) {
        switch self {
        case .fed:
            return (
                "अन्नं ब्रह्म",
                "Food is sacred. The Upanishads teach that nourishment sustains not just the body, but awareness itself.",
                "Taittiriya Upanishad 3.2"
            )
        case .earlyFast:
            return (
                "लङ्घनं परमौषधम्",
                "Fasting is the supreme medicine. Charaka Samhita describes Ama — undigested metabolic residue — as the root of all disease. As glycogen depletes in the first 4–12 hours, the body begins the langhana (lightening) process that starts clearing this Ama.",
                "Charaka Samhita, Sutrasthana 22.36"
            )
        case .fatBurning:
            return (
                "अग्निर्दीप्यते",
                "The digestive fire (Agni) is rekindled. Ayurveda holds that Agni weakens progressively from lunar day 10 to 15 — which is precisely why Ekadashi (day 11) is the prescribed fast. At this phase, lipolysis mirrors what the tradition calls burning Ama through rekindled Agni.",
                "Ashtanga Hridaya, Sutrasthana 8.33"
            )
        case .ketosis:
            return (
                "सत्त्वं शुद्ध्यति",
                "The mind clarifies. The Gita describes sattva as clarity and lightness — the same mental sharpness ketones provide to the brain.",
                "Bhagavad Gita 14.6"
            )
        case .deepKetosis:
            return (
                "तपसा चीयते ब्रह्म",
                "Through tapas (austerity), inner power grows. The cellular cleanup of autophagy mirrors the Vedic concept of tapas — purification through disciplined restraint.",
                "Mundaka Upanishad 1.2.11"
            )
        case .autophagy:
            return (
                "शरीरं यद्यन्त्रम्",
                "The body is a divine instrument. Deep autophagy renews its machinery — what the Yoga Sutras call shodhana, the purification that precedes transformation.",
                "Yoga Sutras 2.43"
            )
        }
    }

    /// Hour range label shown in the timeline.
    var hourRange: String {
        switch self {
        case .fed: return "0 – 4h"
        case .earlyFast: return "4 – 12h"
        case .fatBurning: return "12 – 18h"
        case .ketosis: return "18 – 24h"
        case .deepKetosis: return "24 – 36h"
        case .autophagy: return "36h+"
        }
    }

    /// The start hour for this phase.
    var startHour: Double {
        switch self {
        case .fed: return 0
        case .earlyFast: return 4
        case .fatBurning: return 12
        case .ketosis: return 18
        case .deepKetosis: return 24
        case .autophagy: return 36
        }
    }

    var icon: String {
        switch self {
        case .fed: return "fork.knife"
        case .earlyFast: return "hourglass"
        case .fatBurning: return "flame"
        case .ketosis: return "bolt"
        case .deepKetosis: return "bolt.fill"
        case .autophagy: return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .fed: return AppColors.success
        case .earlyFast: return AppColors.purnima
        case .fatBurning: return AppColors.satyanarayan
        case .ketosis: return AppColors.ekadashi
        case .deepKetosis: return AppColors.amavasya
        case .autophagy: return AppColors.gold
        }
    }
}
