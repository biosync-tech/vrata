import SwiftUI
import Foundation

// MARK: - Fast Milestones
// Toasts shown at key physiological + spiritual thresholds during an active fast.

struct FastMilestone: Equatable {
    let hours: Double
    let icon: String
    let title: String
    let vedic: String
    let science: String
    let spBonus: Int
    let color: Color

    // Returns the milestone crossed when seconds move from `prev` to `curr`, or nil.
    static func check(previousSeconds: Int, currentSeconds: Int) -> FastMilestone? {
        for m in all {
            let ms = Int(m.hours * 3600)
            if previousSeconds < ms && currentSeconds >= ms { return m }
        }
        return nil
    }

    static let all: [FastMilestone] = [
        FastMilestone(
            hours: 4,
            icon: "hourglass.tophalf.filled",
            title: "Agni Rests",
            vedic: "लङ्घनं परमौषधम् — Fasting is the supreme medicine. Digestion pauses; the body begins to clear Ama.",
            science: "Insulin has dropped significantly. Your body is preparing to switch from glucose to fat as its primary fuel.",
            spBonus: 5,
            color: AppColors.purnima
        ),
        FastMilestone(
            hours: 8,
            icon: "flame",
            title: "Fat Burning Begins",
            vedic: "Agni (digestive fire) begins to rekindle. The ancient langhana (lightening) practice is working.",
            science: "Liver glycogen is nearly depleted. Lipolysis is active — your body is burning stored fat.",
            spBonus: 10,
            color: AppColors.satyanarayan
        ),
        FastMilestone(
            hours: 12,
            icon: "sparkle",
            title: "Sacred Threshold",
            vedic: "Ekadashi's gate opens at 12 hours. The Vishnu Purana prescribes this window as the purification threshold.",
            science: "Autophagy begins. Cells are actively recycling damaged proteins and organelles.",
            spBonus: 15,
            color: AppColors.ekadashi
        ),
        FastMilestone(
            hours: 16,
            icon: "bolt",
            title: "Ketosis Rising",
            vedic: "सत्त्वं शुद्ध्यति — Sattva rises. Rajas and Tamas dissolve as the fast deepens into clarity.",
            science: "Ketone levels are building rapidly. Mental clarity and focus typically peak in this 16–18h window.",
            spBonus: 20,
            color: AppColors.amavasya
        ),
        FastMilestone(
            hours: 18,
            icon: "moon.stars.fill",
            title: "Deep Tapas",
            vedic: "तपसा चीयते ब्रह्म — Through tapas, inner power grows. You now walk the path of the ancient rishis.",
            science: "Growth hormone surges to protect lean muscle. Ketosis is your dominant metabolic state.",
            spBonus: 25,
            color: AppColors.gold
        ),
        FastMilestone(
            hours: 24,
            icon: "crown.fill",
            title: "Purna Tapas",
            vedic: "One full day observed — Purna Tapas. Ojas (vital essence) deepens with each hour of continued practice.",
            science: "A complete autophagy cycle is finished. Your cellular machinery is measurably renewed.",
            spBonus: 30,
            color: AppColors.gold
        ),
        FastMilestone(
            hours: 36,
            icon: "sparkles",
            title: "Maha Tapasvi",
            vedic: "Ancient rishis fasted three days and nights before receiving Siddhi. You now stand in their lineage.",
            science: "Stem cell regeneration signals are rising. This is the frontier of therapeutic fasting research.",
            spBonus: 50,
            color: AppColors.success
        ),
    ]
}

// MARK: - Daily Challenges

enum DailyChallengeType: String, Codable {
    case completeFast
    case logWater
    case readWisdom
    case checkPanchang
    case sacredDay
}

struct DailyChallenge: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let spReward: Int
    let type: DailyChallengeType
    var isCompleted: Bool
}

enum DailyChallengeStore {
    private static let dataKey = "vrata_daily_challenges_v2"
    private static let dateKey = "vrata_daily_challenge_date_v2"

