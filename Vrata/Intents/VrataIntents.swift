import AppIntents
import Foundation

// MARK: - TithiEntity
// Exposes today's lunar data to Spotlight and Apple Intelligence as a first-class searchable entity.

struct TithiEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("Tithi", comment: "Lunar day entity")
    )
    static var defaultQuery = TithiEntityQuery()

    let id: String            // ISO date "yyyy-MM-dd" — one entity per calendar day
    let tithiName: String
    let paksha: String
    let lunarMonthName: String
    let isFastingDay: Bool
    let fastingType: String?
    let festivalName: String?
    let moonIllumination: Double
    let contemplation: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: LocalizedStringResource(stringLiteral: tithiName),
            subtitle: LocalizedStringResource(stringLiteral: "\(paksha) Paksha · \(lunarMonthName)")
        )
    }

    init(from data: WidgetDataStore.WidgetData) {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        self.id = f.string(from: Date())
        self.tithiName = data.tithiName
        self.paksha = data.paksha
        self.lunarMonthName = data.lunarMonthName
        self.isFastingDay = data.isFastingDay
        self.fastingType = data.fastingType
        self.festivalName = data.festivalName
        self.moonIllumination = data.moonIllumination
        self.contemplation = data.contemplation
    }
}

struct TithiEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [TithiEntity] {
        let data = await MainActor.run { WidgetDataStore.load() }
        let entity = TithiEntity(from: data)
        return identifiers.contains(entity.id) ? [entity] : []
    }

    func suggestedEntities() async throws -> [TithiEntity] {
        let data = await MainActor.run { WidgetDataStore.load() }
        return [TithiEntity(from: data)]
    }
}

// MARK: - FastTypeEntity
// Exposes each fasting type so Siri can show a picker — "Start Ekadashi fast" works without disambiguation.

struct FastTypeEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(
        name: LocalizedStringResource("Fast Type", comment: "Hindu fasting type entity")
    )
    static var defaultQuery = FastTypeEntityQuery()

    let id: String
    let name: String
    let durationHours: Int

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: LocalizedStringResource(stringLiteral: name))
    }
}

struct FastTypeEntityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [FastTypeEntity] {
        let types = await MainActor.run { FastingType.allTypes }
        return types
            .filter { identifiers.contains($0.id) }
            .map { FastTypeEntity(id: $0.id, name: $0.name, durationHours: $0.durationHours) }
    }

    func suggestedEntities() async throws -> [FastTypeEntity] {
        let types = await MainActor.run { FastingType.allTypes }
        return types.map { FastTypeEntity(id: $0.id, name: $0.name, durationHours: $0.durationHours) }
    }
}

// MARK: - Intent 1: Today's Tithi

struct GetTodaysTithiIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Today's Tithi"
    static let description = IntentDescription("Check today's lunar day, paksha, and fasting status.")

    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<TithiEntity> {
        let data = await MainActor.run { WidgetDataStore.load() }
        let entity = TithiEntity(from: data)

        var speech = "Today is \(data.tithiName) in \(data.paksha) Paksha, month of \(data.lunarMonthName)."
        if let festival = data.festivalName {
            speech += " It's \(festival) — a sacred day."
        } else if data.isFastingDay {
            speech += " Today is a sacred fasting day."
        } else {
            speech += " No fast today."
        }

        return .result(value: entity, dialog: IntentDialog(stringLiteral: speech))
    }
}

// MARK: - Intent 2: Fasting Guidance

struct GetFastingGuidanceIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Fasting Guidance"
    static let description = IntentDescription("Find out what you can eat today based on the lunar calendar.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let data = await MainActor.run { WidgetDataStore.load() }

        guard data.isFastingDay else {
            return .result(dialog: IntentDialog(stringLiteral: "No vrat today. Follow a sattvic diet — fresh, light, nourishing foods."))
        }

        let rules = await MainActor.run {
            TithiCalculator.dietaryRules(
                forFastingType: data.fastingType,
                tithiNumber: data.tithiNumber,
                festivalName: data.festivalName
            )
        }

        let topAllowed = rules.allowed.prefix(3).joined(separator: ", ")
        let speech = "\(rules.title). You may eat \(topAllowed). \(rules.timing)"
        return .result(dialog: IntentDialog(stringLiteral: speech))
    }
}

