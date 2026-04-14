//
//  ShareLocationViewModel.swift
//  LocationShare
//
//  Created by MAC on 14.04.26.
//

import Foundation
import Combine
import CoreLocation

final class ShareLocationViewModel: ObservableObject {
    @Published private(set) var location: CLLocation?

    private let locationManager = LocationManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        
        locationManager.$lastLocation
            .compactMap { $0 }
            .removeDuplicates(by: { lhs, rhs in
                lhs.coordinate.latitude == rhs.coordinate.latitude && lhs.coordinate.longitude == rhs.coordinate.longitude
            })
            .sink { [weak self] loc in
                self?.location = loc
                FirestoreLocationService.shared.send(location: loc)
            }
            .store(in: &cancellables)
        
    }
}
