//
//  LunarPosition.swift
//  Vrata
//
//  Moon's ecliptic longitude and illumination using ELP-2000 (Meeus Ch. 47).
//  59 periodic terms for longitude, eccentricity corrections applied.
//

import Foundation

enum LunarPosition {

    /// Moon's apparent ecliptic longitude (degrees) for a given Julian Day.
    /// Meeus Ch. 47 — ELP-2000/82 truncated to 59 terms in longitude.
    static func apparentLongitude(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let T2 = T * T
        let T3 = T2 * T
        let T4 = T3 * T

        // Fundamental arguments (degrees)
        // Moon's mean longitude
        let Lp = Astro.normalize(degrees:
            218.3164477 + 481267.88123421 * T - 0.0015786 * T2
            + T3 / 538841.0 - T4 / 65194000.0
        )

        // Moon's mean elongation
        let D = Astro.normalize(degrees:
            297.8501921 + 445267.1114034 * T - 0.0018819 * T2
            + T3 / 545868.0 - T4 / 113065000.0
        )

        // Sun's mean anomaly
        let M = Astro.normalize(degrees:
            357.5291092 + 35999.0502909 * T - 0.0001536 * T2
            + T3 / 24490000.0
        )

        // Moon's mean anomaly
        let Mp = Astro.normalize(degrees:
            134.9633964 + 477198.8675055 * T + 0.0087414 * T2
            + T3 / 69699.0 - T4 / 14712000.0
        )

        // Moon's argument of latitude
        let F = Astro.normalize(degrees:
            93.2720950 + 483202.0175233 * T - 0.0036539 * T2
            - T3 / 3526000.0 + T4 / 863310000.0
        )

        // Additional correction angles
        let A1 = Astro.normalize(degrees: 119.75 + 131.849 * T)
        let A2 = Astro.normalize(degrees: 53.09 + 479264.290 * T)
        let _ = Astro.normalize(degrees: 313.45 + 481266.484 * T)  // A3 reserved for future correction terms

        // Eccentricity of Earth's orbit
        let E = 1.0 - 0.002516 * T - 0.0000074 * T2
        let E2 = E * E

        // Sum of 59 periodic terms in longitude (units: 0.000001 degrees)
        var sigmaL: Double = 0

        for term in longitudeTerms {
            let arg = Astro.rad(
                term.d * D + term.m * M + term.mp * Mp + term.f * F
            )
            var coeff = term.sinCoeff
            // Apply eccentricity correction
            let absM = abs(term.m)
            if absM == 1 { coeff *= E }
            else if absM == 2 { coeff *= E2 }
            sigmaL += coeff * sin(arg)
        }

        // Additional corrections
        sigmaL += 3958 * sin(Astro.rad(A1))   // Action of Venus
        sigmaL += 1962 * sin(Astro.rad(Lp - F))  // Flattening of Earth
        sigmaL += 318 * sin(Astro.rad(A2))    // Action of Jupiter

        let longitude = Lp + sigmaL / 1_000_000.0

        // Apply nutation
        let nut = Astro.nutation(T: T)
        return Astro.normalize(degrees: longitude + nut.deltaPsi / 3600.0)
    }

    /// Moon–Sun elongation in degrees (0…360).
    /// 0–180 = waxing (new moon → full moon), 180–360 = waning (full moon → new moon).
    static func elongation(jd: Double) -> Double {
        let sunLon = SolarPosition.apparentLongitude(jd: jd)
        let moonLon = apparentLongitude(jd: jd)
        return Astro.normalize(degrees: moonLon - sunLon)
    }

    /// Moon illumination fraction (0.0 to 1.0), Meeus Ch. 48.
    static func illuminationFraction(jd: Double) -> Double {
        let elong = elongation(jd: jd)
        // Simplified illumination from elongation
        let i = Astro.rad(180.0 - elong)
        return (1.0 + cos(i)) / 2.0
    }

    /// Whether the moon is waxing (true) or waning (false) at the given JD.
    static func isWaxing(jd: Double) -> Bool {
        elongation(jd: jd) <= 180.0
    }

    // MARK: - Ecliptic Latitude (Meeus Ch. 47)
    
