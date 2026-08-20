//
//  SolarPosition.swift
//  Vrata
//
//  Sun's ecliptic longitude and declination using truncated VSOP87.
//  Based on Meeus "Astronomical Algorithms" Ch. 25.
//

import Foundation

enum SolarPosition {

    /// Sun's apparent ecliptic longitude (degrees) for a given Julian Day.
    /// Uses full Meeus nutation (consistent with LunarPosition) + aberration.
    static func apparentLongitude(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)

        // Geometric mean longitude (degrees)
        let L0 = Astro.normalize(degrees:
            280.46646 + 36000.76983 * T + 0.0003032 * T * T
        )

        // Mean anomaly (degrees)
        let M = Astro.normalize(degrees:
            357.52911 + 35999.05029 * T - 0.0001537 * T * T
        )
        let Mrad = Astro.rad(M)

        // Equation of center
        let C = (1.914602 - 0.004817 * T - 0.000014 * T * T) * sin(Mrad)
            + (0.019993 - 0.000101 * T) * sin(2 * Mrad)
            + 0.000289 * sin(3 * Mrad)

        // Sun's true longitude
        let sunLon = L0 + C

        // Full Meeus nutation (same routine used by LunarPosition)
        let nut = Astro.nutation(T: T)
        // Aberration constant: −20.4898″ / 3600 = −0.005691°
        let apparent = sunLon + nut.deltaPsi / 3600.0 - 0.005691

        return Astro.normalize(degrees: apparent)
    }

    /// Sun's geometric longitude (degrees) — without nutation/aberration.
    static func geometricLongitude(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)

        let L0 = 280.46646 + 36000.76983 * T + 0.0003032 * T * T
        let M = 357.52911 + 35999.05029 * T - 0.0001537 * T * T
        let Mrad = Astro.rad(M)

        let C = (1.914602 - 0.004817 * T - 0.000014 * T * T) * sin(Mrad)
            + (0.019993 - 0.000101 * T) * sin(2 * Mrad)
            + 0.000289 * sin(3 * Mrad)

        return Astro.normalize(degrees: L0 + C)
    }

    /// Sun's declination (degrees) for a given Julian Day.
    static func declination(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let lambda = apparentLongitude(jd: jd)
        let epsilon = Astro.meanObliquity(T: T)
        let nut = Astro.nutation(T: T)
        let epsilonCorrected = epsilon + nut.deltaEpsilon / 3600.0

        return Astro.deg(asin(
            sin(Astro.rad(epsilonCorrected)) * sin(Astro.rad(lambda))
        ))
    }

    /// Sun's right ascension (degrees) for a given Julian Day.
    static func rightAscension(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let lambda = apparentLongitude(jd: jd)
        let epsilon = Astro.meanObliquity(T: T)
        let nut = Astro.nutation(T: T)
        let epsilonCorrected = epsilon + nut.deltaEpsilon / 3600.0

        let ra = Astro.deg(atan2(
            cos(Astro.rad(epsilonCorrected)) * sin(Astro.rad(lambda)),
            cos(Astro.rad(lambda))
        ))
        return Astro.normalize(degrees: ra)
    }

    /// Equation of Time in minutes (Meeus Ch. 28 simplified).
    static func equationOfTime(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)

        let L0 = Astro.rad(Astro.normalize(degrees:
            280.46646 + 36000.76983 * T
        ))
        let M = Astro.rad(Astro.normalize(degrees:
            357.52911 + 35999.05029 * T
        ))
        let epsilon = Astro.rad(Astro.meanObliquity(T: T))

        let y = tan(epsilon / 2) * tan(epsilon / 2)

        let eot = y * sin(2 * L0)
            - 2 * 0.016709 * sin(M)
            + 4 * 0.016709 * y * sin(M) * cos(2 * L0)
            - 0.5 * y * y * sin(4 * L0)
            - 1.25 * 0.016709 * 0.016709 * sin(2 * M)

        return Astro.deg(eot) * 4  // Convert to minutes (4 min per degree)
    }
}
