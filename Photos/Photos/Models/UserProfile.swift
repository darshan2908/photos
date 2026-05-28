//
//  UserProfile.swift
//  Photos
//

import Foundation

struct UserProfile: Equatable, Sendable {
    let id: String
    let name: String
    let email: String
    let photoURL: URL?

    static let guest = UserProfile(
        id: "",
        name: "Guest",
        email: "",
        photoURL: nil
    )
}
