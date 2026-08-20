//
//  AstronomicalConstants.swift
//  Vrata
//
//  Julian Day conversions, nutation, and astronomical helpers.
//  Based on Jean Meeus "Astronomical Algorithms" (2nd ed.)
//

import Foundation

enum Astro {

    // MARK: - Julian Day Number (Meeus Ch. 7)

    /// Convert a Date (UTC) to Julian Day Number.
    static func julianDay(from date: Date) -> Double {
        let cal = Calendar(identifier: .gregorian)
        let comps = cal.dateComponents(in: TimeZone(identifier: "UTC")!, from: date)

        var Y = Double(comps.year!)
        var M = Double(comps.month!)
        let D = Double(comps.day!)
            + Double(comps.hour ?? 0) / 24.0
            + Double(comps.minute ?? 0) / 1440.0
            + Double(comps.second ?? 0) / 86400.0

        if M <= 2 {
            Y -= 1
            M += 12
        }

        let A = floor(Y / 100.0)
        let B = 2.0 - A + floor(A / 4.0)

        return floor(365.25 * (Y + 4716.0))
            + floor(30.6001 * (M + 1.0))
            + D + B - 1524.5
    }

    /// Convert Julian Day Number back to a Date (UTC).
    static func date(fromJulianDay jd: Double) -> Date {
        let z = floor(jd + 0.5)
        let f = (jd + 0.5) - z

        let a: Double
        if z < 2299161 {
            a = z
        } else {
            let alpha = floor((z - 1867216.25) / 36524.25)
            a = z + 1 + alpha - floor(alpha / 4.0)
        }

        let b = a + 1524
        let c = floor((b - 122.1) / 365.25)
        let d = floor(365.25 * c)
        let e = floor((b - d) / 30.6001)

        let day = b - d - floor(30.6001 * e) + f
        let month: Double = e < 14 ? e - 1 : e - 13
        let year: Double = month > 2 ? c - 4716 : c - 4715

        let wholeDay = Int(day)
        let fracDay = day - Double(wholeDay)
        let hour = Int(fracDay * 24)
        let minute = Int((fracDay * 24 - Double(hour)) * 60)
        let second = Int(((fracDay * 24 - Double(hour)) * 60 - Double(minute)) * 60)

        var comps = DateComponents()
        comps.year = Int(year)
        comps.month = Int(month)
        comps.day = wholeDay
        comps.hour = hour
        comps.minute = minute
        comps.second = second
        comps.timeZone = TimeZone(identifier: "UTC")

        return Calendar(identifier: .gregorian).date(from: comps) ?? Date()
    }

    // MARK: - Julian Centuries

    /// Julian centuries from J2000.0 epoch (JD 2451545.0).
    static func julianCenturies(jd: Double) -> Double {
        (jd - 2451545.0) / 36525.0
    }

    // MARK: - Nutation (Meeus Ch. 22, principal terms)

    /// Nutation in longitude (arcseconds) and obliquity (arcseconds).
    static func nutation(T: Double) -> (deltaPsi: Double, deltaEpsilon: Double) {
        // Fundamental arguments (degrees)
        let omega = 125.04452 - 1934.136261 * T
        let L = 280.4665 + 36000.7698 * T        // Sun mean longitude
        let Lp = 218.3165 + 481267.8813 * T       // Moon mean longitude

        let omegaRad = omega * .pi / 180
        let twoLRad = (2 * L) * .pi / 180
        let twoLpRad = (2 * Lp) * .pi / 180

        // Principal terms only (accuracy ~0.5 arcsec)
        let deltaPsi = -17.20 * sin(omegaRad)
            - 1.32 * sin(twoLRad)
            - 0.23 * sin(twoLpRad)
            + 0.21 * sin(2 * omegaRad)

        let deltaEpsilon = 9.20 * cos(omegaRad)
            + 0.57 * cos(twoLRad)
            + 0.10 * cos(twoLpRad)
            - 0.09 * cos(2 * omegaRad)

        return (deltaPsi, deltaEpsilon)
    }

    /// Mean obliquity of the ecliptic (degrees), Meeus Ch. 22.
    static func meanObliquity(T: Double) -> Double {
        23.439291111
            - 0.013004167 * T
            - 1.638889e-7 * T * T
            + 5.036111e-7 * T * T * T
    }

    // MARK: - Helpers

    /// Normalize an angle to the range 0..<360.
    static func normalize(degrees: Double) -> Double {
        var d = degrees.truncatingRemainder(dividingBy: 360.0)
        if d < 0 { d += 360.0 }
        return d
    }

    /// Degrees to radians.
    static func rad(_ degrees: Double) -> Double {
        degrees * .pi / 180.0
    }

    /// Radians to degrees.
    static func deg(_ radians: Double) -> Double {
        radians * 180.0 / .pi
    }

    /// Greenwich Mean Sidereal Time (degrees) for a given JD, Meeus Ch. 12.
    static func greenwichMeanSiderealTime(jd: Double) -> Double {
        let T = julianCenturies(jd: jd)
        let theta = 280.46061837
            + 360.98564736629 * (jd - 2451545.0)
            + 0.000387933 * T * T
            - T * T * T / 38710000.0
        return normalize(degrees: theta)
    }
}
