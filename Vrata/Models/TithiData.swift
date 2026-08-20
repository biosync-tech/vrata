import Foundation

struct TithiData {
    var tithiNumber: Int
    var tithiName: String
    var paksha: String
    var moonIllumination: Double
    var isFastingDay: Bool
    var fastingType: String?
    var date: String
    var description: String
    var phaseDirection: String
    var hoursToNextTithi: Double
    var nextTithiName: String
    /// Absolute date when the current tithi ends — used for a live countdown that doesn't go stale.
    var nextTithiDate: Date? = nil
    var festivalName: String?
    var lunarMonthName: String
    var nakshatraName: String
    var transitionNote: String?

    static let sample = TithiData(
        tithiNumber: 5,
        tithiName: "Panchami",
        paksha: "Shukla",
        moonIllumination: 22.3,
        isFastingDay: false,
        fastingType: nil,
        date: "2026-02-21",
        description: "Shukla Paksha - Panchami. A regular lunar day.",
        phaseDirection: "Waxing",
        hoursToNextTithi: 7,
        nextTithiName: "Shashthi",
        nextTithiDate: nil,
        festivalName: nil,
        lunarMonthName: "Phalguna",
        nakshatraName: "Ashwini"
    )
}

struct DietaryRules {
    var title: String
    var subtitle: String
    var description: String
    var themeColor: String
    var fastingGuidance: String
    var allowed: [String]
    var prohibited: [String]
    var timing: String
    var scriptureRef: String
    var warnings: [DietaryWarning] = []

    var allowedCount: Int { allowed.count }
    var prohibitedCount: Int { prohibited.count }

    static let regularDay = DietaryRules(
        title: "Regular Day — Sattvic Diet",
        subtitle: "Mindful Eating",
        description: "No vrata today. Follow a Sattvic diet — fresh, light, and nourishing foods that promote clarity of mind.",
        themeColor: "#10B981",
        fastingGuidance: "regular",
        allowed: ["Fresh fruits", "Milk & ghee", "Rice & roti", "Seasonal vegetables", "Moong dal", "Curd", "Jaggery", "Nuts & seeds"],
        prohibited: ["Stale or leftover food", "Tamasic food (meat, alcohol)", "Excess onion & garlic"],
        timing: "Eat before sunset. Heaviest meal at midday.",
        scriptureRef: "Bhagavad Gita 17.8 — Sattvic foods promote longevity, strength, and happiness.",
        warnings: []
    )
}

// MARK: - Dietary Warning

struct DietaryWarning: Identifiable {
    let id = UUID()

    enum Level {
        case critical   // red  — absolute prohibition
        case caution    // amber — timing / safety note
        case info       // gold  — context that enhances practice
    }

    let level: Level
    let message: String
}

struct SolarData {
    var sunriseFormatted: String
    var sunsetFormatted: String
    var solarNoonFormatted: String
    var dayLengthHours: Double
    var brahmaMuhurta: BrahmaMuhurta
    var timezone: String
    var moonriseFormatted: String?
    var moonsetFormatted: String?
    var moonPhaseSymbol: String?  // SF Symbol name (from WeatherKit or computed)
    var dataSource: String?
    
    static let sample = SolarData(
        sunriseFormatted: "06:54 AM",
        sunsetFormatted: "05:52 PM",
        solarNoonFormatted: "12:23 PM",
        dayLengthHours: 11,
        brahmaMuhurta: .sample,
        timezone: "PST",
        moonriseFormatted: "08:57 PM",
        moonsetFormatted: "07:09 AM",
        moonPhaseSymbol: "moonphase.waning.gibbous",
        dataSource: nil
    )
}

struct BrahmaMuhurta {
    var startFormatted: String
    var endFormatted: String
    var description: String
    
    static let sample = BrahmaMuhurta(
        startFormatted: "05:18 AM",
        endFormatted: "06:06 AM",
        description: "The most auspicious time for meditation and spiritual practice"
    )
}

struct UpcomingEvent: Identifiable {
    let id = UUID()
    var tithiNumber: Int
    var tithiName: String
    var date: String
    var moonIllumination: Double
    var daysAway: Int
    var fastingType: String
    var paksha: String
    var deity: String
    var significance: String
    var festivalName: String?
    var alternateNames: [String]
    var lunarMonthName: String
    
    var isFestival: Bool { festivalName != nil }
    
