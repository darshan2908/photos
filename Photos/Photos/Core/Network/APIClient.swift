//
//  APIClient.swift
//  Photos
//

import Foundation

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request URL."
        case .invalidResponse:
            return "Invalid server response."
        case .httpStatus(let code):
            return "Server returned status code \(code)."
        case .decodingFailed:
            return "Failed to decode response."
        }
    }
}

protocol APIClientProtocol: Sendable {
    func get<T: Decodable>(_ url: URL, as type: T.Type) async throws -> T
    func downloadData(from url: URL) async throws -> Data
}

struct APIClient: APIClientProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func get<T: Decodable>(_ url: URL, as type: T.Type) async throws -> T {
        let (data, response) = try await session.data(from: url)
        try validate(response: response)
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed
        }
    }

    func downloadData(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        try validate(response: response)
        return data
    }

    private func validate(response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200 ... 299).contains(http.statusCode) else {
            throw APIError.httpStatus(http.statusCode)
        }
    }
}
