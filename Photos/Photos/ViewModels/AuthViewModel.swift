//
//  AuthViewModel.swift
//  Photos
//

import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    private let authService: GoogleAuthManaging

    var user: UserProfile?
    var isAuthenticated: Bool { user != nil }
    var isLoading = false
    var errorMessage: String?

    init(authService: GoogleAuthManaging) {
        self.authService = authService
    }

    static func makeDefault() -> AuthViewModel {
        AuthViewModel(authService: GoogleAuthService())
    }

    func bootstrap() async {
        isLoading = true
        defer { isLoading = false }
        user = await authService.restorePreviousSignIn()
    }

    func signInWithGoogle() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            user = try await authService.signIn()
        } catch AuthError.signInCancelled {
            // User dismissed the sheet — no error banner.
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        do {
            try authService.signOut()
            user = nil
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