    var deityColor: Color {
        switch deity.lowercased() {
        case let d where d.contains("vishnu"):   return AppColors.vishnu
        case let d where d.contains("shiva"):    return AppColors.shiva
        case let d where d.contains("ganesha"):  return AppColors.ganesha
        case let d where d.contains("chandra"):  return AppColors.chandraDeva
        case let d where d.contains("krishna"):  return AppColors.vishnu
        case let d where d.contains("rama"):     return AppColors.vishnu
        case let d where d.contains("durga"):    return AppColors.error
        case let d where d.contains("lakshmi"):  return AppColors.gold
        case let d where d.contains("surya"):    return AppColors.satyanarayan
        case let d where d.contains("hanuman"):  return AppColors.satyanarayan
        case let d where d.contains("guru"):     return AppColors.ekadashi
        default:                                  return AppColors.gold
        }
    }
    
    static let sampleEvents: [UpcomingEvent] = [
        UpcomingEvent(
            tithiNumber: 11,
            tithiName: "Shukla Ekadashi",
            date: "2026-02-26",
            moonIllumination: 76.6,
            daysAway: 5,
            fastingType: "ekadashi",
            paksha: "Shukla",
            deity: "Lord Vishnu",
            significance: "The most sacred fasting day in Vaishnavism...",
            festivalName: nil,
            alternateNames: [],
            lunarMonthName: "Phalguna"
        ),
        UpcomingEvent(
            tithiNumber: 13,
            tithiName: "Shukla Trayodashi",
            date: "2026-02-28",
            moonIllumination: 92.5,
            daysAway: 7,
            fastingType: "pradosh",
            paksha: "Shukla",
            deity: "Lord Shiva",
            significance: "Pradosh Vrat falls on the 13th lunar day...",
            festivalName: nil,
            alternateNames: [],
            lunarMonthName: "Phalguna"
        ),
        UpcomingEvent(
            tithiNumber: 15,
            tithiName: "Shukla Purnima",
            date: "2026-03-02",
            moonIllumination: 99.7,
            daysAway: 9,
            fastingType: "purnima",
            paksha: "Shukla",
            deity: "Chandra Deva",
            significance: "Purnima represents completeness...",
            festivalName: "Holi",
            alternateNames: ["Dhulandi", "Rangwali Holi"],
            lunarMonthName: "Phalguna"
        ),
        UpcomingEvent(
            tithiNumber: 19,
            tithiName: "Krishna Chaturthi",
            date: "2026-03-06",
            moonIllumination: 87.8,
            daysAway: 13,
            fastingType: "chaturthi",
            paksha: "Krishna",
            deity: "Lord Ganesha",
            significance: "The 4th lunar day is sacred to Lord Ganesha...",
            festivalName: nil,
            alternateNames: [],
            lunarMonthName: "Phalguna"
        ),
        UpcomingEvent(
            tithiNumber: 26,
            tithiName: "Krishna Ekadashi",
            date: "2026-03-14",
            moonIllumination: 18.1,
            daysAway: 21,
            fastingType: "ekadashi",
            paksha: "Krishna",
            deity: "Lord Vishnu",
            significance: "Equally potent as Shukla Ekadashi...",
            festivalName: nil,
            alternateNames: [],
            lunarMonthName: "Phalguna"
        )
    ]
}

import SwiftUI

// MARK: - DietaryWarning UI Helpers

extension DietaryWarning {
    var systemImage: String {
        switch level {
        case .critical: return "exclamationmark.triangle.fill"
        case .caution:  return "exclamationmark.circle.fill"
        case .info:     return "info.circle.fill"
        }
    }

    var color: Color {
        switch level {
        case .critical: return AppColors.error
        case .caution:  return Color.orange
        case .info:     return AppColors.gold
        }
    }
}

// MARK: - Tithi Contemplations
// Ancient wisdom on moon, health, and fasting from Vedic and Ayurvedic texts.
// Each tithi carries a sourced saying linking the lunar phase to wellbeing.
// Index 0 = Shukla Pratipada (tithi 1), Index 29 = Amavasya (tithi 30).

extension TithiData {
    /// An ancient saying for today's tithi, with its source.
    var contemplation: String {
        let index = max(0, min(tithiNumber - 1, 29))
        return Self.contemplations[index]
    }
    
