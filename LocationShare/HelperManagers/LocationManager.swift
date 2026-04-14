//
//  LocationManager.swift
//  LocationShare
//
//  Created by MAC on 14.04.26.
//

import Foundation
import CoreLocation
import Combine

final class LocationManager: NSObject, ObservableObject {
    static let shared = LocationManager()

    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var lastLocation: CLLocation?

    // Public Combine publisher for convenience subscriptions outside @Published
    let locationSubject = PassthroughSubject<CLLocation, Never>()

    private let manager: CLLocationManager = CLLocationManager()
    private var cancellables = Set<AnyCancellable>()

    private override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        manager.distanceFilter = kCLDistanceFilterNone
        manager.showsBackgroundLocationIndicator = true
        }

    func requestAuthorization() {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestAlwaysAuthorization()
        case .authorizedWhenInUse:
            manager.requestAlwaysAuthorization()
        default:
            break
        }
    }

    // Start standard updates (foreground/background)
    func startStandardUpdates() {
        manager.startUpdatingLocation()
    }

    func stopStandardUpdates() {
        manager.stopUpdatingLocation()
    }

    // Significant-change monitoring survives termination and can relaunch the app
    func startSignificantChangeUpdates() {
        if CLLocationManager.significantLocationChangeMonitoringAvailable() {
            manager.startMonitoringSignificantLocationChanges()
        }
    }

    func stopSignificantChangeUpdates() {
        manager.stopMonitoringSignificantLocationChanges()
    }

    // Visits also can relaunch the app when terminated
    func startVisitMonitoring() {
        manager.startMonitoringVisits()
    }

    func stopVisitMonitoring() {
        manager.stopMonitoringVisits()
    }

    private func applyAuthorization(_ status: CLAuthorizationStatus) {
        authorizationStatus = status
        switch status {
        case .authorizedAlways:
            // Enable background behavior only when Always is granted
            if manager.allowsBackgroundLocationUpdates == false {
                manager.allowsBackgroundLocationUpdates = true
            }
            manager.pausesLocationUpdatesAutomatically = false

            // Start relaunch-capable monitors. Use standard updates only if you need continuous tracking.
            startStandardUpdates()
            startSignificantChangeUpdates()
            startVisitMonitoring()

        case .authorizedWhenInUse:
            // Foreground-only: do not allow background updates
            if manager.allowsBackgroundLocationUpdates {
                manager.allowsBackgroundLocationUpdates = false
            }
            manager.pausesLocationUpdatesAutomatically = false
            // Standard updates only while app is in foreground.
            startStandardUpdates()

        case .denied, .restricted:
            if manager.allowsBackgroundLocationUpdates {
                manager.allowsBackgroundLocationUpdates = false
            }
            stopStandardUpdates()
            stopSignificantChangeUpdates()
            stopVisitMonitoring()

        case .notDetermined:
            break

        @unknown default:
            break
        }
    }
}

extension LocationManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        applyAuthorization(manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        lastLocation = location
        locationSubject.send(location)
        print("Location update: lat=\(location.coordinate.latitude), lng=\(location.coordinate.longitude)")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
        if let clErr = error as? CLError {
            switch clErr.code {
            case .denied:
                print("Hint: Location permission denied. Ensure Always/When In Use is granted and Info.plist contains required keys.")
            case .locationUnknown:
                print("Hint: Temporary issue acquiring location. Will retry as updates continue.")
            default:
                break
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
        let coordinate = visit.coordinate
        let location = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        lastLocation = location
        locationSubject.send(location)
        print("Visit event: lat=\(coordinate.latitude), lng=\(coordinate.longitude)")
    }
}
