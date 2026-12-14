//
//  FuglApp.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import SwiftUI
import FirebaseCore

@main
struct BirdApp: App {
    @State private var authController: AuthController
    @State private var spotController: SpotController

    var body: some Scene {
        WindowGroup {
            ContentView().environment(authController).environment(spotController)
                .task {
                    await authController.createDefaultUsers()
                }
        }
    }

    init() {
        FirebaseApp.configure()
        self.authController = AuthController()
        self.spotController = SpotController()
    }
}
