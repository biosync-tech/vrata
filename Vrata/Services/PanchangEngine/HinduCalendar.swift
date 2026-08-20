//
//  HinduCalendar.swift
//  Vrata
//
//  Hindu lunar month determination (Amanta system), Lahiri ayanamsa,
//  and festival detection from tithi + month combinations.
//

import Foundation

enum HinduCalendar {

    // MARK: - Lahiri Ayanamsa

    /// Lahiri ayanamsa (degrees) for a given Julian Day.
    /// Based on Indian Astronomical Ephemeris polynomial.
    /// At J2000.0: ~23.861°. Precession rate: ~50.29"/yr.
    static func lahiriAyanamsa(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        return 23.8608 + 1.3972 * T + 0.0003086 * T * T
    }

    /// Convert tropical longitude to sidereal longitude.
    static func siderealLongitude(tropicalLongitude: Double, jd: Double) -> Double {
        let aya = lahiriAyanamsa(jd: jd)
        return Astro.normalize(degrees: tropicalLongitude - aya)
    }

    // MARK: - Hindu Months

    enum HinduMonth: Int, CaseIterable {
        case chaitra = 1
        case vaishakha = 2
        case jyeshtha = 3
        case ashadha = 4
        case shravana = 5
        case bhadrapada = 6
        case ashwin = 7
        case kartik = 8
        case margashirsha = 9
        case pausha = 10
        case magha = 11
        case phalguna = 12

        var displayName: String {
            switch self {
            case .chaitra:      return "Chaitra"
            case .vaishakha:    return "Vaishakha"
            case .jyeshtha:     return "Jyeshtha"
            case .ashadha:      return "Ashadha"
            case .shravana:     return "Shravana"
            case .bhadrapada:   return "Bhadrapada"
            case .ashwin:       return "Ashwin"
            case .kartik:       return "Kartik"
            case .margashirsha: return "Margashirsha"
            case .pausha:       return "Pausha"
            case .magha:        return "Magha"
            case .phalguna:     return "Phalguna"
            }
        }

        /// Derive the Hindu month from the Sun's sidereal longitude at new moon.
        /// Pisces (330-360°) → Chaitra, Aries (0-30°) → Vaishakha, etc.
        static func from(siderealSolarLongitude lon: Double) -> HinduMonth {
            let normalized = Astro.normalize(degrees: lon)
            if normalized >= 330.0 {
                return .chaitra
            }
            let index = Int(normalized / 30.0) + 2
            let wrapped = index > 12 ? index - 12 : index
            return HinduMonth(rawValue: wrapped) ?? .chaitra
        }
    }

    // MARK: - Find Previous Amavasya

    /// Find the JD of the most recent Amavasya (new moon) before the given JD.
    /// Strategy: go back ~35 days (guaranteed before any preceding Amavasya),
    /// then scan forward in half-day steps to find the LAST Amavasya before target JD.
    static func findPreviousAmavasya(beforeJD jd: Double) -> Double {
        // Start scanning from ~35 days before target (> 1 synodic month = ~29.53 days)
        let scanStart = jd - 35.0
        var lastAmavasyaJD: Double? = nil

        // Scan forward in half-day steps, collecting Amavasya occurrences before target
        var prevIdx = TithiCalculator.tithiIndex(jd: scanStart)
        let steps = Int((jd - scanStart) / 0.5) + 1
        for step in 1...steps {
            let checkJD = scanStart + Double(step) * 0.5
            if checkJD > jd { break }

            let idx = TithiCalculator.tithiIndex(jd: checkJD)
            // Detect entry into Amavasya (index 29)
            if idx == 29 && prevIdx != 29 {
                lastAmavasyaJD = checkJD
            }
            prevIdx = idx
        }

        // If no Amavasya found in scan (shouldn't happen), fall back
        guard let amavasyaJD = lastAmavasyaJD else {
            return jd - 29.53  // rough fallback
        }

        // Refine: bisect to find exact start of this Amavasya (transition from idx 28 to 29)
        var lo = amavasyaJD - 0.5  // guaranteed before Amavasya
        var hi = amavasyaJD         // known to be in Amavasya
        let precision = 0.001  // ~1.4 minutes
        while (hi - lo) > precision {
            let mid = (lo + hi) / 2.0
            if TithiCalculator.tithiIndex(jd: mid) != 29 {
                lo = mid
            } else {
                hi = mid
            }
        }

        return (lo + hi) / 2.0
    }

    /// Determine the Hindu lunar month (Amanta system) for a given Julian Day.
    static func lunarMonth(jd: Double) -> HinduMonth {
        let amavasyaJD = findPreviousAmavasya(beforeJD: jd)
        let tropicalSunLon = SolarPosition.apparentLongitude(jd: amavasyaJD)
        let siderealSunLon = siderealLongitude(tropicalLongitude: tropicalSunLon, jd: amavasyaJD)
        return HinduMonth.from(siderealSolarLongitude: siderealSunLon)
    }

    // MARK: - Month Tracker (efficient for range scans)

