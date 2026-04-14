//
//  FirestoreLocationService.swift
//  LocationShare
//
//  Created by MAC on 14.04.26.
//

import Foundation
import FirebaseCore
import FirebaseFirestore
import CoreLocation

final class FirestoreLocationService {
    static let shared = FirestoreLocationService()
    private let db = Firestore.firestore()
    private let dateFormatter: DateFormatter
    private let timeFormatter: DateFormatter

    private init() {
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = TimeZone.current
        df.dateFormat = "yyyy-MM-dd"
        dateFormatter = df

        let tf = DateFormatter()
        tf.locale = Locale(identifier: "en_US_POSIX")
        tf.timeZone = TimeZone.current
        tf.dateFormat = "HH:mm:ss" // document id with seconds
        timeFormatter = tf
    }
 
    func send(location: CLLocation) {
        let now = Date()
        let datePath = dateFormatter.string(from: now)
        let timeDoc = timeFormatter.string(from: now)

        let data: [String: Any] = [
            "lat": location.coordinate.latitude,
            "lng": location.coordinate.longitude,
            "timestamp": FieldValue.serverTimestamp()
        ]

        db.collection("locations")
            .document(datePath)
            .collection("points")
            .document(timeDoc)
            .setData(data, merge: true) { error in
                if let error = error {
                    print("Firestore write error: \(error.localizedDescription)")
                } else {
                    print("Firestore write success at locations/\(datePath)/points/\(timeDoc)")
                }
            }
    }
}
