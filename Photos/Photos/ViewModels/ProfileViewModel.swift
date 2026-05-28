//
//  ProfileViewModel.swift
//  Photos
//

import Foundation
import Observation

@MainActor
@Observable
final class ProfileViewModel {
    var user: UserProfile
    var cachedPhotoCount: Int

    init(user: UserProfile, cachedPhotoCount: Int = 0) {
        self.user = user
        self.cachedPhotoCount = cachedPhotoCount
    }

    var initials: String {
        let parts = user.name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}
