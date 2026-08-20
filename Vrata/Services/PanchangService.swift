//
//  PanchangService.swift
//  Vrata
//
//  Orchestrator that ties LocationManager + astronomical engine + model types.
//  Calculates today's tithi, solar data, dietary rules, and upcoming events.
//

import Foundation

enum PanchangService {

    // MARK: - Nakshatra Names (27 lunar mansions, starting from 0° sidereal)
    static let nakshatraNames: [String] = [
        "Ashwini", "Bharani", "Krittika", "Rohini", "Mrigashira",
        "Ardra", "Punarvasu", "Pushya", "Ashlesha", "Magha",
        "Purva Phalguni", "Uttara Phalguni", "Hasta", "Chitra", "Swati",
        "Vishakha", "Anuradha", "Jyeshtha", "Mula", "Purva Ashadha",
        "Uttara Ashadha", "Shravana", "Dhanishta", "Shatabhisha", "Purva Bhadrapada",
        "Uttara Bhadrapada", "Revati"
    ]

    /// Compute nakshatra from sidereal moon longitude.
    /// Each nakshatra spans 360°/27 = 13.333° of the sidereal zodiac.
    static func nakshatra(siderealMoonLongitude: Double) -> String {
        let normalized = Astro.normalize(degrees: siderealMoonLongitude)
        let index = Int(normalized / (360.0 / 27.0)) % 27
        return nakshatraNames[index]
    }

