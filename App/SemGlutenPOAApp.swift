// SemGlutenPOAApp.swift

import SwiftUI

@main
struct SemGlutenPOAApp: App {
    @State private var locationManager = LocationManager()

    var body: some Scene {
        WindowGroup {
            AuthRootView()
                .environment(locationManager)
                .modelContainer(LocalCache.shared.container)
                .onAppear {
                    locationManager.requestPermission()
                }
        }
    }
}
