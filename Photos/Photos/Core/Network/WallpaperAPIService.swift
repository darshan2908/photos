//
//  WallpaperAPIService.swift
//  Photos
//

import Foundation

protocol WallpaperAPIServiceProtocol: Sendable {
    func fetchPhotos(page: Int, limit: Int) async throws -> [WallpaperPhoto]
}

/// Uses the public Picsum Photos API (no API key required).
struct WallpaperAPIService: WallpaperAPIServiceProtocol {
    private let apiClient: APIClientProtocol
    private let baseURL = "https://picsum.photos/v2/list"

    init(apiClient: APIClientProtocol = APIClient()) {
        self.apiClient = apiClient
    }

    func fetchPhotos(page: Int, limit: Int) async throws -> [WallpaperPhoto] {
        guard var components = URLComponents(string: baseURL) else {
            throw APIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        return try await apiClient.get(url, as: [WallpaperPhoto].self)
    }
}