    /// Moon's ecliptic latitude (degrees) for a given Julian Day.
    /// Uses principal terms from Meeus Table 47.B.
    static func eclipticLatitude(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let T2 = T * T
        let T3 = T2 * T
        let T4 = T3 * T
        
        let Lp = Astro.normalize(degrees:
            218.3164477 + 481267.88123421 * T - 0.0015786 * T2
            + T3 / 538841.0 - T4 / 65194000.0
        )
        let D = Astro.normalize(degrees:
            297.8501921 + 445267.1114034 * T - 0.0018819 * T2
            + T3 / 545868.0 - T4 / 113065000.0
        )
        let M = Astro.normalize(degrees:
            357.5291092 + 35999.0502909 * T - 0.0001536 * T2
            + T3 / 24490000.0
        )
        let Mp = Astro.normalize(degrees:
            134.9633964 + 477198.8675055 * T + 0.0087414 * T2
            + T3 / 69699.0 - T4 / 14712000.0
        )
        let F = Astro.normalize(degrees:
            93.2720950 + 483202.0175233 * T - 0.0036539 * T2
            - T3 / 3526000.0 + T4 / 863310000.0
        )
        
        let E = 1.0 - 0.002516 * T - 0.0000074 * T2
        let E2 = E * E
        
        // Principal latitude terms (Meeus Table 47.B)
        var sigmaB: Double = 0
        let bTerms: [(d: Double, m: Double, mp: Double, f: Double, sinCoeff: Double)] = [
            (0,0,0,1, 5128122), (0,0,1,1, 280602), (0,0,1,-1, 277693),
            (2,0,0,-1, 173237), (2,0,-1,1, 55413), (2,0,-1,-1, 46271),
            (2,0,0,1, 32573), (0,0,2,1, 17198), (2,0,1,-1, 9266),
            (0,0,2,-1, 8822), (2,-1,0,-1, 8216), (2,0,-2,-1, 4324),
            (2,0,1,1, 4200), (2,1,0,-1, -3359), (2,-1,-1,1, 2463),
            (2,-1,0,1, 2211), (2,-1,-1,-1, 2065), (0,1,-1,-1, -1870),
            (4,0,-1,-1, 1828), (0,1,0,1, -1794), (0,0,0,3, -1749),
            (0,1,-1,1, -1565), (1,0,0,1, -1491), (0,1,1,1, -1475),
            (0,1,1,-1, -1410), (0,1,0,-1, -1344), (1,0,0,-1, -1335),
            (0,0,3,1, 1107), (4,0,0,-1, 1021), (4,0,-1,1, 833),
        ]
        
        for t in bTerms {
            let arg = Astro.rad(t.d * D + t.m * M + t.mp * Mp + t.f * F)
            var coeff = t.sinCoeff
            let absM = abs(t.m)
            if absM == 1 { coeff *= E }
            else if absM == 2 { coeff *= E2 }
            sigmaB += coeff * sin(arg)
        }
        
        // Additional corrections
        let A1 = Astro.normalize(degrees: 119.75 + 131.849 * T)
        let A3 = Astro.normalize(degrees: 313.45 + 481266.484 * T)
        sigmaB += -2235 * sin(Astro.rad(Lp))
        sigmaB += 382 * sin(Astro.rad(A3))
        sigmaB += 175 * sin(Astro.rad(A1 - F))
        sigmaB += 175 * sin(Astro.rad(A1 + F))
        sigmaB += 127 * sin(Astro.rad(Lp - Mp))
        sigmaB += -115 * sin(Astro.rad(Lp + Mp))
        
        return sigmaB / 1_000_000.0
    }
    
    // MARK: - Equatorial Coordinates
    
    /// Moon's right ascension (degrees) for a given Julian Day.
    static func rightAscension(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let lambda = Astro.rad(apparentLongitude(jd: jd))
        let beta = Astro.rad(eclipticLatitude(jd: jd))
        let nut = Astro.nutation(T: T)
        let epsilon = Astro.rad(Astro.meanObliquity(T: T) + nut.deltaEpsilon / 3600.0)
        
        let ra = atan2(
            sin(lambda) * cos(epsilon) - tan(beta) * sin(epsilon),
            cos(lambda)
        )
        return Astro.normalize(degrees: Astro.deg(ra))
    }
    
    /// Moon's declination (degrees) for a given Julian Day.
    static func declination(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let lambda = Astro.rad(apparentLongitude(jd: jd))
        let beta = Astro.rad(eclipticLatitude(jd: jd))
        let nut = Astro.nutation(T: T)
        let epsilon = Astro.rad(Astro.meanObliquity(T: T) + nut.deltaEpsilon / 3600.0)
        
        return Astro.deg(asin(
            sin(beta) * cos(epsilon) + cos(beta) * sin(epsilon) * sin(lambda)
        ))
    }
    