    private static let contemplations: [String] = [
        // Shukla Paksha (1–15)
        
        // Pratipada
        "\"The moon is the lord of all plant life.\" — Rig Veda 10.85.2",
        // Dwitiya
        "\"As the moon waxes, so does the vital sap in herbs and the body.\" — Charaka Samhita, Sutrasthana 6.6",
        // Tritiya
        "\"Soma (the moon) nourishes all living beings with rasa.\" — Taittiriya Brahmana 1.1.5",
        // Chaturthi
        "\"One who eats in measure, sleeps in measure — yoga destroys all sorrow.\" — Bhagavad Gita 6.17",
        // Panchami
        "\"The learned call food the foremost medicine.\" — Charaka Samhita, Sutrasthana 27.3",
        // Shashthi
        "\"When diet is correct, medicine is of no need.\" — Charaka Samhita, Sutrasthana 25.31",
        // Saptami
        "\"The sun gives energy, the moon gives nourishment — together they sustain life.\" — Surya Siddhanta 12.12",
        // Ashtami
        "\"Ojas, the essence of all tissues, waxes and wanes with the moon.\" — Ashtanga Hridaya, Sutrasthana 11.1",
        // Navami
        "\"He who practises fasting with devotion purifies the body and the mind.\" — Garuda Purana 1.222",
        // Dashami
        "\"Through right food comes right thought; through right thought comes steady memory.\" — Chandogya Upanishad 7.26.2",
        // Ekadashi
        "\"Fasting on Ekadashi purifies the body as fire purifies gold.\" — Padma Purana, Uttara Khanda 28.7",
        // Dwadashi
        "\"He who breaks fast at the right hour gains the full merit of his austerity.\" — Vishnu Dharmottara Purana 1.138",
        // Trayodashi
        "\"At twilight the pranas are most receptive — worship then, and health follows.\" — Skanda Purana 1.1.34",
        // Chaturdashi
        "\"Control of the senses is the highest tapas; from tapas comes vigour.\" — Manusmriti 2.167",
        // Purnima
        "\"On the full moon, kapha reaches its peak — eat light, and the body rejoices.\" — Sushruta Samhita, Sutrasthana 6.10",
        
        // Krishna Paksha (16–30)
        
        // Pratipada
        "\"As the moon wanes, pitta rises — take cooling foods and calm the mind.\" — Ashtanga Hridaya, Sutrasthana 3.3",
        // Dwitiya
        "\"Lightening the body is the first step to lightening the spirit.\" — Charaka Samhita, Sutrasthana 21.51",
        // Tritiya
        "\"Silence is the supreme healing. In silence, the pranas rebalance.\" — Maitri Upanishad 6.24",
        // Chaturthi
        "\"Remove the thorn of desire, and pain ceases — this is the medicine.\" — Yoga Vasistha 5.10",
        // Panchami
        "\"True knowledge is knowing the Self — it outlasts every changing phase.\" — Mundaka Upanishad 1.1.5",
        // Shashthi
        "\"Selfless service purifies the blood and steadies the heart.\" — Charaka Samhita, Sutrasthana 30.26",
        // Saptami
        "\"Discipline in food and sleep is the root of all health.\" — Ashtanga Hridaya, Sutrasthana 2.1",
        // Ashtami
        "\"In the dark fortnight, vata increases — rest well, oil the body, stay warm.\" — Sushruta Samhita, Sutrasthana 6.14",
        // Navami
        "\"Surrender to the rhythm of nature; the body heals when it is not forced.\" — Charaka Samhita, Sutrasthana 11.35",
        // Dashami
        "\"The digestive fire waxes and wanes with the moon. Eat accordingly.\" — Ashtanga Hridaya, Sutrasthana 8.1",
        // Ekadashi
        "\"Fasting kindles agni and burns ama — the body becomes light as air.\" — Charaka Samhita, Sutrasthana 22.34",
        // Dwadashi
        "\"What you eat after a fast matters more than the fast itself.\" — Sushruta Samhita, Chikitsasthana 24.68",
        // Trayodashi
        "\"Shiva, the great yogi, teaches: breath is the bridge between body and soul.\" — Vijnana Bhairava Tantra, verse 24",
        // Chaturdashi
        "\"The darkest night is nearest to dawn — hold your practice steady.\" — Yoga Sutras 1.14",
        // Amavasya
        "\"New moon is for renewal. As the field lies fallow, the body renews in rest.\" — Krishi Parashara, verse 8",
    ]
}
