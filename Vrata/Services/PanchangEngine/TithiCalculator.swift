//
//  TithiCalculator.swift
//  Vrata
//
//  Core tithi determination from Moon–Sun elongation,
//  bisection method for exact transition times,
//  and upcoming fasting event generation.
//

import Foundation

enum TithiCalculator {

    // MARK: - Tithi Names (1–30)

    /// All 30 tithi names across both pakshas.
    static let tithiNames: [String] = [
        // Shukla Paksha (1–15)
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami",
        "Shashthi", "Saptami", "Ashtami", "Navami", "Dashami",
        "Ekadashi", "Dwadashi", "Trayodashi", "Chaturdashi", "Purnima",
        // Krishna Paksha (16–30)
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami",
        "Shashthi", "Saptami", "Ashtami", "Navami", "Dashami",
        "Ekadashi", "Dwadashi", "Trayodashi", "Chaturdashi", "Amavasya"
    ]

    // MARK: - Elongation

    /// Moon–Sun elongation in degrees (0..360).
    static func elongation(jd: Double) -> Double {
        let moonLon = LunarPosition.apparentLongitude(jd: jd)
        let sunLon = SolarPosition.apparentLongitude(jd: jd)
        return Astro.normalize(degrees: moonLon - sunLon)
    }

    // MARK: - Tithi at Instant

    /// Tithi index (0–29) at a given Julian Day.
    static func tithiIndex(jd: Double) -> Int {
        let elong = elongation(jd: jd)
        return Int(elong / 12.0)
    }

    /// Tithi number (1–30) at a given Julian Day.
    static func tithiNumber(jd: Double) -> Int {
        tithiIndex(jd: jd) + 1
    }

    /// Tithi name at a given Julian Day.
    static func tithiName(jd: Double) -> String {
        tithiNames[tithiIndex(jd: jd)]
    }

    /// Paksha name for a given tithi number (1–30).
    static func paksha(forTithiNumber t: Int) -> String {
        t <= 15 ? "Shukla" : "Krishna"
    }

    /// Phase direction for a given tithi number.
    static func phaseDirection(forTithiNumber t: Int) -> String {
        t <= 15 ? "Waxing" : "Waning"
    }

    // MARK: - Tithi at Sunrise (Hindu Day)

    /// Returns the tithi data at sunrise for a given date and location.
    /// The traditional Hindu rule: the tithi prevailing at sunrise defines
    /// the day. This matches Drik Panchang and other authoritative sources.
    static func tithiAtSunrise(
        date: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current,
        region: HinduRegion = .panIndia
    ) -> TithiAtSunriseResult {
        // Calculate sunrise & sunset
        let sunResult = SunriseSunset.calculate(
            date: date,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone
        )

        let sunriseDate = sunResult?.sunrise ?? date
        let sunriseJD = Astro.julianDay(from: sunriseDate)

        // Tithi at sunrise — this is the day's tithi
        let idx = tithiIndex(jd: sunriseJD)
        let num = idx + 1
        let name = tithiNames[idx]
        let pakshaName = paksha(forTithiNumber: num)
        let direction = phaseDirection(forTithiNumber: num)

        // Illumination at solar noon for best daytime representation
        let sunsetJD = sunResult.flatMap { Astro.julianDay(from: $0.sunset) } ?? (sunriseJD + 0.5)
        let noonJD = (sunriseJD + sunsetJD) / 2.0
        let illumination = LunarPosition.illuminationFraction(jd: noonJD) * 100.0

        // Find when this tithi ends (next transition)
        let transitionJD = findNextTransition(fromJD: sunriseJD)
        let transitionDate = Astro.date(fromJulianDay: transitionJD)
        // Measure from now so the displayed countdown is live, not anchored to sunrise
        let nowJD = Astro.julianDay(from: Date())
        let hoursToNext = max(0, (transitionJD - nowJD) * 24.0)

        let nextIdx = (idx + 1) % 30
        let nextName = tithiNames[nextIdx]

        // Determine fasting type
        let fastingType = fastingTypeForTithi(num)

        // Transition note for diaspora users
        let note = transitionNote(sunriseJD: sunriseJD, currentTithiNumber: num)

        // Lunar month and festival detection
        let month = HinduCalendar.lunarMonth(jd: sunriseJD)
        let tropSunLon = SolarPosition.apparentLongitude(jd: sunriseJD)
        let sidSunLon = HinduCalendar.siderealLongitude(tropicalLongitude: tropSunLon, jd: sunriseJD)
        let festival = HinduCalendar.detectFestival(
            tithiNumber: num,
            month: month,
            siderealSolarLongitude: sidSunLon,
            region: region
        )

        return TithiAtSunriseResult(
            tithiNumber: num,
            tithiName: name,
            paksha: pakshaName,
            phaseDirection: direction,
            moonIllumination: illumination,
            isFastingDay: fastingType != nil || festival?.isFastingFestival == true,
            fastingType: fastingType,
            hoursToNextTithi: hoursToNext,
            nextTithiName: nextName,
            transitionDate: transitionDate,
            sunriseResult: sunResult,
            festivalName: festival?.name,
            lunarMonthName: month.displayName,
            transitionNote: note
        )
    }

