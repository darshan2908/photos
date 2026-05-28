//
//  GoogleAuthManaging.swift
//  Photos
//

import Foundation

@MainActor
protocol GoogleAuthManaging: AnyObject {
    func restorePreviousSignIn() async -> UserProfile?
    func signIn() async throws -> UserProfile
    func signOut() throws
    var currentUser: UserProfile? { get }
}

enum AuthError: LocalizedError {
    case missingClientID
    case signInCancelled
    case noUser
    case underlying(Error)

    var errorDescription: String? {
        switch self {
        case .missingClientID:
            return "Google Client ID is not configured. Add GoogleService-Info.plist or set GIDClientID in Info.plist."
        case .signInCancelled:
            return "Sign in was cancelled."
        case .noUser:
            return "No signed-in user found."
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}
