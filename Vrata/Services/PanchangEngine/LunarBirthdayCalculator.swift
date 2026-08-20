//
//  LunarBirthdayCalculator.swift
//  Vrata
//
//  Computes Janma Tithi (birth lunar day) and Janma Nakshatra (birth star)
//  from a Gregorian birth date, then finds next occurrence dates.
//
//  System: Lahiri ayanamsa (Drik Panchang standard), Amanta lunar months.
//  Birth location: geographic center of India (20.59°N, 78.96°E) — standard
//  convention for diaspora users born in India.
//

import Foundation

enum LunarBirthdayCalculator {

    // MARK: - 27 Nakshatras (lunar mansions), Lahiri sidereal order

    static let nakshatraNames: [String] = [
        "Ashwini", "Bharani", "Krittika", "Rohini", "Mrigashira",
        "Ardra", "Punarvasu", "Pushya", "Ashlesha", "Magha",
        "Purva Phalguni", "Uttara Phalguni", "Hasta", "Chitra", "Swati",
        "Vishakha", "Anuradha", "Jyeshtha", "Mula", "Purva Ashadha",
        "Uttara Ashadha", "Shravana", "Dhanishtha", "Shatabhisha",
        "Purva Bhadrapada", "Uttara Bhadrapada", "Revati"
    ]

    /// Ruling deity for each of the 27 nakshatras (Vedic jyotish convention).
    static let nakshatraDeities: [String] = [
        "Ashvins", "Yama", "Agni", "Brahma", "Soma",
        "Rudra", "Aditi", "Brihaspati", "Sarpa", "Pitrs",
        "Bhaga", "Aryaman", "Savita", "Vishwakarma", "Vayu",
        "Indra-Agni", "Mitra", "Indra", "Nirrti", "Apas",
        "Vishvadevas", "Vishnu", "Vasus", "Varuna",
        "Aja Ekapada", "Ahirbudhnya", "Pushan"
    ]

    /// Each nakshatra spans 360°/27 = 13.333° of sidereal longitude.
    private static let nakshatraSpan: Double = 360.0 / 27.0

    // Geographic center of India — used as birth-location reference.
    private static let indiaLat = 20.5937
    private static let indiaLon = 78.9629

    // MARK: - Nakshatra Calculation

    /// Nakshatra index (0–26) at a given Julian Day, using Lahiri ayanamsa.
    static func nakshatraIndex(jd: Double) -> Int {
        let tropicalMoonLon = LunarPosition.apparentLongitude(jd: jd)
        let ayanamsa = HinduCalendar.lahiriAyanamsa(jd: jd)
        let siderealMoonLon = Astro.normalize(degrees: tropicalMoonLon - ayanamsa)
        return Int(siderealMoonLon / nakshatraSpan) % 27
    }

    // MARK: - Birth Lunar Data

    struct BirthLunarData: Equatable, Sendable {
        let tithiNumber: Int
        let tithiName: String
        let paksha: String
        let hinduMonth: HinduCalendar.HinduMonth
        let nakshatraIndex: Int
        let nakshatraName: String
        let nakshatraDeity: String      // Ruling deity of the birth star
        let moonIllumination: Double   // 0–100% — moon phase at birth sunrise

        /// Day number relative to its paksha (1–15).
        var pakshaDay: Int {
            tithiNumber <= 15 ? tithiNumber : tithiNumber - 15
        }
    }

    /// Compute Janma Tithi and Janma Nakshatra from a Gregorian birth date.
    /// Sunrise is calculated at India's geographic center (IST), which is the
    /// conventional reference for diaspora users born in India.
    static func computeBirthData(birthDate: Date) -> BirthLunarData {
        let indiaTimeZone = TimeZone(identifier: "Asia/Kolkata") ?? .current

        let sunResult = SunriseSunset.calculate(
            date: birthDate,
            latitude: indiaLat,
            longitude: indiaLon,
            timezone: indiaTimeZone
        )
        let sunriseDate = sunResult?.sunrise ?? birthDate
        let sunriseJD = Astro.julianDay(from: sunriseDate)

        let tithiIdx = TithiCalculator.tithiIndex(jd: sunriseJD)
        let tithiNum = tithiIdx + 1
        let tithiName = TithiCalculator.tithiNames[tithiIdx]
        let paksha = TithiCalculator.paksha(forTithiNumber: tithiNum)
        let hinduMonth = HinduCalendar.lunarMonth(jd: sunriseJD)

        // Illumination at solar noon gives the most representative phase for the day
        let sunsetJD = sunResult.flatMap { Astro.julianDay(from: $0.sunset) } ?? (sunriseJD + 0.5)
        let noonJD = (sunriseJD + sunsetJD) / 2.0
        let illumination = LunarPosition.illuminationFraction(jd: noonJD) * 100.0

        let naksIdx = nakshatraIndex(jd: sunriseJD)

        return BirthLunarData(
            tithiNumber: tithiNum,
            tithiName: tithiName,
            paksha: paksha,
            hinduMonth: hinduMonth,
            nakshatraIndex: naksIdx,
            nakshatraName: nakshatraNames[naksIdx],
            nakshatraDeity: nakshatraDeities[naksIdx],
            moonIllumination: illumination
        )
    }

    // MARK: - Next Birthday Results