    /// Variant that accepts a pre-computed sunrise/sunset (e.g., from WeatherKit).
    /// Avoids re-running the Meeus sunrise calculation when a more accurate
    /// value is already available from an external source.
    /// The existing `tithiAtSunrise(date:latitude:longitude:...)` is still
    /// used by `upcomingEvents()` for the 30-day scan (no network needed).
    static func tithiAtSunrise(
        sunriseDate: Date,
        sunsetDate: Date?,
        date: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current,
        region: HinduRegion = .panIndia,
        sunriseResult: SunriseSunsetResult? = nil
    ) -> TithiAtSunriseResult {
        let sunriseJD = Astro.julianDay(from: sunriseDate)

        let idx = tithiIndex(jd: sunriseJD)
        let num = idx + 1
        let name = tithiNames[idx]
        let pakshaName = paksha(forTithiNumber: num)
        let direction = phaseDirection(forTithiNumber: num)

        let sunsetJD = sunsetDate.map { Astro.julianDay(from: $0) } ?? (sunriseJD + 0.5)
        let noonJD = (sunriseJD + sunsetJD) / 2.0
        let illumination = LunarPosition.illuminationFraction(jd: noonJD) * 100.0

        let transitionJD = findNextTransition(fromJD: sunriseJD)
        let transitionDate = Astro.date(fromJulianDay: transitionJD)
        let nowJD = Astro.julianDay(from: Date())
        let hoursToNext = max(0, (transitionJD - nowJD) * 24.0)

        let nextIdx = (idx + 1) % 30
        let nextName = tithiNames[nextIdx]

        let fastingType = fastingTypeForTithi(num)

        let note = transitionNote(sunriseJD: sunriseJD, currentTithiNumber: num)

        let month = HinduCalendar.lunarMonth(jd: sunriseJD)
        let tropSunLon = SolarPosition.apparentLongitude(jd: sunriseJD)
        let sidSunLon = HinduCalendar.siderealLongitude(tropicalLongitude: tropSunLon, jd: sunriseJD)
        let festival = HinduCalendar.detectFestival(
            tithiNumber: num,
            month: month,
            siderealSolarLongitude: sidSunLon,
            region: region
        )

        return TithiAtSunriseResult(
            tithiNumber: num,
            tithiName: name,
            paksha: pakshaName,
            phaseDirection: direction,
            moonIllumination: illumination,
            isFastingDay: fastingType != nil || festival?.isFastingFestival == true,
            fastingType: fastingType,
            hoursToNextTithi: hoursToNext,
            nextTithiName: nextName,
            transitionDate: transitionDate,
            sunriseResult: sunriseResult,
            festivalName: festival?.name,
            lunarMonthName: month.displayName,
            transitionNote: note
        )
    }

    // MARK: - Transition Finding (Bisection)

    /// Find the next tithi transition after the given JD.
    /// Uses bisection method for ~1-second precision.
    static func findNextTransition(fromJD startJD: Double) -> Double {
        let startIdx = tithiIndex(jd: startJD)

        // Initial search: step forward in 1-hour increments to bracket the transition
        var lo = startJD
        var hi = startJD

        // Step up to 36 hours forward (most tithis are ~23-25 hours)
        let stepHours = 1.0 / 24.0  // 1 hour in JD
        for _ in 0..<36 * 2 {  // check every 30 min for 36 hours
            hi += stepHours * 0.5
            let currentIdx = tithiIndex(jd: hi)
            if currentIdx != startIdx {
                break
            }
            lo = hi
        }

        // Bisection: refine to ~1-second precision
        // 1 second ≈ 0.00001157 JD
        let precision = 0.00001  // ~0.86 seconds
        while (hi - lo) > precision {
            let mid = (lo + hi) / 2.0
            let midIdx = tithiIndex(jd: mid)
            if midIdx == startIdx {
                lo = mid
            } else {
                hi = mid
            }
        }

        return (lo + hi) / 2.0
    }

