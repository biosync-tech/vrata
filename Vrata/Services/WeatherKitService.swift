//
//  WeatherKitService.swift
//  Vrata
//
//  Thin async wrapper around Apple WeatherKit for sun and moon event times.
//  Returns nil on any failure, allowing the caller to fall back to the Meeus engine.
//

import Foundation
import WeatherKit
import CoreLocation

enum WeatherKitService {

    /// Sun and moon event times returned by WeatherKit.
    struct CelestialEvents {
        let sunrise: Date?
        let sunset: Date?
        let solarNoon: Date?
        let moonrise: Date?
        let moonset: Date?
        let moonPhaseSymbol: String?  // SF Symbol name from MoonPhase.symbolName
    }

    /// Fetch today's sun and moon events for the given location.
    /// Returns nil if WeatherKit is unavailable or the call fails.
    static func fetchTodayEvents(
        latitude: Double,
        longitude: Double
    ) async -> CelestialEvents? {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        let service = WeatherService.shared

        do {
            let daily = try await service.weather(
                for: location,
                including: .daily
            )

            // Find today's entry (first entry in the daily forecast is today)
            guard let today = daily.forecast.first else {
                return nil
            }

            return CelestialEvents(
                sunrise: today.sun.sunrise,
                sunset: today.sun.sunset,
                solarNoon: today.sun.solarNoon,
                moonrise: today.moon.moonrise,
                moonset: today.moon.moonset,
                moonPhaseSymbol: today.moon.phase.symbolName
            )
        } catch {
            print("[WeatherKit] Failed to fetch: \(error.localizedDescription)")
            return nil
        }
    }
}
