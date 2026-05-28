//
//  CachedPhoto.swift
//  Photos
//

import Foundation
import SwiftData

@Model
final class CachedPhoto {
    @Attribute(.unique) var id: String
    var author: String
    var width: Int
    var height: Int
    var sourceURL: String
    var downloadURL: String
    var imageData: Data?
    var cachedAt: Date

    init(
        id: String,
        author: String,
        width: Int,
        height: Int,
        sourceURL: String,
        downloadURL: String,
        imageData: Data? = nil,
        cachedAt: Date = .now
    ) {
        self.id = id
        self.author = author
        self.width = width
        self.height = height
        self.sourceURL = sourceURL
        self.downloadURL = downloadURL
        self.imageData = imageData
        self.cachedAt = cachedAt
    }

    convenience init(from photo: WallpaperPhoto, imageData: Data? = nil) {
        self.init(
            id: photo.id,
            author: photo.author,
            width: photo.width,
            height: photo.height,
            sourceURL: photo.url,
            downloadURL: photo.downloadURL,
            imageData: imageData
        )
    }
}
