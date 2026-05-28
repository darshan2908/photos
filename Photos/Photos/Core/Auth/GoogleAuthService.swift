//
//  GoogleAuthService.swift
//  Photos
//

import Foundation
import GoogleSignIn
import UIKit

@MainActor
final class GoogleAuthService: GoogleAuthManaging {
    private(set) var currentUser: UserProfile?

    func restorePreviousSignIn() async -> UserProfile? {
        do {
            let user = try await GIDSignIn.sharedInstance.restorePreviousSignIn()
            let profile = mapUser(user)
            currentUser = profile
            return profile
        } catch {
            currentUser = nil
            return nil
        }
    }

    func signIn() async throws -> UserProfile {
        guard let presenting = Self.topViewController() else {
            throw AuthError.noUser
        }

        let result: GIDSignInResult
        do {
            result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presenting)
        } catch let error as GIDSignInError where error.code == .canceled {
            throw AuthError.signInCancelled
        } catch {
            throw AuthError.underlying(error)
        }

        let profile = mapUser(result.user)
        currentUser = profile
        return profile ?? UserProfile.guest
    }

    func signOut() throws {
        GIDSignIn.sharedInstance.signOut()
        currentUser = nil
    }

    private func mapUser(_ user: GIDGoogleUser?) -> UserProfile? {
        guard let user else { return nil }
        return UserProfile(
            id: user.userID ?? UUID().uuidString,
            name: user.profile?.name ?? "User",
            email: user.profile?.email ?? "",
            photoURL: user.profile?.imageURL(withDimension: 120)
        )
    }

    private static func topViewController(
        base: UIViewController? = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first?.rootViewController
    ) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return topViewController(base: selected)
        }
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        return base
    }
}