    struct MonthTracker {
        private var currentAmavasyaJD: Double
        private var currentMonth: HinduMonth
        private var nextAmavasyaApproxJD: Double

        init(startJD: Double) {
            self.currentAmavasyaJD = HinduCalendar.findPreviousAmavasya(beforeJD: startJD)
            let tropSun = SolarPosition.apparentLongitude(jd: currentAmavasyaJD)
            let sidSun = HinduCalendar.siderealLongitude(tropicalLongitude: tropSun, jd: currentAmavasyaJD)
            self.currentMonth = HinduMonth.from(siderealSolarLongitude: sidSun)
            self.nextAmavasyaApproxJD = currentAmavasyaJD + 29.5
        }

        mutating func month(forJD jd: Double) -> HinduMonth {
            if jd > nextAmavasyaApproxJD {
                let newAmavasya = HinduCalendar.findPreviousAmavasya(beforeJD: jd)
                if newAmavasya > currentAmavasyaJD + 1 {
                    currentAmavasyaJD = newAmavasya
                    let tropSun = SolarPosition.apparentLongitude(jd: newAmavasya)
                    let sidSun = HinduCalendar.siderealLongitude(tropicalLongitude: tropSun, jd: newAmavasya)
                    currentMonth = HinduMonth.from(siderealSolarLongitude: sidSun)
                    nextAmavasyaApproxJD = newAmavasya + 29.5
                }
            }
            return currentMonth
        }
    }

    // MARK: - Festival Detection

    struct FestivalInfo {
        let name: String
        let alternateNames: [String]   // Regional alternate names
        let hindiName: String
        let deity: String
        let significance: String
        let isFastingFestival: Bool
        let regions: Set<HinduRegion>   // Which regions celebrate this
    }

    /// Check if a tithi + lunar month matches a known festival.
    ///
    /// The festival lookup uses **Amanta month names** directly, matching
    /// our engine's lunar month computation. The Amanta system starts each
    /// month at Amavasya (new moon). Note that for Amavasya itself (tithi 30),
    /// our engine assigns the NEW month (since Amavasya starts the month),
    /// so the lookup adjusts by using the previous month for tithi 30.
    ///
    /// - Parameters:
    ///   - region: The user's selected region. Pass `.panIndia` to get all festivals.
    ///     When a specific region is selected, only pan-India festivals and festivals
    ///     tagged for that region are returned.
    static func detectFestival(
        tithiNumber: Int,
        month: HinduMonth,
        siderealSolarLongitude: Double = 0,
        previousDaySiderealSolarLon: Double? = nil,
        region: HinduRegion = .panIndia
    ) -> FestivalInfo? {
        // Solar festivals first
        if let solar = detectSolarFestival(
            siderealSolarLongitude: siderealSolarLongitude,
            previousDaySiderealSolarLon: previousDaySiderealSolarLon,
            region: region
        ) {
            return solar
        }

        // For Amavasya (tithi 30): our engine's findPreviousAmavasya may
        // find the current Amavasya, assigning the new month. But the day
        // is culturally the LAST day of the old month. Adjust back by 1.
        let effectiveMonth: HinduMonth
        if tithiNumber == 30 {
            let prevRaw = month.rawValue == 1 ? 12 : month.rawValue - 1
            effectiveMonth = HinduMonth(rawValue: prevRaw) ?? month
        } else {
            effectiveMonth = month
        }

        return festivalLookup(tithiNumber: tithiNumber, month: effectiveMonth, region: region)
    }

    /// Convenience: all regions
    private static let allRegions: Set<HinduRegion> = Set(HinduRegion.allCases)

    /// Pan-India regions set (shown to everyone)
    private static let panIndiaSet: Set<HinduRegion> = allRegions

    /// Check if a festival should be shown for the given user region.
    /// If user picked panIndia → show everything. Otherwise show if the
    /// festival's region set contains panIndia OR the user's specific region.
    private static func shouldShow(_ festivalRegions: Set<HinduRegion>, for userRegion: HinduRegion) -> Bool {
        if userRegion == .panIndia { return true }
        return festivalRegions.contains(.panIndia) || festivalRegions.contains(userRegion)
    }

    // MARK: - Solar Festivals