    struct BirthdayResult: Sendable {
        /// Next Gregorian date the same tithi falls in the same Hindu lunar month.
        let tithiBirthday: Date?
        /// True when the exact tithi was absent (kshaya) and an adjacent tithi was used.
        let tithiIsApproximate: Bool
        /// Next date the Moon enters the birth nakshatra AND is in the birth Hindu month.
        /// This is the traditional annual Janma Nakshatra celebration.
        let annualNakshatraBirthday: Date?
    }

    /// Compute both next birthday dates from today.
    /// - Tithi birthday: up to 400-day scan (handles Adhika Maas years); kshaya fallback included.
    /// - Annual nakshatra birthday: scans for Moon in birth star during birth Hindu month.
    static func findNextBirthdays(
        birthData: BirthLunarData,
        from startDate: Date = Date(),
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current
    ) -> BirthdayResult {
        let (tithiDate, isApprox) = findNextTithiBirthday(
            tithiNumber: birthData.tithiNumber,
            hinduMonth: birthData.hinduMonth,
            from: startDate,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone
        )

        let nakshatraDate = findAnnualNakshatraBirthday(
            nakshatraIndex: birthData.nakshatraIndex,
            hinduMonth: birthData.hinduMonth,
            from: startDate
        )

        return BirthdayResult(
            tithiBirthday: tithiDate,
            tithiIsApproximate: isApprox,
            annualNakshatraBirthday: nakshatraDate
        )
    }

    // MARK: - Tithi Birthday Scan (up to 400 days)

    /// Returns (date, isApproximate). isApproximate is true when the exact birth tithi
    /// is kshaya (skipped) in the target month and an adjacent tithi was substituted.
    private static func findNextTithiBirthday(
        tithiNumber: Int,
        hinduMonth: HinduCalendar.HinduMonth,
        from startDate: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone
    ) -> (Date?, Bool) {
        // Primary pass: exact tithi + month match
        if let exact = scanTithiForward(
            tithiNumber: tithiNumber,
            hinduMonth: hinduMonth,
            from: startDate,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone,
            days: 400
        ) {
            return (exact, false)
        }

        // Kshaya fallback: the birth tithi may be skipped (kshaya) in some years.
        // Try the adjacent tithis within the same month — prefer the one before.
        let prevTithi = tithiNumber == 1 ? 30 : tithiNumber - 1
        let nextTithi = tithiNumber == 30 ? 1 : tithiNumber + 1

        if let prev = scanTithiForward(
            tithiNumber: prevTithi, hinduMonth: hinduMonth,
            from: startDate, latitude: latitude, longitude: longitude,
            timezone: timezone, days: 400
        ) {
            return (prev, true)
        }

        if let next = scanTithiForward(
            tithiNumber: nextTithi, hinduMonth: hinduMonth,
            from: startDate, latitude: latitude, longitude: longitude,
            timezone: timezone, days: 400
        ) {
            return (next, true)
        }

        return (nil, false)
    }

    private static func scanTithiForward(
        tithiNumber: Int,
        hinduMonth: HinduCalendar.HinduMonth,
        from startDate: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone,
        days: Int
    ) -> Date? {
        let cal = Calendar(identifier: .gregorian)
        let startJD = Astro.julianDay(from: startDate)
        var monthTracker = HinduCalendar.MonthTracker(startJD: startJD)

        for dayOffset in 1...days {
            guard let targetDate = cal.date(byAdding: .day, value: dayOffset, to: startDate) else { continue }

            let sunResult = SunriseSunset.calculate(
                date: targetDate,
                latitude: latitude,
                longitude: longitude,
                timezone: timezone
            )
            let sunriseDate = sunResult?.sunrise ?? targetDate
            let sunriseJD = Astro.julianDay(from: sunriseDate)

            let dayTithi = TithiCalculator.tithiNumber(jd: sunriseJD)
            let dayMonth = monthTracker.month(forJD: sunriseJD)

            if dayTithi == tithiNumber && dayMonth == hinduMonth {
                return targetDate
            }
        }
        return nil
    }

    // MARK: - Annual Nakshatra Birthday

    /// Finds the next date the Moon enters the birth nakshatra while also being
    /// in the birth Hindu lunar month. This is the once-per-year "Janma Nakshatra"
    /// celebration used in South Indian and Telugu/Kannada traditions.
    private static func findAnnualNakshatraBirthday(
        nakshatraIndex targetIdx: Int,
        hinduMonth targetMonth: HinduCalendar.HinduMonth,
        from startDate: Date
    ) -> Date? {
        // Moon visits each nakshatra roughly once per 27.3 days.
        // Scan up to 400 days to find the occurrence that lands in the birth month.
        let startJD = Astro.julianDay(from: startDate) + 0.5
        let step = 4.0 / 24.0      // 4-hour steps
        let maxSteps = 400 * 6

        var prevIdx = nakshatraIndex(jd: startJD)

        for i in 1...maxSteps {
            let jd = startJD + Double(i) * step
            let idx = nakshatraIndex(jd: jd)

            if idx == targetIdx && prevIdx != targetIdx {
                // Moon just entered the birth nakshatra — check Hindu month
                let month = HinduCalendar.lunarMonth(jd: jd)
                if month == targetMonth {
                    // Bisect to the precise ingress moment (~1.4-minute precision)
                    var lo = jd - step
                    var hi = jd
                    while (hi - lo) > 0.001 {
                        let mid = (lo + hi) / 2.0
                        if nakshatraIndex(jd: mid) != targetIdx { lo = mid } else { hi = mid }
                    }
                    return Astro.date(fromJulianDay: (lo + hi) / 2.0)
                }
            }
            prevIdx = idx
        }
        return nil
    }
}