    // MARK: - Previous Transition (look backwards)

    /// Find when the previous tithi transition occurred (i.e., when the current tithi began).
    /// Searches backwards from the given JD using bisection.
    static func findPreviousTransition(fromJD startJD: Double) -> Double {
        let startIdx = tithiIndex(jd: startJD)

        // Step backwards in 30-min increments to bracket the transition
        var hi = startJD
        var lo = startJD
        let step = 0.5 / 24.0  // 30 min in JD

        for _ in 0..<72 {  // up to 36 hours back
            lo -= step
            if tithiIndex(jd: lo) != startIdx {
                break
            }
            hi = lo
        }

        // Bisection: refine to ~1-second precision
        let precision = 0.00001
        while (hi - lo) > precision {
            let mid = (lo + hi) / 2.0
            if tithiIndex(jd: mid) != startIdx {
                lo = mid
            } else {
                hi = mid
            }
        }

        return (lo + hi) / 2.0
    }

    /// Check if a fasting tithi recently ended before sunrise, or if the current
    /// fasting tithi barely survived to sunrise. Returns a short note for diaspora
    /// users, or nil if no boundary issue exists.
    /// Only triggers for fasting tithis (Ekadashi, Chaturthi, Trayodashi, Purnima, Amavasya).
    static func transitionNote(sunriseJD: Double, currentTithiNumber: Int) -> String? {
        let thresholdHours = 3.0

        // Case 1: A fasting tithi just ended before sunrise
        // The previous tithi = currentTithiNumber - 1 (wrapping 1 → 30)
        let prevTithiNumber = currentTithiNumber == 1 ? 30 : currentTithiNumber - 1
        if fastingTypeForTithi(prevTithiNumber) != nil {
            // Find when the current tithi began (= when the previous tithi ended)
            let transitionJD = findPreviousTransition(fromJD: sunriseJD)
            let hoursBeforeSunrise = (sunriseJD - transitionJD) * 24.0
            if hoursBeforeSunrise > 0 && hoursBeforeSunrise <= thresholdHours {
                let prevName = tithiNames[prevTithiNumber - 1]
                let h = Int(hoursBeforeSunrise)
                let m = Int((hoursBeforeSunrise - Double(h)) * 60)
                return "\(prevName) ended \(h)h \(m)m before sunrise. Observed as \(prevName) in IST."
            }
        }

        // Case 2: The current tithi IS a fasting tithi and it just barely started before sunrise
        if fastingTypeForTithi(currentTithiNumber) != nil {
            let transitionJD = findPreviousTransition(fromJD: sunriseJD)
            let hoursSinceStart = (sunriseJD - transitionJD) * 24.0
            if hoursSinceStart > 0 && hoursSinceStart <= thresholdHours {
                let currentName = tithiNames[currentTithiNumber - 1]
                let h = Int(hoursSinceStart)
                let m = Int((hoursSinceStart - Double(h)) * 60)
                return "\(currentName) began just \(h)h \(m)m before sunrise — a short \(currentName) day."
            }
        }

        return nil
    }

    // MARK: - Fasting Type Identification

    /// Returns the fasting type string if this tithi is a recognized fasting day.
    static func fastingTypeForTithi(_ tithiNumber: Int) -> String? {
        switch tithiNumber {
        case 4, 19:   return "chaturthi"     // Sankashti/Vinayaka Chaturthi
        case 11, 26:  return "ekadashi"      // Ekadashi
        case 13, 28:  return "pradosh"       // Pradosh Vrat (Trayodashi)
        case 15:      return "purnima"       // Full Moon
        case 30:      return "amavasya"      // New Moon
        default:      return nil
        }
    }

    /// Returns the deity associated with a fasting type.
    static func deity(forFastingType type: String) -> String {
        switch type {
        case "ekadashi":    return "Lord Vishnu"
        case "pradosh":     return "Lord Shiva"
        case "purnima":     return "Chandra Deva"
        case "amavasya":    return "Ancestors"
        case "chaturthi":   return "Lord Ganesha"
        default:            return ""
        }
    }

