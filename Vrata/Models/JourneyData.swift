import SwiftUI

// MARK: - Badge Rarity

enum BadgeRarity: String, CaseIterable {
    case common    = "Common"
    case rare      = "Rare"
    case epic      = "Epic"
    case legendary = "Legendary"

    var color: Color {
        switch self {
        case .common:    return AppColors.textSecondary
        case .rare:      return Color(hex: "#60A5FA")
        case .epic:      return Color(hex: "#A78BFA")
        case .legendary: return AppColors.gold
        }
    }

    var borderOpacity: Double {
        switch self {
        case .common: return 0.15
        case .rare:   return 0.30
        case .epic:   return 0.45
        case .legendary: return 0.70
        }
    }
}

// MARK: - Badge

struct Badge: Identifiable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let rarity: BadgeRarity
    var isEarned: Bool

    static let allBadges: [Badge] = [
        // ── COMMON ──────────────────────────────────────────────────
        Badge(id: "first_fast",     name: "Prathamavrat",   description: "Complete your first fast",             icon: "star.fill",               rarity: .common,    isEarned: false),
        Badge(id: "first_water",    name: "Jala Bhakta",    description: "Log water during a fast",              icon: "drop.fill",               rarity: .common,    isEarned: false),
        Badge(id: "first_ekadashi", name: "Hari Priya",     description: "Complete your first Ekadashi",         icon: "moon.fill",               rarity: .common,    isEarned: false),
        Badge(id: "first_purnima",  name: "Chandra Vrata",  description: "Complete your first Purnima fast",     icon: "moon.circle.fill",        rarity: .common,    isEarned: false),
        Badge(id: "50_points",      name: "Upasaka",        description: "Earn 50 Sadhana Points",               icon: "trophy.fill",             rarity: .common,    isEarned: false),
        Badge(id: "3_streak",       name: "Nishchaya",      description: "3 consecutive pakshas — resolve forms", icon: "flame.fill",             rarity: .common,    isEarned: false),

        // ── RARE ─────────────────────────────────────────────────────
        Badge(id: "7_streak",       name: "Dhira",          description: "7 consecutive pakshas fasted",         icon: "shield.fill",             rarity: .rare,      isEarned: false),
        Badge(id: "100_points",     name: "Prabuddha",      description: "Earn 100 Sadhana Points",              icon: "sun.max.fill",            rarity: .rare,      isEarned: false),
        Badge(id: "5_ekadashi",     name: "Haribhakta",     description: "Complete 5 Ekadashi fasts",            icon: "cross.fill",              rarity: .rare,      isEarned: false),
        Badge(id: "5_purnima",      name: "Chandrabhakta",  description: "Complete 5 Purnima fasts",             icon: "moon.haze.fill",          rarity: .rare,      isEarned: false),
        Badge(id: "5_types",        name: "Vratacharya",    description: "Observe 5 different fasting types",    icon: "square.grid.2x2.fill",    rarity: .rare,      isEarned: false),
        Badge(id: "water_8",        name: "Jala Yogi",      description: "Log 8 glasses in a single fast",       icon: "drop.circle.fill",        rarity: .rare,      isEarned: false),
        Badge(id: "16h_fast",       name: "Laghana Siddha", description: "Complete a 16-hour fast",              icon: "bolt.fill",               rarity: .rare,      isEarned: false),

        // ── EPIC ──────────────────────────────────────────────────────
        Badge(id: "15_streak",      name: "Nishtha",        description: "15 pakshas — deep unwavering resolve", icon: "eye.fill",                rarity: .epic,      isEarned: false),
        Badge(id: "500_points",     name: "Maha Upasaka",   description: "Earn 500 Sadhana Points",              icon: "crown.fill",              rarity: .epic,      isEarned: false),
        Badge(id: "all_types",      name: "Sarvavratin",    description: "Observe every fasting type",           icon: "diamond.fill",            rarity: .epic,      isEarned: false),
        Badge(id: "10_sacred",      name: "Shuchichitta",   description: "10 sacred-day fasts observed",         icon: "heart.fill",              rarity: .epic,      isEarned: false),
        Badge(id: "24h_fast",       name: "Purna Tapasvi",  description: "Complete a full 24-hour fast",         icon: "moon.stars.fill",         rarity: .epic,      isEarned: false),
        Badge(id: "12_ekadashi",    name: "Ekadashi Nishtha", description: "12 Ekadashis — one lunar year",      icon: "calendar.badge.checkmark",rarity: .epic,      isEarned: false),

        // ── LEGENDARY ─────────────────────────────────────────────────
        Badge(id: "30_streak",      name: "Maha Tapasvi",   description: "30 consecutive pakshas — unyielding", icon: "bolt.circle.fill",        rarity: .legendary, isEarned: false),
        Badge(id: "1000_points",    name: "Siddha",         description: "Earn 1000 Sadhana Points",             icon: "sparkles",                rarity: .legendary, isEarned: false),
        Badge(id: "108_fasts",      name: "Sanatani",       description: "108 total fasts — the sacred number",  icon: "infinity",                rarity: .legendary, isEarned: false),
        Badge(id: "36h_fast",       name: "Rishi Tapas",    description: "Complete a 36-hour fast",              icon: "sparkle",                 rarity: .legendary, isEarned: false),
        Badge(id: "24_ekadashi",    name: "Vaishnava Ratna",description: "24 Ekadashis — a full solar year",     icon: "seal.fill",               rarity: .legendary, isEarned: false),
        Badge(id: "5000_points",    name: "Brahmarishi",    description: "5000 Sadhana Points — wisdom incarnate", icon: "star.circle.fill",      rarity: .legendary, isEarned: false),
    ]
}