// MARK: - Intent 3: Next Sacred Day

struct GetNextSacredDayIntent: AppIntent {
    static let title: LocalizedStringResource = "Next Sacred Day"
    static let description = IntentDescription("Find out when your next fasting day is.")

    @Parameter(title: "Fast Type", description: "Filter by a specific fasting type")
    var fastType: FastTypeEntity?

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let data = await MainActor.run { WidgetDataStore.load() }
        guard let name = data.nextSacredDayName, data.nextSacredDayDaysAway > 0 else {
            return .result(dialog: IntentDialog(stringLiteral: "Open Vrata to see upcoming sacred days."))
        }
        let days = data.nextSacredDayDaysAway
        let when = days == 1 ? "tomorrow" : "in \(days) days"
        return .result(dialog: IntentDialog(stringLiteral: "\(name) is \(when)."))
    }
}

// MARK: - Intent 4: Start Fast

struct StartFastIntent: AppIntent {
    static let title: LocalizedStringResource = "Start Fasting"
    static let description = IntentDescription("Open Vrata and begin tracking a fast.")
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Fast Type", description: "Which fast would you like to start?")
    var fastType: FastTypeEntity?

    func perform() async throws -> some IntentResult {
        // Signal to the app which fast to pre-select on launch
        if let type = fastType {
            UserDefaults.standard.set(type.id, forKey: "intent_startFastTypeId")
        }
        return .result()
    }
}

// MARK: - Intent 5: Fasting Streak

struct GetFastingStreakIntent: AppIntent {
    static let title: LocalizedStringResource = "My Fasting Streak"
    static let description = IntentDescription("Check your current fasting streak and spiritual level.")

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let data = await MainActor.run { WidgetDataStore.load() }
        let streakWord = data.currentStreak == 1 ? "fast" : "fasts"
        let speech = "You're a \(data.levelName) with a current streak of \(data.currentStreak) \(streakWord) and \(data.totalFasts) completed in total. Keep going."
        return .result(dialog: IntentDialog(stringLiteral: speech))
    }
}

// MARK: - App Shortcuts Provider
// Registers all spoken phrases with Siri and Apple Intelligence.
// Phrases must contain \(.applicationName) — Apple requires it for disambiguation.

struct VrataShortcuts: AppShortcutsProvider {
    @AppShortcutsBuilder
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: GetTodaysTithiIntent(),
            phrases: [
                "What's today's tithi in \(.applicationName)",
                "Today's lunar day in \(.applicationName)",
                "Check tithi in \(.applicationName)",
                "What paksha is it in \(.applicationName)"
            ],
            shortTitle: "Today's Tithi",
            systemImageName: "moonphase.waxing.gibbous"
        )
        AppShortcut(
            intent: GetFastingGuidanceIntent(),
            phrases: [
                "What can I eat today in \(.applicationName)",
                "Fasting guidance from \(.applicationName)",
                "Am I fasting today in \(.applicationName)",
                "What's allowed today in \(.applicationName)"
            ],
            shortTitle: "Fasting Guidance",
            systemImageName: "leaf"
        )
        AppShortcut(
            intent: GetNextSacredDayIntent(),
            phrases: [
                "When is the next sacred day in \(.applicationName)",
                "Next fasting day in \(.applicationName)",
                "Upcoming vrat in \(.applicationName)"
            ],
            shortTitle: "Next Sacred Day",
            systemImageName: "calendar"
        )
        AppShortcut(
            intent: StartFastIntent(),
            phrases: [
                "Start my fast in \(.applicationName)",
                "Begin fasting in \(.applicationName)",
                "Start vrat in \(.applicationName)"
            ],
            shortTitle: "Start Fast",
            systemImageName: "timer"
        )
        AppShortcut(
            intent: GetFastingStreakIntent(),
            phrases: [
                "My fasting streak in \(.applicationName)",
                "How am I doing in \(.applicationName)",
                "Fasting stats in \(.applicationName)"
            ],
            shortTitle: "My Streak",
            systemImageName: "flame"
        )
    }
}
