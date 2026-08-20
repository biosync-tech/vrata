//
//  SunriseSunset.swift
//  Vrata
//
//  Sunrise, sunset, and Brahma Muhurta calculations.
//  Based on Meeus "Astronomical Algorithms" Ch. 15.
//

import Foundation

struct SunriseSunsetResult {
    let sunrise: Date
    let sunset: Date
    let dayLengthHours: Double
    let brahmaMuhurtaStart: Date   // 96 min before sunrise
    let brahmaMuhurtaEnd: Date     // 48 min before sunrise
}

enum SunriseSunset {

    /// Standard altitude for sunrise/sunset accounting for refraction + solar semi-diameter.
    private static let standardAltitude = -0.8333  // degrees

    /// Calculate sunrise and sunset for a given date and location.
    /// Returns nil if sun doesn't rise or set (polar regions).
    ///
    /// Uses the Equation of Time approach for solar noon, then computes
    /// the hour angle for the standard altitude. This avoids the sidereal
    /// time interpolation issues of the RA/transit method.
    static func calculate(
        date: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current
    ) -> SunriseSunsetResult? {
        let cal = Calendar(identifier: .gregorian)
        let localComps = cal.dateComponents(in: timezone, from: date)

        // Build noon UTC for this local calendar day
        var noonComps = DateComponents()
        noonComps.year = localComps.year
        noonComps.month = localComps.month
        noonComps.day = localComps.day
        noonComps.hour = 12
        noonComps.minute = 0
        noonComps.second = 0
        noonComps.timeZone = TimeZone(identifier: "UTC")
        guard let noonDate = cal.date(from: noonComps) else { return nil }
        let jdNoon = Astro.julianDay(from: noonDate)

        let latRad = Astro.rad(latitude)
        let h0 = Astro.rad(standardAltitude)

        // Solar noon via Equation of Time: more accurate than RA/transit for single-day
        let eot = SolarPosition.equationOfTime(jd: jdNoon) // minutes
        let solarNoonUT = 12.0 - eot / 60.0 - longitude / 15.0  // hours UT

        // Declination at noon for hour angle calculation
        let dec0 = SolarPosition.declination(jd: jdNoon)
        let decRad0 = Astro.rad(dec0)

        let cosH0 = (sin(h0) - sin(latRad) * sin(decRad0))
            / (cos(latRad) * cos(decRad0))
        guard cosH0 >= -1 && cosH0 <= 1 else { return nil }

        let H0hours = Astro.deg(acos(cosH0)) / 15.0  // hour angle in hours

        let approxSunriseUT = solarNoonUT - H0hours  // hours UT
        let approxSunsetUT = solarNoonUT + H0hours   // hours UT

        let jd0 = floor(jdNoon - 0.5) + 0.5  // JD at 0h UT

        // Second pass: recompute declination at the approximate rise/set
        // times. The sun moves ~1° in declination per day, so using the
        // actual declination at sunrise/sunset (several hours from noon)
        // improves accuracy by ~30-60 seconds.
        let jdRise = jd0 + approxSunriseUT / 24.0
        let jdSet = jd0 + approxSunsetUT / 24.0

        let decRise = Astro.rad(SolarPosition.declination(jd: jdRise))
        let cosHR = (sin(h0) - sin(latRad) * sin(decRise))
            / (cos(latRad) * cos(decRise))
        let HRhours = (cosHR >= -1 && cosHR <= 1)
            ? Astro.deg(acos(cosHR)) / 15.0 : H0hours

        let decSet = Astro.rad(SolarPosition.declination(jd: jdSet))
        let cosHS = (sin(h0) - sin(latRad) * sin(decSet))
            / (cos(latRad) * cos(decSet))
        let HShours = (cosHS >= -1 && cosHS <= 1)
            ? Astro.deg(acos(cosHS)) / 15.0 : H0hours

        let sunriseUT = solarNoonUT - HRhours
        let sunsetUT = solarNoonUT + HShours

        // Convert UT hours to Date objects
        let sunriseDate = Astro.date(fromJulianDay: jd0 + sunriseUT / 24.0)
        let sunsetDate = Astro.date(fromJulianDay: jd0 + sunsetUT / 24.0)

        let dayLength = HRhours + HShours

        // Brahma Muhurta: 96 minutes before sunrise to 48 minutes before sunrise
        let bmStart = sunriseDate.addingTimeInterval(-96 * 60)
        let bmEnd = sunriseDate.addingTimeInterval(-48 * 60)

        return SunriseSunsetResult(
            sunrise: sunriseDate,
            sunset: sunsetDate,
            dayLengthHours: dayLength > 0 ? dayLength : dayLength + 24,
            brahmaMuhurtaStart: bmStart,
            brahmaMuhurtaEnd: bmEnd
        )
    }

    // MARK: - Moonrise / Moonset
    