    /// Returns the significance text for a fasting type and paksha.
    static func significance(forFastingType type: String, paksha: String) -> String {
        switch type {
        case "ekadashi":
            return paksha == "Shukla"
                ? "The most sacred fasting day in Vaishnavism. Grain-free devotion to Lord Vishnu during the waxing moon brings spiritual merit and purification."
                : "Equally potent as Shukla Ekadashi. The waning moon Ekadashi deepens introspection and devotion to Lord Vishnu."
        case "pradosh":
            return "Pradosh Vrat falls on the 13th lunar day (Trayodashi). The twilight hour is especially sacred for Shiva worship, bringing removal of obstacles and divine grace."
        case "purnima":
            return "Purnima represents completeness, abundance and the full manifestation of lunar energy. Fasting on this day purifies the mind and honors Chandra Deva."
        case "amavasya":
            return "Amavasya is the darkest night, ideal for ancestral remembrance (Pitru Tarpan). Fasting cleanses karmic debts and honors departed souls."
        case "chaturthi":
            return "The 4th lunar day is sacred to Lord Ganesha, the remover of obstacles. Sankashti Chaturthi fasting brings success and wisdom."
        default:
            return ""
        }
    }

    // MARK: - Upcoming Events (30-day scan)

    /// Generate upcoming fasting events and festivals for the next N days.
    static func upcomingEvents(
        from date: Date,
        days: Int = 30,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current,
        region: HinduRegion = .panIndia
    ) -> [UpcomingEventData] {
        var events: [UpcomingEventData] = []
        let cal = Calendar(identifier: .gregorian)

        // Initialize month tracker for efficient lunar month caching
        let startJD = Astro.julianDay(from: date)
        var monthTracker = HinduCalendar.MonthTracker(startJD: startJD)
        var prevSiderealSolarLon: Double? = nil

        for dayOffset in 1...days {
            guard let targetDate = cal.date(byAdding: .day, value: dayOffset, to: date) else { continue }

            // Calculate sunrise & sunset for this day
            let sunResult = SunriseSunset.calculate(
                date: targetDate,
                latitude: latitude,
                longitude: longitude,
                timezone: timezone
            )

            // Get tithi at sunrise
            let sunriseDate = sunResult?.sunrise ?? targetDate
            let sunriseJD = Astro.julianDay(from: sunriseDate)
            let sunriseIdx = tithiIndex(jd: sunriseJD)

            // Use tithi prevailing at sunrise (Drik Panchang convention)
            let displayIdx = sunriseIdx
            let num = displayIdx + 1

            // Get lunar month and sidereal solar longitude
            let month = monthTracker.month(forJD: sunriseJD)
            let tropSunLon = SolarPosition.apparentLongitude(jd: sunriseJD)
            let sidSunLon = HinduCalendar.siderealLongitude(tropicalLongitude: tropSunLon, jd: sunriseJD)

            // Detect festival (region-filtered) using prevalent tithi
            let festival = HinduCalendar.detectFestival(
                tithiNumber: num,
                month: month,
                siderealSolarLongitude: sidSunLon,
                previousDaySiderealSolarLon: prevSiderealSolarLon,
                region: region
            )
            prevSiderealSolarLon = sidSunLon

            // Check if this is a regular fasting day or a festival
            let fastType = fastingTypeForTithi(num)
            let isFastingDay = fastType != nil
            let isFestival = festival != nil

            // Skip days that are neither fasting days nor festivals
            guard isFastingDay || isFestival else { continue }

            let pakshaName = paksha(forTithiNumber: num)
            let displayName = pakshaName + " " + tithiNames[displayIdx]
            // Illumination at solar noon for best daytime representation
            let eventSunsetJD = sunResult.flatMap { Astro.julianDay(from: $0.sunset) } ?? (sunriseJD + 0.5)
            let eventNoonJD = (sunriseJD + eventSunsetJD) / 2.0
            let illum = LunarPosition.illuminationFraction(jd: eventNoonJD) * 100.0

            // Use festival deity/significance when available, fall back to fasting type info
            let effectiveFastType = fastType ?? (festival?.isFastingFestival == true ? "festival" : "celebration")
            let effectiveDeity = festival?.deity ?? deity(forFastingType: effectiveFastType)
            let effectiveSignificance = festival?.significance ?? significance(forFastingType: effectiveFastType, paksha: pakshaName)

            let event = UpcomingEventData(
                tithiNumber: num,
                tithiName: displayName,
                date: targetDate,
                moonIllumination: illum,
                daysAway: dayOffset,
                fastingType: effectiveFastType,
                paksha: pakshaName,
                deity: effectiveDeity,
                significance: effectiveSignificance,
                festivalName: festival?.name,
                alternateNames: festival?.alternateNames ?? [],
                lunarMonthName: month.displayName
            )
            events.append(event)
        }

        return events
    }

