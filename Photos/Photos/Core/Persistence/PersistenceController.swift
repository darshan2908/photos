//
//  PersistenceController.swift
//  Photos
//

import SwiftData

enum PersistenceController {
    static let shared: ModelContainer = {
        let schema = Schema([CachedPhoto.self])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @MainActor
    static var preview: ModelContainer = {
        let container = try! ModelContainer(
            for: CachedPhoto.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let sample = CachedPhoto(
            id: "0",
            author: "Preview Author",
            width: 1920,
            height: 1080,
            sourceURL: "https://picsum.photos",
            downloadURL: "https://picsum.photos/id/0/1920/1080"
        )
        container.mainContext.insert(sample)
        return container
    }()
}
