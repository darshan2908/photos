//
//  PhotoRepository.swift
//  Photos
//

import Foundation
import SwiftData

@MainActor
protocol PhotoRepositoryProtocol {
    func loadCachedPhotos() throws -> [CachedPhoto]
    func fetchAndCache(page: Int, limit: Int) async throws -> [CachedPhoto]
    func imageData(for photoID: String) throws -> Data?
}

@MainActor
final class PhotoRepository: PhotoRepositoryProtocol {
    private let apiService: WallpaperAPIServiceProtocol
    private let apiClient: APIClientProtocol
    private let modelContext: ModelContext

    init(
        apiService: WallpaperAPIServiceProtocol = WallpaperAPIService(),
        apiClient: APIClientProtocol = APIClient(),
        modelContext: ModelContext
    ) {
        self.apiService = apiService
        self.apiClient = apiClient
        self.modelContext = modelContext
    }

    func loadCachedPhotos() throws -> [CachedPhoto] {
        let descriptor = FetchDescriptor<CachedPhoto>(
            sortBy: [SortDescriptor(\.cachedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchAndCache(page: Int, limit: Int) async throws -> [CachedPhoto] {
        let remotePhotos = try await apiService.fetchPhotos(page: page, limit: limit)
        var cached: [CachedPhoto] = []

        for photo in remotePhotos {
            let entity = try upsert(photo: photo)
            if entity.imageData == nil, let url = photo.thumbnailURL {
                if let data = try? await apiClient.downloadData(from: url) {
                    entity.imageData = data
                }
            }
            cached.append(entity)
        }

        try modelContext.save()
        return cached
    }

    func imageData(for photoID: String) throws -> Data? {
        var descriptor = FetchDescriptor<CachedPhoto>(
            predicate: #Predicate { $0.id == photoID }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first?.imageData
    }

    private func upsert(photo: WallpaperPhoto) throws -> CachedPhoto {
        var descriptor = FetchDescriptor<CachedPhoto>(
            predicate: #Predicate { $0.id == photo.id }
        )
        descriptor.fetchLimit = 1

        if let existing = try modelContext.fetch(descriptor).first {
            existing.author = photo.author
            existing.width = photo.width
            existing.height = photo.height
            existing.sourceURL = photo.url
            existing.downloadURL = photo.downloadURL
            return existing
        }

        let entity = CachedPhoto(from: photo)
        modelContext.insert(entity)
        return entity
    }
}