    // MARK: - Dietary Rules

    /// Returns dietary rules based on the current tithi/fasting situation.
    static func dietaryRules(forFastingType type: String?, tithiNumber: Int = 0, festivalName: String? = nil) -> DietaryRulesData {
        guard let type = type else {
            return regularDayRules(tithiNumber: tithiNumber)
        }

        switch type {
        case "ekadashi":
            // Nirjala Ekadashi (Jyeshtha Shukla 11) = waterless fast — even more severe than
            // regular Ekadashi. Vyasa told Bhima that one Nirjala equals all 24 Ekadashis combined.
            let isNirjala = festivalName?.lowercased().contains("nirjala") == true

            if isNirjala {
                return DietaryRulesData(
                    title: "Nirjala Ekadashi — Absolute Fast",
                    subtitle: "The Bhima Ekadashi",
                    description: "Nirjala Ekadashi is the most austere of all 24 Ekadashis. Even water is forsworn from sunrise until the following sunrise. Vyasa told Bhima that observing this one fast equals the merit of all 24 Ekadashis combined.",
                    themeColor: "#A78BFA",
                    fastingGuidance: "nirjala",
                    allowed: [
                        "Nothing — complete abstinence from food and water",
                        "Tulsi water (a few drops) is permitted in some sampradayas",
                        "Parana (breaking fast) on Dwadashi, 2–3 h after sunrise"
                    ],
                    prohibited: [
                        "Water (strictly prohibited)",
                        "All food and drink",
                        "All grains, beans & lentils",
                        "Common salt",
                        "Onion & garlic"
                    ],
                    timing: "Fast begins at sunrise. Parana on Dwadashi — within the Dwadashi window (not after Trayodashi begins). Sipping Ganga jal or Tulsi water before bed is permitted in Gaudiya tradition.",
                    scriptureRef: "Mahabharata, Anushasana Parva — Vyasa to Bhima: 'Observe Nirjala Ekadashi once and gain the merit of all 24 Ekadashis.' Padma Purana, Uttara Khanda 53.",
                    warnings: [
                        DietaryWarning(level: .critical, message: "NIRJALA: Even water is strictly prohibited. This is the most severe fasting observance in the Vaishnava calendar. If you have diabetes, are pregnant, or have any medical condition, please consult your physician before observing this fast."),
                        DietaryWarning(level: .caution, message: "Parana must be performed within the Dwadashi window. Breaking fast after Trayodashi begins invalidates the vrat.")
                    ]
                )
            }

            // Padma Purana & Hari Bhakti Vilasa prescribe strict grain-free observance.
            // The 11th tithi is sacred to Vishnu — anna (grain) is believed to harbor
            // papa (sin) on this day. Even rice water is traditionally avoided.
            return DietaryRulesData(
                title: "Ekadashi — Grain-Free Fast",
                subtitle: "Vishnu Devotion",
                description: "The 11th tithi is sacred to Lord Vishnu. All grains, beans, and lentils must be avoided — they are said to harbor sin on this day. Sustain yourself with fruits, roots, and dairy.",
                themeColor: "#A78BFA",
                fastingGuidance: "ekadashi",
                allowed: [
                    "Fruits (banana, apple, pomegranate)",
                    "Milk, curd & paneer",
                    "Ghee & butter",
                    "Sabudana (sago/tapioca)",
                    "Singhare ka atta (water chestnut flour)",
                    "Kuttu ka atta (buckwheat flour)",
                    "Potatoes & sweet potatoes",
                    "Rock salt (sendha namak)",
                    "Dry fruits & nuts",
                    "Coconut (fresh & dried)"
                ],
                prohibited: [
                    "Rice, wheat & all grains",
                    "Dal, rajma & all legumes",
                    "Common salt (table salt)",
                    "Onion & garlic",
                    "Honey",
                    "Mustard oil & sesame seeds",
                    "Masoor dal (red lentil)",
                    "Brinjal (eggplant)"
                ],
                timing: "Begin fast at sunrise on Ekadashi. Break fast (Parana) next day during the Dwadashi window — typically 2–3 hours after sunrise.",
                scriptureRef: "Padma Purana — 'Among all fasts, Ekadashi is most dear to Vishnu.' Hari Bhakti Vilasa prescribes anna-tyaga (grain renunciation)."
            )
        case "pradosh":
            // Skanda Purana describes Pradosh as the twilight hour sacred to Shiva.
            // The fast runs from sunrise to after the twilight puja at moonrise.
            return DietaryRulesData(
                title: "Pradosh Vrat — Shiva Fast",
                subtitle: "Twilight Worship",
                description: "The 13th tithi (Trayodashi) is dedicated to Lord Shiva. Fast from sunrise until after the Pradosh Kaal puja at twilight. Break the fast with Shiva prasad.",
                themeColor: "#14B8A6",
                fastingGuidance: "pradosh",
                allowed: [
                    "Fruits (especially bel fruit)",
                    "Milk & panchamrit",
                    "Sabudana khichdi",
                    "Kuttu ka atta (buckwheat)",
                    "Potatoes & sweet potatoes",
                    "Coconut water",
                    "Dry fruits & makhana (fox nuts)",
                    "Rock salt (sendha namak)"
                ],
                prohibited: [
                    "Rice, wheat & all grains",
                    "Dal & legumes",
                    "Onion & garlic",
                    "Common salt",
                    "Non-vegetarian food",
                    "Alcohol & tobacco"
                ],
                timing: "Fast from sunrise. Perform Shiva puja during Pradosh Kaal (1.5 hours after sunset). Break fast after puja with prasad.",
                scriptureRef: "Skanda Purana — 'Shiva is especially pleased by worship during Pradosh Kaal on Trayodashi.'"
            )
        case "purnima":
            // Purnima (Full Moon) fasting is prescribed across Dharmashastra texts.
            // The mind is considered most agitated on Purnima — fasting calms Manas.
            // Satyanarayan Katha is traditionally performed on this day.
            return DietaryRulesData(
                title: "Purnima — Full Moon Fast",
                subtitle: "Lunar Cleanse",
                description: "The Full Moon amplifies mental energy (Manas). Fasting on this day calms the mind and purifies the body. Traditionally observed with Satyanarayan Puja.",
                themeColor: "#FBBF24",
                fastingGuidance: "purnima",
                allowed: [
                    "Fruits (one variety preferred)",
                    "Milk & lassi",
                    "One Sattvic meal after midday",
                    "Kheer or sheera as prasad",
                    "Ghee-based sweets",
                    "Coconut & dry fruits"
                ],
                prohibited: [
                    "Common salt",
                    "Onion & garlic",
                    "Non-vegetarian food",
                    "Fried or Rajasic food",
                    "Stale or leftover food",
                    "Tamasic food (fermented, reheated)",
                    "Alcohol & tobacco"
                ],
                timing: "Single meal after midday. Fruits and milk allowed in the morning. Avoid eating after sunset.",
                scriptureRef: "Chandogya Upanishad — 'The mind is made of food. By purifying food, memory and discrimination become clear.'"
            )
        case "amavasya":
            // Amavasya is the day of Pitru Tarpana (ancestral offerings).
            // The Vishnu Purana and Garuda Purana prescribe Shradh rituals.
            // Food offered to ancestors (pinda) follows strict Sattvic rules.
            return DietaryRulesData(
                title: "Amavasya — New Moon Fast",
                subtitle: "Pitru Tarpana (Ancestral Offering)",
                description: "The darkest night is sacred to the ancestors (Pitru Devata). Water and tarpana are offered. Fasting purifies the body for Shradh. Til (sesame) holds special significance.",
                themeColor: "#6366F1",
                fastingGuidance: "amavasya",
                allowed: [
                    "Water & herbal teas",
                    "Til (sesame seeds)",
                    "Rice (for Shradh Bhoj after tarpana)",
                    "Kheer prepared with milk & rice",
                    "Ghee",
                    "Banana & coconut"
                ],
                prohibited: [
                    "Onion & garlic",
                    "Masoor dal (red lentil)",
                    "Brinjal (eggplant)",
                    "Drumstick & bottle gourd",
                    "Non-vegetarian food",
                    "Common salt (use rock salt)",
                    "Food before tarpana is complete",
                    "Stale or leftover food"
                ],
                timing: "Water only until tarpana is performed. Shradh Bhoj (ancestral meal) may be taken after midday. Avoid eating after sunset.",
                scriptureRef: "Garuda Purana — 'Offerings made on Amavasya reach the ancestors directly.' Vishnu Purana prescribes til and water for tarpana."
            )
        case "chaturthi":
            // tithi 19 = Krishna Paksha Chaturthi = Sankashti (fast until moonrise, mandatory)
            // tithi 4  = Shukla Paksha Chaturthi  = Vinayaka (evening puja, no moonrise timing)
            let isSankashti = tithiNumber == 19
            return DietaryRulesData(
                title: isSankashti ? "Sankashti Chaturthi — Ganesha Fast" : "Vinayaka Chaturthi — Ganesha Puja",
                subtitle: isSankashti ? "Fast Until Moonrise" : "Vighneshwara Puja",
                description: isSankashti
                    ? "Krishna Paksha Chaturthi is Sankashti — the most potent monthly Ganesha fast. Observe a complete fast from sunrise and break only after sighting the moon and offering modak."
                    : "Shukla Paksha Chaturthi (Vinayaka) honors Lord Ganesha with puja and naivedya in the evening. The fast is observed until after the Ganesha aarti.",
                themeColor: "#FB923C",
                fastingGuidance: "chaturthi",
                allowed: [
                    "Modak (steamed rice/wheat dumpling — Ganesha's favourite naivedya)",
                    "Fruits (banana, coconut; durva grass for puja)",
                    "Milk, curd & paneer",
                    "Sabudana & kuttu preparations",
                    "Peanuts & coconut",
                    "Rock salt (sendha namak)",
                    "Dry fruits & makhana"
                ],
                prohibited: [
                    "Onion & garlic",
                    "Common salt",
                    "Non-vegetarian food",
                    "Tulsi (sacred basil) — not offered to Ganesha",
                    "Rice, wheat & grains (until fast is broken)",
                    "Alcohol & tobacco"
                ],
                timing: isSankashti
                    ? "Sankashti: Fast from sunrise until moonrise. Offer modak to Ganesha at moonrise. Sight the moon before eating — breaking fast before moonrise invalidates the vrat."
                    : "Vinayaka: Fast from sunrise until after the evening Ganesha puja (typically 1–2 h after sunset). Offer modak as naivedya before breaking fast.",
                scriptureRef: "Ganesha Purana — 'He who fasts on Chaturthi and worships Ganesha is freed from all obstacles.' Narada Purana lists Sankashti as one of the 16 sacred Ganesha observances.",
                warnings: isSankashti
                    ? [DietaryWarning(level: .caution, message: "Sankashti rule: the vrat is broken by sighting the moon, not by the clock. Breaking fast before moonrise — even if delayed — nullifies the vrat. Check your local moonrise time tonight.")]
                    : []
            )
        default:
            return DietaryRulesData(
                title: "Sacred Day Fast",
                subtitle: "Spiritual Practice",
                description: "Observe a Sattvic fast. Avoid grains, onion, garlic, and Tamasic food. Sustain with fruits, milk, and roots.",
                themeColor: "#D4AF37",
                fastingGuidance: type,
                allowed: [
                    "Fruits & dry fruits",
                    "Milk, ghee & paneer",
                    "Sabudana & kuttu preparations",
                    "Potatoes & sweet potatoes",
                    "Rock salt (sendha namak)"
                ],
                prohibited: [
                    "Grains & lentils",
                    "Onion & garlic",
                    "Common salt",
                    "Non-vegetarian food"
                ],
                timing: "Fast from sunrise. Break after performing the relevant puja.",
                scriptureRef: "Dharmashastra — Sattvic observance purifies body and mind."
            )
        }
    }
    
