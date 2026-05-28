//
//  PhotosApp.swift
//  Photos
//

import GoogleSignIn
import SwiftData
import SwiftUI

@main
struct PhotosApp: App {
    init() {
        AppConfiguration.configureGoogleSignIn()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
        .modelContainer(PersistenceController.shared)
    }
}