    // MARK: - Horizontal Parallax
    
    /// Moon's equatorial horizontal parallax (degrees) — needed for rise/set altitude.
    /// Simplified from Meeus Ch. 47. Average ~0.95°, varies 0.89°–1.03°.
    static func horizontalParallax(jd: Double) -> Double {
        let T = Astro.julianCenturies(jd: jd)
        let T2 = T * T
        let T3 = T2 * T
        let T4 = T3 * T
        
        let D = Astro.normalize(degrees:
            297.8501921 + 445267.1114034 * T - 0.0018819 * T2
            + T3 / 545868.0 - T4 / 113065000.0
        )
        let M = Astro.normalize(degrees:
            357.5291092 + 35999.0502909 * T - 0.0001536 * T2
            + T3 / 24490000.0
        )
        let Mp = Astro.normalize(degrees:
            134.9633964 + 477198.8675055 * T + 0.0087414 * T2
            + T3 / 69699.0 - T4 / 14712000.0
        )
        let F = Astro.normalize(degrees:
            93.2720950 + 483202.0175233 * T - 0.0036539 * T2
            - T3 / 3526000.0 + T4 / 863310000.0
        )
        
        let E = 1.0 - 0.002516 * T - 0.0000074 * T2
        
        // Distance terms (Meeus Table 47.A, cosine column) — principal terms
        var sigmaR: Double = 0
        let rTerms: [(d: Double, m: Double, mp: Double, f: Double, cosCoeff: Double)] = [
            (0,0,1,0, -20905355), (2,0,-1,0, -3699111), (2,0,0,0, -2955968),
            (0,0,2,0, -569925), (0,1,0,0, 48888), (0,0,0,2, -3149),
            (2,0,-2,0, 246158), (2,-1,-1,0, -152138), (2,0,1,0, -170733),
            (2,-1,0,0, -204586), (0,1,-1,0, -129620), (1,0,0,0, 108743),
            (0,1,1,0, 104755), (2,0,0,-2, 10321), (0,0,1,2, -23210),
        ]
        
        for t in rTerms {
            let arg = Astro.rad(t.d * D + t.m * M + t.mp * Mp + t.f * F)
            var coeff = t.cosCoeff
            let absM = abs(t.m)
            if absM == 1 { coeff *= E }
            else if absM == 2 { coeff *= E * E }
            sigmaR += coeff * cos(arg)
        }
        
        let distanceKm = 385000.56 + sigmaR / 1000.0
        // Horizontal parallax = asin(6378.14 / distance)
        return Astro.deg(asin(6378.14 / distanceKm))
    }
    
    // MARK: - Longitude Terms (Meeus Table 47.A)
    // Each entry: (D, M, Mp, F, sinCoefficient) in units of 0.000001 degrees

    private struct LTerm {
        let d: Double
        let m: Double
        let mp: Double
        let f: Double
        let sinCoeff: Double
    }

