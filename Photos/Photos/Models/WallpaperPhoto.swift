//
//  WallpaperPhoto.swift
//  Photos
//

import Foundation

struct WallpaperPhoto: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let author: String
    let width: Int
    let height: Int
    let url: String
    let downloadURL: String

    enum CodingKeys: String, CodingKey {
        case id, author, width, height, url
        case downloadURL = "download_url"
    }

    var thumbnailURL: URL? {
        URL(string: "https://picsum.photos/id/\(id)/400/300")
    }

    var displayURL: URL? {
        URL(string: downloadURL)
    }
}

struct PicsumListResponse: Codable, Sendable {
    let photos: [WallpaperPhoto]
}