    private static func detectSolarFestival(
        siderealSolarLongitude: Double,
        previousDaySiderealSolarLon: Double?,
        region: HinduRegion
    ) -> FestivalInfo? {
        guard let prevLon = previousDaySiderealSolarLon else { return nil }

        // Makar Sankranti / Pongal: Sun enters sidereal Capricorn (crosses 270°)
        if prevLon < 270.0 && prevLon > 250.0 && siderealSolarLongitude >= 270.0 {
            let info = FestivalInfo(
                name: "Makar Sankranti",
                alternateNames: ["Pongal", "Lohri (prev day)", "Bihu", "Uttarayan"],
                hindiName: "मकर संक्रांति",
                deity: "Surya Deva",
                significance: "The Sun enters sidereal Capricorn, marking the northward journey (Uttarayan). Sacred for charity, holy dips, and sesame offerings. Celebrated as Pongal in Tamil Nadu.",
                isFastingFestival: false,
                regions: allRegions
            )
            if shouldShow(info.regions, for: region) { return info }
        }

        // Mesha Sankranti (Sun enters Aries) — Baisakhi / Puthandu / Vishu
        // Sidereal Aries starts at 0° (after 360° wraps)
        if prevLon > 350.0 && siderealSolarLongitude < 10.0 && siderealSolarLongitude >= 0.0 {
            // Determine region-appropriate name
            let info: FestivalInfo
            switch region {
            case .tamilNadu:
                info = FestivalInfo(
                    name: "Puthandu",
                    alternateNames: ["Tamil New Year", "Baisakhi", "Vishu"],
                    hindiName: "पुत्तांडु",
                    deity: "Surya Deva",
                    significance: "Tamil New Year. The Sun enters Mesha Rashi (Aries). Families prepare festive meals and visit temples.",
                    isFastingFestival: false,
                    regions: [.tamilNadu]
                )
            case .kerala:
                info = FestivalInfo(
                    name: "Vishu",
                    alternateNames: ["Kerala New Year", "Baisakhi", "Puthandu"],
                    hindiName: "विशु",
                    deity: "Lord Krishna",
                    significance: "Kerala New Year. The auspicious Vishukkani (first sight) is arranged at dawn. A time for new beginnings.",
                    isFastingFestival: false,
                    regions: [.kerala]
                )
            default:
                info = FestivalInfo(
                    name: "Baisakhi",
                    alternateNames: ["Vaisakhi", "Puthandu", "Vishu", "Mesha Sankranti"],
                    hindiName: "बैसाखी",
                    deity: "Surya Deva",
                    significance: "Solar New Year marking the Sun's entry into Aries. Celebrated as the harvest festival in Punjab and North India.",
                    isFastingFestival: false,
                    regions: [.northIndia, .bengalEast]
                )
            }
            if shouldShow(info.regions, for: region) { return info }
        }

        return nil
    }

    // MARK: - Comprehensive Lunisolar Festival Lookup
    //
    // Cross-referenced with Drik Panchang, Hindu Calendar authorities.
    // Every entry includes: name, alternate regional names, tithi, month,
    // region tags, deity, significance, and fasting status.
    //
    // Tithi numbering: 1–15 = Shukla Pratipada through Purnima
    //                  16–30 = Krishna Pratipada through Amavasya