    /// Calculate moonrise and moonset for a given date and location.
    ///
    /// The moon moves ~13° per day vs the sun's ~1°, so the simple single-pass
    /// method used for sunrise/sunset doesn't work. Instead we scan hourly to
    /// find altitude sign changes, then bisect to refine.
    ///
    /// Returns nil components if the moon doesn't rise or set on the calendar day
    /// (common near polar latitudes, or when moonrise shifts past midnight).
    static func moonRiseSet(
        date: Date,
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current
    ) -> MoonRiseSetResult {
        let cal = Calendar(identifier: .gregorian)
        let localComps = cal.dateComponents(in: timezone, from: date)
        
        // Build start of local day (00:00) in UTC
        var startComps = DateComponents()
        startComps.year = localComps.year
        startComps.month = localComps.month
        startComps.day = localComps.day
        startComps.hour = 0
        startComps.minute = 0
        startComps.second = 0
        startComps.timeZone = timezone
        guard let dayStart = cal.date(from: startComps) else {
            return MoonRiseSetResult(moonrise: nil, moonset: nil)
        }
        
        let latRad = Astro.rad(latitude)
        
        // Scan 25 hourly points (0h through 24h local time) for altitude sign changes
        var altitudes: [Double] = []
        for hour in 0...24 {
            let t = dayStart.addingTimeInterval(Double(hour) * 3600)
            let alt = moonAltitude(at: t, latitude: latRad, longitude: longitude)
            altitudes.append(alt)
        }
        
        var moonrise: Date? = nil
        var moonset: Date? = nil
        
        for hour in 0..<24 {
            let alt0 = altitudes[hour]
            let alt1 = altitudes[hour + 1]
            
            if alt0 < 0 && alt1 >= 0 && moonrise == nil {
                // Rising event — bisect to find exact time
                let t0 = dayStart.addingTimeInterval(Double(hour) * 3600)
                moonrise = bisectMoonEvent(
                    t0: t0, t1: t0.addingTimeInterval(3600),
                    latitude: latRad, longitude: longitude,
                    isRising: true
                )
            } else if alt0 >= 0 && alt1 < 0 && moonset == nil {
                // Setting event
                let t0 = dayStart.addingTimeInterval(Double(hour) * 3600)
                moonset = bisectMoonEvent(
                    t0: t0, t1: t0.addingTimeInterval(3600),
                    latitude: latRad, longitude: longitude,
                    isRising: false
                )
            }
        }
        
        return MoonRiseSetResult(moonrise: moonrise, moonset: moonset)
    }
    
    /// Moon's topocentric altitude (degrees) at a given instant.
    /// Accounts for horizontal parallax (the moon is close enough that parallax matters)
    /// and standard atmospheric refraction at the horizon (~0.5667°).
    private static func moonAltitude(
        at date: Date,
        latitude latRad: Double,
        longitude: Double
    ) -> Double {
        let jd = Astro.julianDay(from: date)
        
        let ra = Astro.rad(LunarPosition.rightAscension(jd: jd))
        let dec = Astro.rad(LunarPosition.declination(jd: jd))
        let hp = LunarPosition.horizontalParallax(jd: jd)
        
        // Local hour angle
        let gmst = Astro.greenwichMeanSiderealTime(jd: jd)
        let lha = Astro.rad(Astro.normalize(degrees: gmst + longitude - Astro.deg(ra)))
        
        // Geometric altitude
        let sinAlt = sin(latRad) * sin(dec) + cos(latRad) * cos(dec) * cos(lha)
        let altDeg = Astro.deg(asin(sinAlt))
        
        // Moon's rise/set altitude: -(horizontal parallax) + refraction (~0.5667°)
        // We compare altitude to 0 after subtracting the threshold
        // Standard: moon rises when center is at altitude = 0.125° - parallax
        // Simplified: return altitude adjusted by the standard moon rise threshold
        let threshold = 0.7275 * hp - 0.5667  // Meeus: moon rise altitude correction
        return altDeg - threshold
    }
    
    /// Bisect within a 1-hour window to find exact moonrise or moonset time (~1 minute accuracy).
    private static func bisectMoonEvent(
        t0: Date,
        t1: Date,
        latitude latRad: Double,
        longitude: Double,
        isRising: Bool
    ) -> Date {
        var lo = t0
        var hi = t1
        
        // 12 iterations: 3600s / 2^12 ≈ 0.88s precision
        for _ in 0..<12 {
            let mid = lo.addingTimeInterval(hi.timeIntervalSince(lo) / 2)
            let alt = moonAltitude(at: mid, latitude: latRad, longitude: longitude)
            
            if isRising {
                if alt < 0 { lo = mid } else { hi = mid }
            } else {
                if alt >= 0 { lo = mid } else { hi = mid }
            }
        }
        
        return lo.addingTimeInterval(hi.timeIntervalSince(lo) / 2)
    }
}

struct MoonRiseSetResult {
    let moonrise: Date?
    let moonset: Date?
}
