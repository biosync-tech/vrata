import SwiftUI

// Ritucharya — Ayurvedic six-season calendar derived from the Sun's sidereal longitude.
// Each Ritu spans two zodiac signs (60°). Fasting intensity and food guidance vary per season.
enum Ritu: String, CaseIterable, Identifiable {
    case vasanta  = "Vasanta"
    case grishma  = "Grishma"
    case varsha   = "Varsha"
    case sharad   = "Sharad"
    case hemanta  = "Hemanta"
    case shishira = "Shishira"

    var id: String { rawValue }

    var englishName: String {
        switch self {
        case .vasanta:  return "Spring"
        case .grishma:  return "Summer"
        case .varsha:   return "Monsoon"
        case .sharad:   return "Autumn"
        case .hemanta:  return "Pre-Winter"
        case .shishira: return "Winter"
        }
    }

    // Astronomically computed date range via bisection on the Sun's sidereal longitude.
    // Adjusts every year automatically; no location dependency (Ritu is purely solar/global).
    var dateRange: String {
        let nowJD = Date().timeIntervalSince1970 / 86400.0 + 2440587.5
        let df = DateFormatter()
        df.dateFormat = "MMM d"
        let deg = startDegree

        // Scan backward (up to 200 days) for when the Sun last crossed self.startDegree
        var startDate: Date? = nil
        for i in 0..<200 {
            let jd = nowJD - Double(i)
            let s0 = Ritu.siderealSun(jd: jd - 1)
            let s1 = Ritu.siderealSun(jd: jd)
            if s0 < deg && s1 >= deg {
                var lo = jd - 1, hi = jd
                for _ in 0..<24 {
                    let m = (lo + hi) / 2
                    if Ritu.siderealSun(jd: m) < deg { lo = m } else { hi = m }
                }
                startDate = Date(timeIntervalSince1970: ((lo + hi) / 2 - 2440587.5) * 86400)
                break
            }
        }

        // Scan forward (up to 200 days) for when the Sun next crosses the next Ritu's startDegree
        let nextDeg = next.startDegree
        var endDate: Date? = nil
        for i in 0..<200 {
            let jd = nowJD + Double(i)
            let s0 = Ritu.siderealSun(jd: jd)
            let s1 = Ritu.siderealSun(jd: jd + 1)
            if s0 < nextDeg && s1 >= nextDeg {
                var lo = jd, hi = jd + 1
                for _ in 0..<24 {
                    let m = (lo + hi) / 2
                    if Ritu.siderealSun(jd: m) < nextDeg { lo = m } else { hi = m }
                }
                endDate = Date(timeIntervalSince1970: ((lo + hi) / 2 - 2440587.5) * 86400)
                break
            }
        }

        guard let s = startDate, let e = endDate else { return fallbackDateRange }
        return "\(df.string(from: s)) – \(df.string(from: e))"
    }

    // Sidereal longitude (Lahiri ayanamsa) where this Ritu's first sign begins
    var startDegree: Double {
        switch self {
        case .vasanta:  return 330  // Sun enters sidereal Pisces
        case .grishma:  return 30   // Sun enters sidereal Taurus
        case .varsha:   return 90   // Sun enters sidereal Cancer
        case .sharad:   return 150  // Sun enters sidereal Virgo
        case .hemanta:  return 210  // Sun enters sidereal Scorpio
        case .shishira: return 270  // Sun enters sidereal Capricorn
        }
    }

    var next: Ritu {
        switch self {
        case .vasanta:  return .grishma
        case .grishma:  return .varsha
        case .varsha:   return .sharad
        case .sharad:   return .hemanta
        case .hemanta:  return .shishira
        case .shishira: return .vasanta
        }
    }

    private var fallbackDateRange: String {
        switch self {
        case .vasanta:  return "Mar – May"
        case .grishma:  return "May – Jul"
        case .varsha:   return "Jul – Sep"
        case .sharad:   return "Sep – Nov"
        case .hemanta:  return "Nov – Jan"
        case .shishira: return "Jan – Mar"
        }
    }

    var icon: String {
        switch self {
        case .vasanta:  return "🌸"
        case .grishma:  return "☀️"
        case .varsha:   return "🌧️"
        case .sharad:   return "🍂"
        case .hemanta:  return "🍃"
        case .shishira: return "❄️"
        }
    }