    private static func festivalLookup(tithiNumber: Int, month: HinduMonth, region: HinduRegion) -> FestivalInfo? {
        let info: FestivalInfo?

        switch (month, tithiNumber) {

        // ═══════════════════════════════════════════
        // PAUSHA (पौष)
        // ═══════════════════════════════════════════

        case (.pausha, 11):
            // Pausha Putrada Ekadashi (Shukla)
            info = FestivalInfo(
                name: "Putrada Ekadashi",
                alternateNames: ["Pausha Putrada Ekadashi"],
                hindiName: "पुत्रदा एकादशी",
                deity: "Lord Vishnu",
                significance: "Fasting on this Ekadashi is believed to bless devotees with worthy progeny. Highly sacred for couples.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.pausha, 15):
            info = FestivalInfo(
                name: "Pausha Purnima",
                alternateNames: ["Shakambhari Purnima"],
                hindiName: "पौष पूर्णिमा",
                deity: "Goddess Shakambhari",
                significance: "Marks the end of Shakambhari Navratri. Holy bath in sacred rivers is considered highly meritorious.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.pausha, 26):
            // Krishna Ekadashi
            info = FestivalInfo(
                name: "Shattila Ekadashi",
                alternateNames: ["Sat-tila Ekadashi"],
                hindiName: "षटतिला एकादशी",
                deity: "Lord Vishnu",
                significance: "Six types of sesame (tila) rituals are performed. Charity of sesame on this day removes sins.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // MAGHA (माघ)
        // ═══════════════════════════════════════════

        case (.magha, 5):
            info = FestivalInfo(
                name: "Vasant Panchami",
                alternateNames: ["Saraswati Puja", "Shri Panchami"],
                hindiName: "वसंत पंचमी",
                deity: "Goddess Saraswati",
                significance: "Worship of Goddess Saraswati, the deity of knowledge and arts. Marks the arrival of spring.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.magha, 11):
            info = FestivalInfo(
                name: "Jaya Ekadashi",
                alternateNames: ["Bhoumi Ekadashi"],
                hindiName: "जया एकादशी",
                deity: "Lord Vishnu",
                significance: "Fasting on Jaya Ekadashi is said to free one from the cycle of rebirth and ghostly existence.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.magha, 15):
            info = FestivalInfo(
                name: "Magha Purnima",
                alternateNames: ["Maghi Purnima"],
                hindiName: "माघ पूर्णिमा",
                deity: "Lord Vishnu",
                significance: "Bathing in the Ganges on this day is especially meritorious. Marks the end of Magha month austerities.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.magha, 26):
            info = FestivalInfo(
                name: "Vijaya Ekadashi",
                alternateNames: [],
                hindiName: "विजया एकादशी",
                deity: "Lord Vishnu",
                significance: "Lord Rama observed this Ekadashi before crossing to Lanka. Brings victory in all endeavors.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.magha, 29):
            info = FestivalInfo(
                name: "Maha Shivaratri",
                alternateNames: ["Shivaratri"],
                hindiName: "महा शिवरात्रि",
                deity: "Lord Shiva",
                significance: "The great night of Shiva. Rigorous night-long fasting and vigil. The most important Shaivite festival.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // PHALGUNA (फाल्गुन)
        // ═══════════════════════════════════════════

        case (.phalguna, 11):
            info = FestivalInfo(
                name: "Amalaki Ekadashi",
                alternateNames: [],
                hindiName: "आमलकी एकादशी",
                deity: "Lord Vishnu",
                significance: "Worship of the Amla (Indian gooseberry) tree, considered a form of Lord Vishnu. Grants liberation.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.phalguna, 14):
            info = FestivalInfo(
                name: "Holika Dahan",
                alternateNames: ["Chhoti Holi"],
                hindiName: "होलिका दहन",
                deity: "Lord Vishnu",
                significance: "The night before Holi. Bonfires are lit to celebrate the triumph of devotee Prahlad over demoness Holika.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.phalguna, 15):
            info = FestivalInfo(
                name: "Holi",
                alternateNames: ["Dhulandi", "Rangwali Holi", "Phagwah"],
                hindiName: "होली",
                deity: "Lord Krishna",
                significance: "The festival of colors celebrating the divine love of Radha-Krishna and the triumph of good over evil.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.phalguna, 26):
            info = FestivalInfo(
                name: "Papmochani Ekadashi",
                alternateNames: [],
                hindiName: "पापमोचनी एकादशी",
                deity: "Lord Vishnu",
                significance: "Fasting on this Ekadashi destroys all sins accumulated in past lives. The last Ekadashi of the Hindu year.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // CHAITRA (चैत्र) — Hindu New Year Month
        // ═══════════════════════════════════════════

        case (.chaitra, 1):
            // Regional New Years all fall on Chaitra Shukla Pratipada
            let info: FestivalInfo
            switch region {
            case .maharashtraGujarat:
                info = FestivalInfo(
                    name: "Gudi Padwa",
                    alternateNames: ["Chaitra Navratri Begins", "Ugadi", "Hindu New Year"],
                    hindiName: "गुड़ी पाड़वा",
                    deity: "Goddess Durga",
                    significance: "Maharashtrian New Year. A gudi (flag) is hoisted. Also marks the start of Chaitra Navratri. Vikram Samvat New Year.",
                    isFastingFestival: true,
                    regions: [.panIndia, .maharashtraGujarat]
                )
            case .southIndia:
                info = FestivalInfo(
                    name: "Ugadi",
                    alternateNames: ["Yugadi", "Gudi Padwa", "Chaitra Navratri Begins"],
                    hindiName: "उगादि",
                    deity: "Lord Brahma",
                    significance: "Telugu & Kannada New Year. Ugadi Pachadi (a mix of six tastes) symbolizes life's varied experiences. Panchanga Shravanam is performed.",
                    isFastingFestival: true,
                    regions: [.panIndia, .southIndia]
                )
            default:
                info = FestivalInfo(
                    name: "Chaitra Navratri Begins",
                    alternateNames: ["Hindu New Year", "Gudi Padwa", "Ugadi", "Vikram Samvat"],
                    hindiName: "चैत्र नवरात्रि / हिन्दू नव वर्ष",
                    deity: "Goddess Durga",
                    significance: "The first day of Chaitra Navratri and Hindu New Year (Vikram Samvat). Nine nights of worship of Goddess Durga begin.",
                    isFastingFestival: true,
                    regions: allRegions
                )
            }
            return shouldShow(info.regions, for: region) ? info : nil

        case (.chaitra, 2), (.chaitra, 3), (.chaitra, 4), (.chaitra, 5),
             (.chaitra, 6), (.chaitra, 7), (.chaitra, 8):
            info = FestivalInfo(
                name: "Chaitra Navratri",
                alternateNames: ["Vasanta Navratri"],
                hindiName: "चैत्र नवरात्रि",
                deity: "Goddess Durga",
                significance: "Sacred nine nights of Goddess worship. Fasting with fruits, sabudana, and kuttu atta is traditional.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.chaitra, 9):
            info = FestivalInfo(
                name: "Ram Navami",
                alternateNames: ["Sri Rama Navami"],
                hindiName: "राम नवमी",
                deity: "Lord Rama",
                significance: "Birth anniversary of Lord Rama, the seventh avatar of Vishnu. Marks the culmination of Chaitra Navratri.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.chaitra, 11):
            info = FestivalInfo(
                name: "Kamada Ekadashi",
                alternateNames: [],
                hindiName: "कामदा एकादशी",
                deity: "Lord Vishnu",
                significance: "The first Ekadashi of the Hindu New Year. Fulfills all desires (kama) of the devotee.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.chaitra, 15):
            info = FestivalInfo(
                name: "Hanuman Jayanti",
                alternateNames: ["Chaitra Purnima"],
                hindiName: "हनुमान जयंती",
                deity: "Lord Hanuman",
                significance: "Birth anniversary of Lord Hanuman, the devoted servant of Lord Rama. A day for strength and devotion.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.chaitra, 26):
            info = FestivalInfo(
                name: "Varuthini Ekadashi",
                alternateNames: [],
                hindiName: "वरुथिनी एकादशी",
                deity: "Lord Vishnu (Vamana)",
                significance: "Sacred to Lord Vamana avatar. Protects devotees from evil and grants spiritual growth.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // VAISHAKHA (वैशाख)
        // ═══════════════════════════════════════════

        case (.vaishakha, 3):
            info = FestivalInfo(
                name: "Akshaya Tritiya",
                alternateNames: ["Akha Teej"],
                hindiName: "अक्षय तृतीया",
                deity: "Lord Vishnu",
                significance: "One of the most auspicious days. Any charity or spiritual practice done today yields inexhaustible (akshaya) merit.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.vaishakha, 6):
            info = FestivalInfo(
                name: "Seetala Sashti",
                alternateNames: ["Skanda Sashti"],
                hindiName: "सीतला षष्ठी",
                deity: "Lord Skanda",
                significance: "Worship of Lord Kartikeya/Skanda. Cold food (basi) is eaten. Especially important in South India.",
                isFastingFestival: false,
                regions: [.southIndia, .tamilNadu]
            )

        case (.vaishakha, 11):
            info = FestivalInfo(
                name: "Mohini Ekadashi",
                alternateNames: [],
                hindiName: "मोहिनी एकादशी",
                deity: "Lord Vishnu (Mohini)",
                significance: "Sacred to Lord Vishnu's Mohini avatar. Removes all sins and brings liberation.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.vaishakha, 15):
            info = FestivalInfo(
                name: "Buddha Purnima",
                alternateNames: ["Vaishakh Purnima", "Vesak"],
                hindiName: "बुद्ध पूर्णिमा",
                deity: "Lord Buddha / Vishnu",
                significance: "Birth, enlightenment and Mahaparinirvana of Gautama Buddha. Also sacred as Vaishakh Purnima for Vishnu worship.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.vaishakha, 26):
            info = FestivalInfo(
                name: "Apara Ekadashi",
                alternateNames: [],
                hindiName: "अपरा एकादशी",
                deity: "Lord Vishnu",
                significance: "Grants fame, wealth and removes sins of brahmahatya. Also known as Achla Ekadashi.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // JYESHTHA (ज्येष्ठ)
        // ═══════════════════════════════════════════

        case (.jyeshtha, 10):
            info = FestivalInfo(
                name: "Ganga Dussehra",
                alternateNames: ["Gangavataran"],
                hindiName: "गंगा दशहरा",
                deity: "Goddess Ganga",
                significance: "Celebrates the descent of Goddess Ganga to earth. Bathing in the Ganges on this day washes away ten sins.",
                isFastingFestival: false,
                regions: [.panIndia, .northIndia]
            )

        case (.jyeshtha, 11):
            info = FestivalInfo(
                name: "Nirjala Ekadashi",
                alternateNames: ["Bhimseni Ekadashi", "Pandava Ekadashi"],
                hindiName: "निर्जला एकादशी",
                deity: "Lord Vishnu",
                significance: "The strictest Ekadashi — observed without even water. Bhima observed this single Ekadashi to compensate for all 24 missed ones. Equivalent merit of all Ekadashis combined.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.jyeshtha, 15):
            info = FestivalInfo(
                name: "Vat Savitri Purnima",
                alternateNames: ["Vat Purnima"],
                hindiName: "वट सावित्री पूर्णिमा",
                deity: "Savitri & Satyavan",
                significance: "Married women fast and worship the banyan tree for their husbands' longevity, emulating Savitri's devotion.",
                isFastingFestival: true,
                regions: [.panIndia, .northIndia, .maharashtraGujarat]
            )

        case (.jyeshtha, 26):
            info = FestivalInfo(
                name: "Yogini Ekadashi",
                alternateNames: [],
                hindiName: "योगिनी एकादशी",
                deity: "Lord Vishnu",
                significance: "Removes diseases of body and soul. Named for the yoginis (spiritual powers) it awakens.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // ASHADHA (आषाढ़)
        // ═══════════════════════════════════════════

        case (.ashadha, 2):
            info = FestivalInfo(
                name: "Jagannath Rath Yatra",
                alternateNames: ["Rath Yatra"],
                hindiName: "जगन्नाथ रथ यात्रा",
                deity: "Lord Jagannath (Krishna)",
                significance: "Grand chariot procession of Lord Jagannath at Puri. One of the most ancient festivals of India.",
                isFastingFestival: false,
                regions: [.panIndia, .bengalEast]
            )

        case (.ashadha, 11):
            info = FestivalInfo(
                name: "Devshayani Ekadashi",
                alternateNames: ["Ashadhi Ekadashi", "Hari Shayani Ekadashi"],
                hindiName: "देवशयनी एकादशी",
                deity: "Lord Vishnu",
                significance: "Lord Vishnu goes to cosmic sleep (Yoga Nidra). Marks the beginning of Chaturmas, four holy months of austerity. Huge pilgrimage to Pandharpur in Maharashtra.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashadha, 15):
            info = FestivalInfo(
                name: "Guru Purnima",
                alternateNames: ["Vyasa Purnima"],
                hindiName: "गुरु पूर्णिमा",
                deity: "Guru (Vyasa)",
                significance: "Day of reverence for the spiritual Guru. Honors Sage Vyasa, the compiler of the Vedas and Mahabharata.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashadha, 26):
            info = FestivalInfo(
                name: "Kamika Ekadashi",
                alternateNames: [],
                hindiName: "कामिका एकादशी",
                deity: "Lord Vishnu",
                significance: "Offers protection and redemption during Chaturmas. Tulsi worship is especially meritorious.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // SHRAVANA (श्रावण)
        // ═══════════════════════════════════════════

        case (.shravana, 3):
            info = FestivalInfo(
                name: "Hariyali Teej",
                alternateNames: ["Shravana Teej", "Sawan Teej"],
                hindiName: "हरियाली तीज",
                deity: "Lord Shiva & Parvati",
                significance: "Women celebrate the arrival of monsoon. Married women fast for their husbands. Swings and green bangles are traditional.",
                isFastingFestival: true,
                regions: [.panIndia, .northIndia, .maharashtraGujarat]
            )

        case (.shravana, 5):
            info = FestivalInfo(
                name: "Nag Panchami",
                alternateNames: [],
                hindiName: "नाग पंचमी",
                deity: "Serpent Deities (Nagas)",
                significance: "Worship of serpent deities. Milk offerings to Nag Devata for protection from snake bites and Kaal Sarpa dosha.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.shravana, 11):
            info = FestivalInfo(
                name: "Shravana Putrada Ekadashi",
                alternateNames: ["Pavitra Ekadashi"],
                hindiName: "पुत्रदा एकादशी",
                deity: "Lord Vishnu",
                significance: "Second Putrada Ekadashi of the year. Grants the boon of progeny. Sacred thread ceremony during Chaturmas.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.shravana, 15):
            info = FestivalInfo(
                name: "Raksha Bandhan",
                alternateNames: ["Rakhi Purnima", "Shravana Purnima"],
                hindiName: "रक्षा बंधन",
                deity: "Family Bond",
                significance: "Sisters tie a sacred thread (rakhi) on brothers' wrists, symbolizing love and protection.",
                isFastingFestival: false,
                regions: allRegions
            )

        // Janmashtami: Amanta Shravana Krishna Ashtami (= Purnimant Bhadrapada K.8)
        case (.shravana, 23):
            info = FestivalInfo(
                name: "Krishna Janmashtami",
                alternateNames: ["Gokulashtami", "Dahi Handi", "Sri Krishna Jayanti"],
                hindiName: "कृष्ण जन्माष्टमी",
                deity: "Lord Krishna",
                significance: "Birth of Lord Krishna at midnight. Devotees fast until midnight and celebrate with devotional songs. Dahi Handi in Maharashtra.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.shravana, 26):
            info = FestivalInfo(
                name: "Aja Ekadashi",
                alternateNames: [],
                hindiName: "अजा एकादशी",
                deity: "Lord Vishnu",
                significance: "Removes sins equivalent to those committed for an entire lifetime. Named 'aja' (unborn) signifying liberation from rebirth.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // BHADRAPADA (भाद्रपद)
        // ═══════════════════════════════════════════

        case (.bhadrapada, 4):
            info = FestivalInfo(
                name: "Ganesh Chaturthi",
                alternateNames: ["Vinayaka Chaturthi", "Ganeshotsav"],
                hindiName: "गणेश चतुर्थी",
                deity: "Lord Ganesha",
                significance: "Birth of Lord Ganesha, the remover of obstacles. Marks the beginning of the 10-day Ganeshotsav. Especially grand in Maharashtra.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.bhadrapada, 11):
            info = FestivalInfo(
                name: "Parivartini Ekadashi",
                alternateNames: ["Parsva Ekadashi", "Vamana Ekadashi"],
                hindiName: "परिवर्तिनी एकादशी",
                deity: "Lord Vishnu (Vamana)",
                significance: "Lord Vishnu turns in his cosmic sleep. Sacred to Vamana avatar. Middle of Chaturmas.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.bhadrapada, 14):
            info = FestivalInfo(
                name: "Anant Chaturdashi",
                alternateNames: ["Ganesh Visarjan"],
                hindiName: "अनंत चतुर्दशी",
                deity: "Lord Vishnu (Ananta)",
                significance: "Worship of Lord Ananta (infinite Vishnu). Also the day of Ganesh Visarjan — immersion of Ganesha idols.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.bhadrapada, 15):
            info = FestivalInfo(
                name: "Bhadrapada Purnima",
                alternateNames: ["Madhu Purnima"],
                hindiName: "भाद्रपद पूर्णिमा",
                deity: "Lord Vishnu",
                significance: "Sacred for charity and ancestor worship. Begins the Pitru Paksha period in some traditions.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.bhadrapada, 26):
            info = FestivalInfo(
                name: "Indira Ekadashi",
                alternateNames: [],
                hindiName: "इंदिरा एकादशी",
                deity: "Lord Vishnu",
                significance: "Falls during Pitru Paksha. Fasting benefits both the devotee and departed ancestors.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // ASHWIN (आश्विन)
        // ═══════════════════════════════════════════

        case (.ashwin, 1):
            info = FestivalInfo(
                name: "Sharad Navratri Begins",
                alternateNames: ["Maha Navratri", "Durga Puja (Day 1)"],
                hindiName: "शरद नवरात्रि",
                deity: "Goddess Durga",
                significance: "The first day of Sharad Navratri. The most celebrated Navratri — nine nights of Goddess Durga worship. Ghatasthapana ritual.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 2), (.ashwin, 3), (.ashwin, 4), (.ashwin, 5),
             (.ashwin, 6):
            info = FestivalInfo(
                name: "Sharad Navratri",
                alternateNames: ["Durga Puja"],
                hindiName: "शरद नवरात्रि",
                deity: "Goddess Durga",
                significance: "Sacred nine nights of Goddess worship. Fasting, Garba, and devotional rituals mark these days.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 7):
            info = FestivalInfo(
                name: "Navratri Day 7 (Maha Saptami)",
                alternateNames: ["Durga Puja Saptami"],
                hindiName: "महा सप्तमी",
                deity: "Goddess Durga",
                significance: "Maha Saptami marks the beginning of the grand Durga Puja celebrations, especially in Bengal.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 8):
            info = FestivalInfo(
                name: "Maha Ashtami",
                alternateNames: ["Durga Ashtami", "Sandhi Puja"],
                hindiName: "महा अष्टमी",
                deity: "Goddess Durga",
                significance: "Durga Ashtami with Kumari Puja and Sandhi Puja. One of the most powerful days of Navratri.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 9):
            info = FestivalInfo(
                name: "Maha Navami",
                alternateNames: ["Ayudha Puja", "Navami Homa"],
                hindiName: "महा नवमी",
                deity: "Goddess Durga",
                significance: "The ninth and most powerful day of Navratri. Kanya Pujan and Havan are performed. Ayudha Puja in South India.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 10):
            info = FestivalInfo(
                name: "Dussehra",
                alternateNames: ["Vijayadashami", "Dashain"],
                hindiName: "दशहरा / विजयादशमी",
                deity: "Lord Rama",
                significance: "Victory of good over evil. Lord Rama's triumph over Ravana. Effigies of Ravana are burned. Durga Visarjan in Bengal.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.ashwin, 11):
            info = FestivalInfo(
                name: "Papankusha Ekadashi",
                alternateNames: [],
                hindiName: "पापांकुशा एकादशी",
                deity: "Lord Vishnu",
                significance: "This Ekadashi acts as a hook (ankusha) to pull one out of sin (paap). Grants passage to Vaikuntha.",
                isFastingFestival: true,
                regions: allRegions
            )

        // Ashwin Krishna Paksha (Purnimant Kartik K. = Amanta Ashwin K.)
        case (.ashwin, 19):
            info = FestivalInfo(
                name: "Karva Chauth",
                alternateNames: ["Karwa Chauth"],
                hindiName: "करवा चौथ",
                deity: "Lord Shiva & Parvati",
                significance: "Married women fast from sunrise to moonrise for the longevity and well-being of their husbands. Predominantly North Indian.",
                isFastingFestival: true,
                regions: [.panIndia, .northIndia]
            )

        case (.ashwin, 21):
            info = FestivalInfo(
                name: "Ahoi Ashtami",
                alternateNames: [],
                hindiName: "अहोई अष्टमी",
                deity: "Ahoi Mata",
                significance: "Mothers fast for the well-being and long life of their sons. Observed mainly in North India.",
                isFastingFestival: true,
                regions: [.northIndia]
            )

        case (.ashwin, 24):
            info = FestivalInfo(
                name: "Rama Ekadashi",
                alternateNames: ["Rambha Ekadashi"],
                hindiName: "रमा एकादशी",
                deity: "Lord Vishnu",
                significance: "Sacred to Goddess Rama (Lakshmi). Fasting grants wealth, prosperity and spiritual liberation.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.ashwin, 28):
            info = FestivalInfo(
                name: "Dhanteras",
                alternateNames: ["Dhantrayodashi", "Dhanvantari Jayanti"],
                hindiName: "धनतेरस",
                deity: "Lord Dhanvantari",
                significance: "Day of wealth worship. Purchase of gold and utensils is auspicious. Birth of Lord Dhanvantari, the physician of the gods.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.ashwin, 29):
            info = FestivalInfo(
                name: "Narak Chaturdashi",
                alternateNames: ["Chhoti Diwali", "Kali Chaudas"],
                hindiName: "नरक चतुर्दशी",
                deity: "Lord Krishna",
                significance: "Also called Chhoti Diwali. Celebrates Lord Krishna's victory over demon Narakasura. Kali Puja in Bengal.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.ashwin, 30):
            info = FestivalInfo(
                name: "Diwali",
                alternateNames: ["Deepavali", "Lakshmi Puja"],
                hindiName: "दीपावली",
                deity: "Goddess Lakshmi",
                significance: "The Festival of Lights. Lakshmi Puja for prosperity. Celebrates Lord Rama's return to Ayodhya after 14 years of exile.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // KARTIK (कार्तिक)
        // ═══════════════════════════════════════════

        case (.kartik, 1):
            info = FestivalInfo(
                name: "Govardhan Puja",
                alternateNames: ["Annakut", "Padwa"],
                hindiName: "गोवर्धन पूजा",
                deity: "Lord Krishna",
                significance: "Celebrates Lord Krishna lifting Govardhan Hill to protect villagers from Indra's wrath. Annakut (mountain of food) is offered.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.kartik, 2):
            info = FestivalInfo(
                name: "Bhai Dooj",
                alternateNames: ["Bhau Beej", "Yama Dwitiya", "Bhai Phonta"],
                hindiName: "भाई दूज",
                deity: "Yama & Yamuna",
                significance: "Celebration of the bond between brothers and sisters. Sisters apply tilak and pray for brothers' well-being.",
                isFastingFestival: false,
                regions: allRegions
            )

        case (.kartik, 6):
            info = FestivalInfo(
                name: "Chhath Puja",
                alternateNames: ["Surya Shashthi", "Dala Chhath"],
                hindiName: "छठ पूजा",
                deity: "Surya Deva",
                significance: "Ancient Vedic festival worshipping the Sun God. Devotees stand in water offering arghya at sunrise and sunset. 36-hour waterless fast.",
                isFastingFestival: true,
                regions: [.panIndia, .northIndia, .bengalEast]
            )

        case (.kartik, 11):
            info = FestivalInfo(
                name: "Devutthana Ekadashi",
                alternateNames: ["Prabodhini Ekadashi", "Tulsi Vivah"],
                hindiName: "देवुत्थान एकादशी",
                deity: "Lord Vishnu",
                significance: "Lord Vishnu awakens from cosmic sleep. End of Chaturmas. Tulsi Vivah (marriage of Tulsi plant to Vishnu) is celebrated. Weddings resume.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.kartik, 15):
            info = FestivalInfo(
                name: "Kartik Purnima",
                alternateNames: ["Dev Diwali", "Tripuri Purnima"],
                hindiName: "कार्तिक पूर्णिमा",
                deity: "Lord Vishnu / Shiva",
                significance: "Also called Dev Diwali. Holy dip in the Ganges is especially meritorious. Marks the end of Chaturmas. Karthigai Deepam in Tamil Nadu.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.kartik, 26):
            info = FestivalInfo(
                name: "Utpanna Ekadashi",
                alternateNames: [],
                hindiName: "उत्पन्ना एकादशी",
                deity: "Lord Vishnu",
                significance: "Celebrates the birth of Goddess Ekadashi from Lord Vishnu. The first Ekadashi described in Padma Purana.",
                isFastingFestival: true,
                regions: allRegions
            )

        // ═══════════════════════════════════════════
        // MARGASHIRSHA (मार्गशीर्ष)
        // ═══════════════════════════════════════════

        case (.margashirsha, 11):
            info = FestivalInfo(
                name: "Mokshada Ekadashi",
                alternateNames: ["Vaikuntha Ekadashi", "Gita Jayanti"],
                hindiName: "मोक्षदा / वैकुंठ एकादशी",
                deity: "Lord Vishnu",
                significance: "The day Lord Krishna spoke the Bhagavad Gita to Arjuna (Gita Jayanti). Known as Vaikuntha Ekadashi in South India — the gates of Vaikuntha are open. Most important Ekadashi of the year for many.",
                isFastingFestival: true,
                regions: allRegions
            )

        case (.margashirsha, 15):
            info = FestivalInfo(
                name: "Margashirsha Purnima",
                alternateNames: ["Dattatreya Jayanti"],
                hindiName: "मार्गशीर्ष पूर्णिमा",
                deity: "Lord Dattatreya",
                significance: "Birth anniversary of Lord Dattatreya, the combined avatar of Brahma, Vishnu and Mahesh. Sacred for Datta devotees.",
                isFastingFestival: true,
                regions: [.panIndia, .maharashtraGujarat, .southIndia]
            )

        case (.margashirsha, 26):
            info = FestivalInfo(
                name: "Safala Ekadashi",
                alternateNames: [],
                hindiName: "सफला एकादशी",
                deity: "Lord Vishnu",
                significance: "Brings success (saphalta) in all undertakings. Night-long vigil with Lord Vishnu worship is recommended.",
                isFastingFestival: true,
                regions: allRegions
            )

        default:
            info = nil
        }

        // Region filter
        guard let festival = info else { return nil }
        return shouldShow(festival.regions, for: region) ? festival : nil
    }
}