    /// Regular (non-fasting) day guidance varies by paksha.
    /// Ayurveda teaches that the waxing moon strengthens Kapha (nourishment)
    /// while the waning moon strengthens Vata (lightness, detox).
    private static func regularDayRules(tithiNumber: Int) -> DietaryRulesData {
        let isShukla = tithiNumber >= 1 && tithiNumber <= 15
        
        if isShukla {
            // Shukla Paksha: Kapha rises with the moon. Nourishing, building foods are favored.
            return DietaryRulesData(
                title: "Shukla Paksha — Nourishing Diet",
                subtitle: "Build & Strengthen",
                description: "The waxing moon increases Kapha and Ojas (vital energy). This fortnight favors nourishing, heavier foods that build strength and immunity.",
                themeColor: "#10B981",
                fastingGuidance: "regular",
                allowed: [
                    "Ghee & warm milk",
                    "Rice, wheat & millets",
                    "Moong dal & seasonal vegetables",
                    "Fresh fruits & curd",
                    "Nuts, seeds & dry fruits",
                    "Jaggery & honey",
                    "Sweet spices (cardamom, cinnamon, saffron)",
                    "Paneer & fresh cheese"
                ],
                prohibited: [
                    "Stale or leftover food",
                    "Excess cold or raw food",
                    "Tamasic food (meat, alcohol)"
                ],
                timing: "Eat the heaviest meal at midday when Agni (digestive fire) is strongest. Light dinner before sunset.",
                scriptureRef: "Charaka Samhita — 'During Shukla Paksha, Soma (lunar nectar) nourishes the body. Favor foods that build dhatu (tissues).'"
            )
        } else {
            // Krishna Paksha: Vata rises. Lighter, warmer, detoxifying foods.
            return DietaryRulesData(
                title: "Krishna Paksha — Light & Cleansing Diet",
                subtitle: "Purify & Simplify",
                description: "The waning moon increases Vata. This fortnight favors lighter, warmer foods that support detoxification and mental clarity.",
                themeColor: "#10B981",
                fastingGuidance: "regular",
                allowed: [
                    "Warm soups & khichdi",
                    "Steamed vegetables",
                    "Moong dal (easiest to digest)",
                    "Ghee (Vata-pacifying)",
                    "Ginger & turmeric tea",
                    "Light grains (rice, daliya)",
                    "Warm milk with haldi",
                    "Cooked fruits (stewed apple)"
                ],
                prohibited: [
                    "Heavy, fried or cold food",
                    "Raw salads & cold drinks",
                    "Tamasic food (meat, alcohol, stale food)"
                ],
                timing: "Eat warm, freshly cooked food. Avoid heavy meals after sunset. Sip warm water throughout the day.",
                scriptureRef: "Ashtanga Hridayam — 'When the moon wanes, Vata increases. Favor warm, unctuous, easily digested food to maintain balance.'"
            )
        }
    }
}