    var dosha: String {
        switch self {
        case .vasanta:  return "Kapha release · Pitta rising"
        case .grishma:  return "Pitta excess"
        case .varsha:   return "Vata accumulation"
        case .sharad:   return "Pitta release"
        case .hemanta:  return "Vata + Kapha nourishment"
        case .shishira: return "Kapha dominance"
        }
    }

    var fastingIntensity: String {
        switch self {
        case .vasanta:  return "Cleansing"
        case .grishma:  return "Minimal"
        case .varsha:   return "Light"
        case .sharad:   return "Optimal"
        case .hemanta:  return "Moderate"
        case .shishira: return "Gentle"
        }
    }

    var fastingGuidance: String {
        switch self {
        case .vasanta:
            return "Spring melts accumulated Kapha — the body's natural detox window. Favor light, bitter, and cleansing foods. Avoid heavy, sweet, and cold preparations."
        case .grishma:
            return "Summer intensifies Pitta. Avoid long dry fasts — they aggravate heat. Short fasts with cooling, hydrating foods protect your digestive fire without burning it."
        case .varsha:
            return "Monsoon weakens Agni (digestive fire). Favor warm, cooked, easily digestible foods. Avoid raw salads, cold drinks, and heavy legumes during fasting windows."
        case .sharad:
            return "Autumn is the peak fasting season — Pitta from summer releases and Agni strengthens. Ekadashi fasts are especially potent and well-tolerated now."
        case .hemanta:
            return "Pre-winter builds Ojas (vital essence). Fast gently with warm, nourishing foods. Ghee, sesame, and warming spices rebuild energy lost to the previous season."
        case .shishira:
            return "Deep winter requires inner warmth. Fast briefly and break with warm sesame-jaggery foods or soups. Never break a winter fast with cold food or cold water."
        }
    }

    var foodsToFavor: [String] {
        switch self {
        case .vasanta:  return ["Bitter greens", "Ginger", "Amla", "Honey", "Barley"]
        case .grishma:  return ["Coconut water", "Cucumber", "Rose water", "Fennel", "Coriander"]
        case .varsha:   return ["Moong dal", "Ghee", "Rock salt", "Cumin", "Ginger"]
        case .sharad:   return ["Milk", "Pomegranate", "Rice", "Coconut", "Sweet fruits"]
        case .hemanta:  return ["Sesame", "Dates", "Almonds", "Ghee", "Jaggery"]
        case .shishira: return ["Sesame", "Til oil", "Root vegetables", "Bajra", "Jaggery"]
        }
    }

    var accentColor: Color {
        switch self {
        case .vasanta:  return Color(hex: "#F9A8D4")
        case .grishma:  return Color(hex: "#FCD34D")
        case .varsha:   return Color(hex: "#93C5FD")
        case .sharad:   return Color(hex: "#FB923C")
        case .hemanta:  return Color(hex: "#86EFAC")
        case .shishira: return Color(hex: "#C4B5FD")
        }
    }

    // Returns the Sun's sidereal longitude (Lahiri ayanamsa) for the given Julian Day
    static func siderealSun(jd: Double) -> Double {
        let tropical = SolarPosition.apparentLongitude(jd: jd)
        let ayanamsa = HinduCalendar.lahiriAyanamsa(jd: jd)
        return (tropical - ayanamsa + 720).truncatingRemainder(dividingBy: 360)
    }

    // Sidereal Sun in pairs of signs: Vasanta = Pisces+Aries (330–30°),
    // Grishma = Taurus+Gemini (30–90°), Varsha = Cancer+Leo (90–150°),
    // Sharad = Virgo+Libra (150–210°), Hemanta = Scorpio+Sagittarius (210–270°),
    // Shishira = Capricorn+Aquarius (270–330°).
    static func current(jd: Double) -> Ritu {
        let sid = siderealSun(jd: jd)
        if sid >= 330 || sid < 30 { return .vasanta }
        if sid < 90               { return .grishma }
        if sid < 150              { return .varsha }
        if sid < 210              { return .sharad }
        if sid < 270              { return .hemanta }
        return .shishira
    }

    static var today: Ritu {
        let jd = Date().timeIntervalSince1970 / 86400.0 + 2440587.5
        return current(jd: jd)
    }
}
