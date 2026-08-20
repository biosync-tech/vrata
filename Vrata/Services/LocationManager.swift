//
//  LocationManager.swift
//  Vrata
//
//  CoreLocation wrapper using @Observable.
//  Falls back to Ujjain, India (traditional Hindu astronomical center).
//

import Foundation
import CoreLocation
import MapKit
import Observation

@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {

    // MARK: - Public State

    var latitude: Double = 23.1815  // Ujjain default
    var longitude: Double = 75.7926
    var cityName: String = "Ujjain"
    var isUsingGPS: Bool = false
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    /// Incremented each time a new location fix arrives, so observers can react.
    var locationUpdateCount: Int = 0

    // MARK: - Private

    private let manager = CLLocationManager()
    private var hasReceivedLocation = false
    @ObservationIgnored private var locationContinuation: CheckedContinuation<Void, Never>?

    // MARK: - Lifecycle

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Request location and wait for a fix (or timeout after given seconds).
    func requestLocationAndWait(timeout: Duration = .seconds(5)) async {
        if hasReceivedLocation { return }

        requestLocation()

        // Wait for the delegate callback or timeout
        await withCheckedContinuation { continuation in
            self.locationContinuation = continuation

            Task {
                try? await Task.sleep(for: timeout)
                // If still waiting after timeout, resume with defaults
                if let pending = self.locationContinuation {
                    self.locationContinuation = nil
                    pending.resume()
                }
            }
        }
    }

    /// Request location permission and start updates.
    func requestLocation() {
        let status = manager.authorizationStatus
        authorizationStatus = status

        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        case .denied, .restricted:
            // Keep using Ujjain defaults
            break
        @unknown default:
            break
        }
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }

        // Only update if significantly different (>50km) or first fix
        if hasReceivedLocation {
            let current = CLLocation(latitude: latitude, longitude: longitude)
            let distance = current.distance(from: location)
            guard distance > 50_000 else { return }
        }

        latitude = location.coordinate.latitude
        longitude = location.coordinate.longitude
        isUsingGPS = true
        hasReceivedLocation = true
        locationUpdateCount += 1

        // Reverse geocode for city name using MapKit (iOS 26+)
        Task { @MainActor [weak self] in
            guard let request = MKReverseGeocodingRequest(location: location) else { return }
            do {
                let mapItems = try await request.mapItems
                if let item = mapItems.first,
                   let representations = item.addressRepresentations {
                    if let city = representations.cityName {
                        self?.cityName = city
                    } else if let region = representations.regionName {
                        self?.cityName = region
                    }
                }
            } catch {
                // Keep using existing city name
            }
        }

        // Stop updates after first fix to save battery
        manager.stopUpdatingLocation()

        // Signal anyone waiting for the fix
        locationContinuation?.resume()
        locationContinuation = nil
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Keep using defaults — signal anyone waiting
        locationContinuation?.resume()
        locationContinuation = nil
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break
        }
    }
}