// MARK: - Result Types

struct TithiAtSunriseResult {
    let tithiNumber: Int
    let tithiName: String
    let paksha: String
    let phaseDirection: String
    let moonIllumination: Double
    let isFastingDay: Bool
    let fastingType: String?
    let hoursToNextTithi: Double
    let nextTithiName: String
    let transitionDate: Date
    let sunriseResult: SunriseSunsetResult?
    let festivalName: String?
    let lunarMonthName: String
    let transitionNote: String?
}

struct UpcomingEventData {
    let tithiNumber: Int
    let tithiName: String
    let date: Date
    let moonIllumination: Double
    let daysAway: Int
    let fastingType: String
    let paksha: String
    let deity: String
    let significance: String
    let festivalName: String?
    let alternateNames: [String]
    let lunarMonthName: String
}

struct DietaryRulesData {
    let title: String
    let subtitle: String
    let description: String
    let themeColor: String
    let fastingGuidance: String
    let allowed: [String]
    let prohibited: [String]
    let timing: String
    let scriptureRef: String
    let warnings: [DietaryWarning]

    init(
        title: String, subtitle: String, description: String,
        themeColor: String, fastingGuidance: String,
        allowed: [String], prohibited: [String],
        timing: String, scriptureRef: String,
        warnings: [DietaryWarning] = []
    ) {
        self.title = title; self.subtitle = subtitle; self.description = description
        self.themeColor = themeColor; self.fastingGuidance = fastingGuidance
        self.allowed = allowed; self.prohibited = prohibited
        self.timing = timing; self.scriptureRef = scriptureRef
        self.warnings = warnings
    }
}
