//
//  GalleryViewModel.swift
//  Photos
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class GalleryViewModel {
    private let repository: PhotoRepositoryProtocol

    var photos: [CachedPhoto] = []
    var isLoading = false
    var isLoadingMore = false
    var errorMessage: String?
    var isOfflineMode = false

    private var currentPage = 1
    private let pageSize = 20
    private var canLoadMore = true

    init(repository: PhotoRepositoryProtocol) {
        self.repository = repository
    }

    func onAppear() async {
        loadFromCache()
        await refresh()
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        currentPage = 1
        canLoadMore = true

        do {
            let fetched = try await repository.fetchAndCache(page: currentPage, limit: pageSize)
            photos = fetched
            isOfflineMode = false
            canLoadMore = fetched.count >= pageSize
        } catch {
            isOfflineMode = true
            loadFromCache()
            if photos.isEmpty {
                errorMessage = error.localizedDescription
            }
        }

        isLoading = false
    }

    func loadNextPageIfNeeded(currentItem: CachedPhoto?) async {
        guard let currentItem,
              let index = photos.firstIndex(where: { $0.id == currentItem.id }),
              index >= photos.count - 4,
              canLoadMore,
              !isLoadingMore,
              !isLoading else { return }

        isLoadingMore = true
        defer { isLoadingMore = false }

        let nextPage = currentPage + 1
        do {
            let fetched = try await repository.fetchAndCache(page: nextPage, limit: pageSize)
            guard !fetched.isEmpty else {
                canLoadMore = false
                return
            }
            currentPage = nextPage
            canLoadMore = fetched.count >= pageSize
            mergeUnique(fetched)
            isOfflineMode = false
        } catch {
            isOfflineMode = true
        }
    }

    private func loadFromCache() {
        do {
            let cached = try repository.loadCachedPhotos()
            if !cached.isEmpty {
                photos = cached
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func mergeUnique(_ incoming: [CachedPhoto]) {
        let existingIDs = Set(photos.map(\.id))
        let newItems = incoming.filter { !existingIDs.contains($0.id) }
        photos.append(contentsOf: newItems)
    }
}