    static func loadOrGenerate(isFastingDay: Bool) -> [DailyChallenge] {
        let today = Calendar.current.startOfDay(for: Date())
        if let saved = UserDefaults.standard.object(forKey: dateKey) as? Date,
           Calendar.current.startOfDay(for: saved) == today,
           let data = UserDefaults.standard.data(forKey: dataKey),
           let challenges = try? JSONDecoder().decode([DailyChallenge].self, from: data) {
            return challenges
        }
        let fresh = generate(isFastingDay: isFastingDay)
        save(fresh)
        return fresh
    }

    static func save(_ challenges: [DailyChallenge]) {
        if let data = try? JSONEncoder().encode(challenges) {
            UserDefaults.standard.set(data, forKey: dataKey)
            UserDefaults.standard.set(Date(), forKey: dateKey)
        }
    }

    static func markCompleted(id: String) {
        guard let data = UserDefaults.standard.data(forKey: dataKey),
              var challenges = try? JSONDecoder().decode([DailyChallenge].self, from: data) else { return }
        for i in challenges.indices where challenges[i].id == id {
            challenges[i].isCompleted = true
        }
        save(challenges)
    }

    private static func generate(isFastingDay: Bool) -> [DailyChallenge] {
        let key = todayKey()
        var result: [DailyChallenge] = []

        // Primary challenge — always fasting-related
        if isFastingDay {
            result.append(DailyChallenge(
                id: "sacred_\(key)", title: "Complete Today's Sacred Fast",
                description: "Observe the vrat prescribed for today's tithi",
                icon: "moon.stars.fill", spReward: 30, type: .sacredDay, isCompleted: false))
        } else {
            result.append(DailyChallenge(
                id: "anyfst_\(key)", title: "Begin a Vrat Practice",
                description: "Start any fasting practice today",
                icon: "moon.fill", spReward: 20, type: .completeFast, isCompleted: false))
        }

        // Secondary challenge — rotates by day of week
        let weekday = Calendar.current.component(.weekday, from: Date())
        switch weekday % 3 {
        case 0:
            result.append(DailyChallenge(
                id: "water_\(key)", title: "Stay Hydrated",
                description: "Log 8 or more glasses during your fast",
                icon: "drop.fill", spReward: 10, type: .logWater, isCompleted: false))
        case 1:
            result.append(DailyChallenge(
                id: "vidya_\(key)", title: "Read a Wisdom Teaching",
                description: "Open Vidya and read one teaching entry",
                icon: "book.fill", spReward: 5, type: .readWisdom, isCompleted: false))
        default:
            result.append(DailyChallenge(
                id: "panch_\(key)", title: "Check Today's Panchang",
                description: "Review today's tithi and lunar alignment",
                icon: "moon.circle.fill", spReward: 5, type: .checkPanchang, isCompleted: false))
        }

        // Tertiary — intention setting (always present)
        result.append(DailyChallenge(
            id: "intent_\(key)", title: "Set a Fasting Intention",
            description: "Dedicate today's practice to something greater than yourself",
            icon: "heart.circle.fill", spReward: 5, type: .checkPanchang, isCompleted: false))

        return result
    }

    private static func todayKey() -> String {
        let df = DateFormatter(); df.dateFormat = "yyyyMMdd"
        return df.string(from: Date())
    }
}

// MARK: - Sadhana Points Calculator

struct SadhanaPoints {
    /// Calculate SP earned for a completed fast. All bonuses stack.
    static func calculate(
        fast: FastingType,
        durationSeconds: Int,
        isSacredDay: Bool,
        currentStreak: Int,
        waterGlasses: Int,
        isFirstEver: Bool
    ) -> Int {
        let hours = Double(durationSeconds) / 3600.0
        var sp = max(Int(hours * 10), 5)                          // 10 SP/hour, min 5
        if isSacredDay { sp = Int(Double(sp) * 1.5) }            // +50% sacred day bonus
        if durationSeconds >= fast.durationHours * 3600 { sp += 20 } // completion bonus
        sp += min(currentStreak * 5, 50)                          // streak bonus, capped at 50
        sp += min(waterGlasses, 10)                               // hydration (1 SP/glass, max 10)
        if isFirstEver { sp += 100 }                              // first-ever fast bonus
        return sp
    }
}
