import Foundation

/// Controls whether the app uses traditional Hindu terminology or
/// universal/secular language accessible to all audiences.
enum DisplayMode: String, CaseIterable {
    case traditional = "Traditional"
    case universal = "Universal"

    var description: String {
        switch self {
        case .traditional: return "Sanskrit & Vedic terms"
        case .universal: return "Modern wellness language"
        }
    }

    // MARK: - Persistence

    private static let key = "vrata_display_mode"

    static func load() -> DisplayMode {
        guard let raw = UserDefaults.standard.string(forKey: key),
              let mode = DisplayMode(rawValue: raw) else {
            return .traditional
        }
        return mode
    }

    func save() {
        UserDefaults.standard.set(rawValue, forKey: DisplayMode.key)
    }

    // MARK: - Tithi Name Mapping

    func tithiName(_ original: String) -> String {
        guard self == .universal else { return original }
        return Self.tithiMap[original] ?? original
    }

    func pakshaName(_ original: String) -> String {
        guard self == .universal else { return original }
        switch original {
        case "Shukla": return "Waxing"
        case "Krishna": return "Waning"
        default: return original
        }
    }

    func fastingTypeName(_ original: String) -> String {
        guard self == .universal else { return original }
        return Self.fastTypeMap[original] ?? original
    }

    func deityLabel(_ original: String) -> String {
        guard self == .universal else { return original }
        return Self.deityMap[original] ?? "Mindful Fast"
    }

    // MARK: - Lookup Tables

    private static let tithiMap: [String: String] = [
        "Pratipada": "Day 1",
        "Dwitiya": "Day 2",
        "Tritiya": "Day 3",
        "Chaturthi": "Day 4",
        "Panchami": "Day 5",
        "Shashthi": "Day 6",
        "Saptami": "Day 7",
        "Ashtami": "Day 8",
        "Navami": "Day 9",
        "Dashami": "Day 10",
        "Ekadashi": "Day 11",
        "Dwadashi": "Day 12",
        "Trayodashi": "Day 13",
        "Chaturdashi": "Day 14",
        "Purnima": "Full Moon",
        "Amavasya": "New Moon",
    ]

    private static let fastTypeMap: [String: String] = [
        "Ekadashi": "Lunar Day 11 Fast",
        "Purnima": "Full Moon Cleanse",
        "Amavasya": "New Moon Reset",
        "Pradosh Vrat": "Twilight Fast",
        "Somvar Vrat": "Monday Fast",
        "Satyanarayan": "Devotional Fast",
    ]

    private static let deityMap: [String: String] = [
        "Lord Vishnu": "Preservation & Balance",
        "Lord Shiva": "Renewal & Discipline",
        "Lord Ganesha": "New Beginnings",
        "Chandra Deva": "Lunar Alignment",
        "Lord Krishna": "Joy & Devotion",
        "Lord Rama": "Righteous Living",
        "Goddess Durga": "Strength & Courage",
        "Goddess Lakshmi": "Abundance & Gratitude",
        "Lord Surya": "Solar Vitality",
        "Lord Hanuman": "Strength & Service",
    ]
}