    /// Calculate all panchang data for today at the given location.
    /// Async because it may fetch celestial data from WeatherKit.
    static func calculateToday(
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current,
        region: HinduRegion = .panIndia
    ) async -> PanchangResult {
        let now = Date()

        // Fetch celestial times (WeatherKit with Meeus fallback)
        let celestial = await CelestialDataProvider.fetchToday(
            latitude: latitude,
            longitude: longitude,
            timezone: timezone
        )

        // Tithi at sunrise using the best available sunrise time
        let tithi: TithiAtSunriseResult
        if let sunResult = celestial.sunriseResult {
            tithi = TithiCalculator.tithiAtSunrise(
                sunriseDate: sunResult.sunrise,
                sunsetDate: sunResult.sunset,
                date: now,
                latitude: latitude,
                longitude: longitude,
                timezone: timezone,
                region: region,
                sunriseResult: sunResult
            )
        } else {
            // Polar fallback: use existing method
            tithi = TithiCalculator.tithiAtSunrise(
                date: now,
                latitude: latitude,
                longitude: longitude,
                timezone: timezone,
                region: region
            )
        }

        // Build TithiData model
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = "yyyy-MM-dd"

        let descSuffix: String
        if let festival = tithi.festivalName {
            descSuffix = festival + "."
        } else if tithi.isFastingDay {
            descSuffix = "A sacred fasting day."
        } else {
            descSuffix = "A regular lunar day."
        }

        // Compute nakshatra at sunrise
        let sunriseDate = tithi.sunriseResult?.sunrise ?? now
        let sunriseJD = Astro.julianDay(from: sunriseDate)
        let tropicalMoonLon = LunarPosition.apparentLongitude(jd: sunriseJD)
        let siderealMoonLon = HinduCalendar.siderealLongitude(tropicalLongitude: tropicalMoonLon, jd: sunriseJD)
        let nakshatraName = Self.nakshatra(siderealMoonLongitude: siderealMoonLon)

        let tithiData = TithiData(
            tithiNumber: tithi.tithiNumber,
            tithiName: tithi.tithiName,
            paksha: tithi.paksha,
            moonIllumination: tithi.moonIllumination,
            isFastingDay: tithi.isFastingDay,
            fastingType: tithi.fastingType,
            date: dateFormatter.string(from: now),
            description: "\(tithi.paksha) Paksha - \(tithi.tithiName). " + descSuffix,
            phaseDirection: tithi.phaseDirection,
            hoursToNextTithi: tithi.hoursToNextTithi,
            nextTithiName: tithi.nextTithiName,
            nextTithiDate: tithi.transitionDate,
            festivalName: tithi.festivalName,
            lunarMonthName: tithi.lunarMonthName,
            nakshatraName: nakshatraName,
            transitionNote: tithi.transitionNote
        )

        // Build SolarData model
        let timeFormatter = DateFormatter()
        timeFormatter.locale = Locale(identifier: "en_US_POSIX")
        timeFormatter.dateFormat = "hh:mm a"
        timeFormatter.timeZone = timezone

        let tzAbbr = timezone.abbreviation() ?? "LT"

        let moonriseStr = celestial.moonrise.map { timeFormatter.string(from: $0) }
        let moonsetStr = celestial.moonset.map { timeFormatter.string(from: $0) }

        // Moon phase SF Symbol: use WeatherKit's symbol when available,
        // otherwise compute from illumination + phase direction
        let moonSymbol = celestial.moonPhaseSymbol
            ?? Self.moonPhaseSymbol(
                illumination: tithi.moonIllumination,
                isWaxing: tithi.phaseDirection == "Waxing"
            )

        let solarData: SolarData
        if let sun = celestial.sunriseResult {
            let solarNoon = celestial.solarNoon
                ?? sun.sunrise.addingTimeInterval(sun.dayLengthHours * 3600 / 2.0)
            solarData = SolarData(
                sunriseFormatted: timeFormatter.string(from: sun.sunrise),
                sunsetFormatted: timeFormatter.string(from: sun.sunset),
                solarNoonFormatted: timeFormatter.string(from: solarNoon),
                dayLengthHours: sun.dayLengthHours,
                brahmaMuhurta: BrahmaMuhurta(
                    startFormatted: timeFormatter.string(from: sun.brahmaMuhurtaStart),
                    endFormatted: timeFormatter.string(from: sun.brahmaMuhurtaEnd),
                    description: "The most auspicious time for meditation and spiritual practice"
                ),
                timezone: tzAbbr,
                moonriseFormatted: moonriseStr,
                moonsetFormatted: moonsetStr,
                moonPhaseSymbol: moonSymbol,
                dataSource: celestial.source.rawValue
            )
        } else {
            // Polar fallback
            solarData = .sample
        }

        // Dietary rules
        let dietaryData = TithiCalculator.dietaryRules(
            forFastingType: tithi.fastingType,
            tithiNumber: tithi.tithiNumber,
            festivalName: tithi.festivalName
        )

        // Weekday-specific warnings for Pradosh (Shani / Som Pradosh carry extra significance)
        let weekday = Calendar.current.component(.weekday, from: now)
        var extraWarnings: [DietaryWarning] = []
        if tithi.fastingType == "pradosh" {
            if weekday == 7 {
                extraWarnings.append(DietaryWarning(level: .info, message: "Shani Pradosh — Saturday Pradosh is especially auspicious for resolving Saturn karmas and material obstacles. Offer til (sesame) and blue flowers to Shiva during Pradosh Kaal."))
            } else if weekday == 2 {
                extraWarnings.append(DietaryWarning(level: .info, message: "Som Pradosh — Monday Pradosh is doubly sacred: Monday belongs to both Shiva (Someshwara) and Chandra Deva. Particularly auspicious for all prayers and healing intentions."))
            }
        }

        let dietaryRules = DietaryRules(
            title: dietaryData.title,
            subtitle: dietaryData.subtitle,
            description: dietaryData.description,
            themeColor: dietaryData.themeColor,
            fastingGuidance: dietaryData.fastingGuidance,
            allowed: dietaryData.allowed,
            prohibited: dietaryData.prohibited,
            timing: dietaryData.timing,
            scriptureRef: dietaryData.scriptureRef,
            warnings: dietaryData.warnings + extraWarnings
        )

        // Upcoming events (30-day scan)
        let upcomingData = TithiCalculator.upcomingEvents(
            from: now,
            days: 30,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone,
            region: region
        )

        let eventDateFormatter = DateFormatter()
        eventDateFormatter.locale = Locale(identifier: "en_US_POSIX")
        eventDateFormatter.dateFormat = "yyyy-MM-dd"

        let upcomingEvents: [UpcomingEvent] = upcomingData.map { data in
            UpcomingEvent(
                tithiNumber: data.tithiNumber,
                tithiName: data.tithiName,
                date: eventDateFormatter.string(from: data.date),
                moonIllumination: data.moonIllumination,
                daysAway: data.daysAway,
                fastingType: data.fastingType,
                paksha: data.paksha,
                deity: data.deity,
                significance: data.significance,
                festivalName: data.festivalName,
                alternateNames: data.alternateNames,
                lunarMonthName: data.lunarMonthName
            )
        }

        return PanchangResult(
            tithiData: tithiData,
            solarData: solarData,
            dietaryRules: dietaryRules,
            upcomingEvents: upcomingEvents
        )
    }

    // MARK: - Moon Phase SF Symbol (fallback when WeatherKit unavailable)

    /// Maps illumination percentage + waxing/waning to the standard 8-phase SF Symbol.
    /// These match the names from WeatherKit's MoonPhase.symbolName.
    static func moonPhaseSymbol(illumination: Double, isWaxing: Bool) -> String {
        switch illumination {
        case 0..<1.5:
            return "moonphase.new.moon"
        case 1.5..<35:
            return isWaxing ? "moonphase.waxing.crescent" : "moonphase.waning.crescent"
        case 35..<65:
            return isWaxing ? "moonphase.first.quarter" : "moonphase.last.quarter"
        case 65..<98.5:
            return isWaxing ? "moonphase.waxing.gibbous" : "moonphase.waning.gibbous"
        default:
            return "moonphase.full.moon"
        }
    }
}

struct PanchangResult {
    let tithiData: TithiData
    let solarData: SolarData
    let dietaryRules: DietaryRules
    let upcomingEvents: [UpcomingEvent]
}
