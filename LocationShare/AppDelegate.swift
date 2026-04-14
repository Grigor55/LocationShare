//
//  AppDelegate.swift
//  LocationShare
//
//  Created by MAC on 14.04.26.
//

import UIKit
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool
    {
        _ = LocationManager.shared

        FirebaseApp.configure()
        
        if launchOptions?[.location] != nil {
            // LocationManager starts significant-change and visits when authorizedAlways.
            // You can explicitly call them again if you want to be extra sure:
            LocationManager.shared.startSignificantChangeUpdates()
            LocationManager.shared.startVisitMonitoring()
        }
        return true
    }

    // UIScene support (since project uses SceneDelegate)
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}