    private static let longitudeTerms: [LTerm] = [
        LTerm(d: 0, m: 0, mp: 1, f: 0, sinCoeff: 6288774),
        LTerm(d: 2, m: 0, mp: -1, f: 0, sinCoeff: 1274027),
        LTerm(d: 2, m: 0, mp: 0, f: 0, sinCoeff: 658314),
        LTerm(d: 0, m: 0, mp: 2, f: 0, sinCoeff: 213618),
        LTerm(d: 0, m: 1, mp: 0, f: 0, sinCoeff: -185116),
        LTerm(d: 0, m: 0, mp: 0, f: 2, sinCoeff: -114332),
        LTerm(d: 2, m: 0, mp: -2, f: 0, sinCoeff: 58793),
        LTerm(d: 2, m: -1, mp: -1, f: 0, sinCoeff: 57066),
        LTerm(d: 2, m: 0, mp: 1, f: 0, sinCoeff: 53322),
        LTerm(d: 2, m: -1, mp: 0, f: 0, sinCoeff: 45758),
        LTerm(d: 0, m: 1, mp: -1, f: 0, sinCoeff: -40923),
        LTerm(d: 1, m: 0, mp: 0, f: 0, sinCoeff: -34720),
        LTerm(d: 0, m: 1, mp: 1, f: 0, sinCoeff: -30383),
        LTerm(d: 2, m: 0, mp: 0, f: -2, sinCoeff: 15327),
        LTerm(d: 0, m: 0, mp: 1, f: 2, sinCoeff: -12528),
        LTerm(d: 0, m: 0, mp: 1, f: -2, sinCoeff: 10980),
        LTerm(d: 4, m: 0, mp: -1, f: 0, sinCoeff: 10675),
        LTerm(d: 0, m: 0, mp: 3, f: 0, sinCoeff: 10034),
        LTerm(d: 4, m: 0, mp: -2, f: 0, sinCoeff: 8548),
        LTerm(d: 2, m: 1, mp: -1, f: 0, sinCoeff: -7888),
        LTerm(d: 2, m: 1, mp: 0, f: 0, sinCoeff: -6766),
        LTerm(d: 1, m: 0, mp: -1, f: 0, sinCoeff: -5163),
        LTerm(d: 1, m: 1, mp: 0, f: 0, sinCoeff: 4987),
        LTerm(d: 2, m: -1, mp: 1, f: 0, sinCoeff: 4036),
        LTerm(d: 2, m: 0, mp: 2, f: 0, sinCoeff: 3994),
        LTerm(d: 4, m: 0, mp: 0, f: 0, sinCoeff: 3861),
        LTerm(d: 2, m: 0, mp: -3, f: 0, sinCoeff: 3665),
        LTerm(d: 0, m: 1, mp: -2, f: 0, sinCoeff: -2689),
        LTerm(d: 2, m: 0, mp: -1, f: 2, sinCoeff: -2602),
        LTerm(d: 2, m: -1, mp: -2, f: 0, sinCoeff: 2390),
        LTerm(d: 1, m: 0, mp: 1, f: 0, sinCoeff: -2348),
        LTerm(d: 2, m: -2, mp: 0, f: 0, sinCoeff: 2236),
        LTerm(d: 0, m: 1, mp: 2, f: 0, sinCoeff: -2120),
        LTerm(d: 0, m: 2, mp: 0, f: 0, sinCoeff: -2069),
        LTerm(d: 2, m: -2, mp: -1, f: 0, sinCoeff: 2048),
        LTerm(d: 2, m: 0, mp: 1, f: -2, sinCoeff: -1773),
        LTerm(d: 2, m: 0, mp: 0, f: 2, sinCoeff: -1595),
        LTerm(d: 4, m: -1, mp: -1, f: 0, sinCoeff: 1215),
        LTerm(d: 0, m: 0, mp: 2, f: 2, sinCoeff: -1110),
        LTerm(d: 3, m: 0, mp: -1, f: 0, sinCoeff: -892),
        LTerm(d: 2, m: 1, mp: 1, f: 0, sinCoeff: -810),
        LTerm(d: 4, m: -1, mp: -2, f: 0, sinCoeff: 759),
        LTerm(d: 0, m: 2, mp: -1, f: 0, sinCoeff: -713),
        LTerm(d: 2, m: 2, mp: -1, f: 0, sinCoeff: -700),
        LTerm(d: 2, m: 1, mp: -2, f: 0, sinCoeff: 691),
        LTerm(d: 2, m: -1, mp: 0, f: -2, sinCoeff: 596),
        LTerm(d: 4, m: 0, mp: 1, f: 0, sinCoeff: 549),
        LTerm(d: 0, m: 0, mp: 4, f: 0, sinCoeff: 537),
        LTerm(d: 4, m: -1, mp: 0, f: 0, sinCoeff: 520),
        LTerm(d: 1, m: 0, mp: -2, f: 0, sinCoeff: -487),
        LTerm(d: 2, m: 1, mp: 0, f: -2, sinCoeff: -399),
        LTerm(d: 0, m: 0, mp: 2, f: -2, sinCoeff: -381),
        LTerm(d: 1, m: 1, mp: 1, f: 0, sinCoeff: 351),
        LTerm(d: 3, m: 0, mp: -2, f: 0, sinCoeff: -340),
        LTerm(d: 4, m: 0, mp: -3, f: 0, sinCoeff: 330),
        LTerm(d: 2, m: -1, mp: 2, f: 0, sinCoeff: 327),
        LTerm(d: 0, m: 2, mp: 1, f: 0, sinCoeff: -323),
        LTerm(d: 1, m: 1, mp: -1, f: 0, sinCoeff: 299),
        LTerm(d: 2, m: 0, mp: 3, f: 0, sinCoeff: 294),
    ]
}
