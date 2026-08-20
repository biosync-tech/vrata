//
//  CelestialDataProvider.swift
//  Vrata
//
//  Unified provider for sunrise/sunset/moonrise/moonset.
//  Tries WeatherKit first, falls back to the Meeus engine offline.
//  Caches results per calendar day + location.
//

import Foundation

enum CelestialDataProvider {

    /// Which source produced the celestial data.
    enum Source: String {
        case weatherKit = "Apple Weather"
        case meeus = "Local Calculation"
    }

    /// Unified result with sun/moon event Date values.
    struct CelestialTimes {
        let sunriseResult: SunriseSunsetResult?
        let moonrise: Date?
        let moonset: Date?
        let solarNoon: Date?
        let moonPhaseSymbol: String?  // SF Symbol name from WeatherKit, nil for Meeus fallback
        let source: Source
    }

    // MARK: - Cache

    private static var cache: (key: String, value: CelestialTimes)?

    private static func cacheKey(date: Date, latitude: Double, longitude: Double) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "yyyy-MM-dd"
        fmt.timeZone = .current
        let dayStr = fmt.string(from: date)
        let latKey = String(format: "%.2f", latitude)
        let lonKey = String(format: "%.2f", longitude)
        return "\(dayStr)_\(latKey)_\(lonKey)"
    }

    // MARK: - Public API

    /// Obtain celestial times for today.
    /// WeatherKit is tried first; Meeus engine is the synchronous fallback.
    static func fetchToday(
        latitude: Double,
        longitude: Double,
        timezone: TimeZone = .current
    ) async -> CelestialTimes {
        let now = Date()
        let key = cacheKey(date: now, latitude: latitude, longitude: longitude)

        if let cached = cache, cached.key == key {
            return cached.value
        }

        // Try WeatherKit
        if let wk = await WeatherKitService.fetchTodayEvents(
            latitude: latitude,
            longitude: longitude
        ) {
            if let sunrise = wk.sunrise, let sunset = wk.sunset {
                let dayLength = sunset.timeIntervalSince(sunrise) / 3600.0
                let bmStart = sunrise.addingTimeInterval(-96 * 60)
                let bmEnd = sunrise.addingTimeInterval(-48 * 60)

                let sunResult = SunriseSunsetResult(
                    sunrise: sunrise,
                    sunset: sunset,
                    dayLengthHours: dayLength,
                    brahmaMuhurtaStart: bmStart,
                    brahmaMuhurtaEnd: bmEnd
                )

                let times = CelestialTimes(
                    sunriseResult: sunResult,
                    moonrise: wk.moonrise,
                    moonset: wk.moonset,
                    solarNoon: wk.solarNoon,
                    moonPhaseSymbol: wk.moonPhaseSymbol,
                    source: .weatherKit
                )
                cache = (key, times)
                return times
            }
        }

        // Fallback: Meeus engine (synchronous, no network)
        let sunResult = SunriseSunset.calculate(
            date: now,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone
        )
        let moonResult = SunriseSunset.moonRiseSet(
            date: now,
            latitude: latitude,
            longitude: longitude,
            timezone: timezone
        )
        let solarNoon: Date? = sunResult.map {
            $0.sunrise.addingTimeInterval($0.dayLengthHours * 3600 / 2.0)
        }

        let times = CelestialTimes(
            sunriseResult: sunResult,
            moonrise: moonResult.moonrise,
            moonset: moonResult.moonset,
            solarNoon: solarNoon,
            moonPhaseSymbol: nil,
            source: .meeus
        )
        cache = (key, times)
        return times
    }

    /// Clear the cache (e.g., on significant location change).
    static func clearCache() {
        cache = nil
    }
}
