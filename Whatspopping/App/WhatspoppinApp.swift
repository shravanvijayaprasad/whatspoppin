import SwiftUI

@main
struct WhatspoppinApp: App {
    @StateObject private var locationManager = LocationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationManager)
                .preferredColorScheme(.dark)
        }
    }
}
