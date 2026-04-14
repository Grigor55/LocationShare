//
//  ShareLocationViewController.swift
//  LocationShare
//
//  Created by MAC on 14.04.26.
//

import UIKit
import Combine
import CoreLocation
import FirebaseFirestore

final class ShareLocationViewController: UIViewController {
    
    private let viewModel = ShareLocationViewModel()
    private var cancellables = Set<AnyCancellable>()

    private let label: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.numberOfLines = 0
        l.textAlignment = .center
        l.font = UIFont.monospacedSystemFont(ofSize: 16, weight: .medium)
        l.text = "Requesting location..."
        return l
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Share Location"

        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])

        viewModel.$location
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] location in
                let lat = location.coordinate.latitude
                let lng = location.coordinate.longitude
                let text = String(format: "lat: %.6f\nlng: %.6f", lat, lng)
                self?.label.text = text
                print("UI received location: \(text)")
            }
            .store(in: &cancellables)
        
        LocationManager.shared.requestAuthorization()
    }
 
}