// MARK: - UserStats

struct UserStats {
    var totalFasts: Int
    var totalPoints: Int
    var currentStreak: Int
    var longestStreak: Int
    var ekadashiCount: Int
    var purnimaCount: Int
    var amavasyaCount: Int
    var sacredDayFasts: Int
    var level: Int
    var levelName: String
    var nextLevelPoints: Int
    var earnedBadges: [String]
    var triedFastTypes: Set<String>
    var lastFastDate: Date?
    var longestFastSeconds: Int
    var waterGlassesLifetime: Int

    var levelProgress: Double {
        let cur = LevelInfo.levels.last { $0.minPoints <= totalPoints } ?? LevelInfo.levels[0]
        guard let nxt = LevelInfo.levels.first(where: { $0.minPoints > totalPoints }) else { return 1.0 }
        let range = Double(nxt.minPoints - cur.minPoints)
        guard range > 0 else { return 1.0 }
        return min(Double(totalPoints - cur.minPoints) / range, 1.0)
    }

    var levelSubtitle: String {
        LevelInfo.levels.first(where: { $0.level == level })?.subtitle ?? ""
    }

    mutating func refreshLevel() {
        let matched = LevelInfo.levels.last { $0.minPoints <= totalPoints } ?? LevelInfo.levels[0]
        level = matched.level
        levelName = matched.name
        nextLevelPoints = LevelInfo.levels.first { $0.minPoints > totalPoints }?.minPoints ?? matched.minPoints
    }

    mutating func refreshBadges() {
        func award(_ id: String) { if !earnedBadges.contains(id) { earnedBadges.append(id) } }

        // Common
        if totalFasts >= 1       { award("first_fast") }
        if ekadashiCount >= 1    { award("first_ekadashi") }
        if purnimaCount >= 1     { award("first_purnima") }
        if totalPoints >= 50     { award("50_points") }
        if currentStreak >= 3    { award("3_streak") }

        // Rare
        if currentStreak >= 7    { award("7_streak") }
        if totalPoints >= 100    { award("100_points") }
        if ekadashiCount >= 5    { award("5_ekadashi") }
        if purnimaCount >= 5     { award("5_purnima") }
        if triedFastTypes.count >= 5 { award("5_types") }
        if longestFastSeconds >= 16 * 3600 { award("16h_fast") }

        // Epic
        if currentStreak >= 15   { award("15_streak") }
        if totalPoints >= 500    { award("500_points") }
        if triedFastTypes.count >= FastingType.allTypes.count { award("all_types") }
        if sacredDayFasts >= 10  { award("10_sacred") }
        if longestFastSeconds >= 24 * 3600 { award("24h_fast") }
        if ekadashiCount >= 12   { award("12_ekadashi") }

        // Legendary
        if currentStreak >= 30   { award("30_streak") }
        if totalPoints >= 1000   { award("1000_points") }
        if totalFasts >= 108     { award("108_fasts") }
        if longestFastSeconds >= 36 * 3600 { award("36h_fast") }
        if ekadashiCount >= 24   { award("24_ekadashi") }
        if totalPoints >= 5000   { award("5000_points") }
        // first_water and water_8 are awarded in AppState.addWaterGlass()
    }

    static let sample = UserStats(
        totalFasts: 0, totalPoints: 0, currentStreak: 0, longestStreak: 0,
        ekadashiCount: 0, purnimaCount: 0, amavasyaCount: 0, sacredDayFasts: 0,
        level: 1, levelName: "Seeker", nextLevelPoints: 50,
        earnedBadges: [], triedFastTypes: [], lastFastDate: nil,
        longestFastSeconds: 0, waterGlassesLifetime: 0
    )
}

// MARK: - Level Definitions (10 tiers)

struct LevelInfo {
    let level: Int
    let name: String
    let minPoints: Int
    let subtitle: String

    static let levels: [LevelInfo] = [
        LevelInfo(level: 1,  name: "Seeker",       minPoints: 0,    subtitle: "Beginning the path"),
        LevelInfo(level: 2,  name: "Devotee",      minPoints: 50,   subtitle: "Committed to practice"),
        LevelInfo(level: 3,  name: "Practitioner", minPoints: 150,  subtitle: "Building the inner life"),
        LevelInfo(level: 4,  name: "Ascetic",      minPoints: 300,  subtitle: "Embracing austerity"),
        LevelInfo(level: 5,  name: "Sage",         minPoints: 500,  subtitle: "Growing in wisdom"),
        LevelInfo(level: 6,  name: "Mystic",       minPoints: 800,  subtitle: "Beyond the surface"),
        LevelInfo(level: 7,  name: "Adept",        minPoints: 1200, subtitle: "Skilled and refined"),
        LevelInfo(level: 8,  name: "Seer",         minPoints: 2000, subtitle: "Perceiving truth directly"),
        LevelInfo(level: 9,  name: "Elder",        minPoints: 3500, subtitle: "Seasoned in practice"),
        LevelInfo(level: 10, name: "Master",       minPoints: 6000, subtitle: "Fully accomplished"),
    ]
}
