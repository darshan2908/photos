//
//  AppConfiguration.swift
//  Photos
//

import Foundation
import GoogleSignIn

enum AppConfiguration {
    static func configureGoogleSignIn() {
        if let clientID = googleClientID {
            GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        }
    }

    static var googleClientID: String? {
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
           let dict = NSDictionary(contentsOfFile: path),
           let clientID = dict["CLIENT_ID"] as? String {
            return clientID
        }
        return Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as? String
    }
}
