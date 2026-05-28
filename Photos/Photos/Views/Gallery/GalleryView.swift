//
//  GalleryView.swift
//  Photos
//

import SwiftUI
import SwiftData

struct GalleryView: View {
    @Bindable var viewModel: GalleryViewModel

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.photos.isEmpty {
                    ProgressView("Loading wallpapers…")
                } else if viewModel.photos.isEmpty {
                    ContentUnavailableView(
                        "No Photos",
                        systemImage: "photo",
                        description: Text(viewModel.errorMessage ?? "Pull to refresh when online.")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.photos, id: \.id) { photo in
                                NavigationLink {
                                    PhotoDetailView(photo: photo)
                                } label: {
                                    PhotoCellView(photo: photo)
                                }
                                .buttonStyle(.plain)
                                .task {
                                    await viewModel.loadNextPageIfNeeded(currentItem: photo)
                                }
                            }
                        }
                        .padding()

                        if viewModel.isLoadingMore {
                            ProgressView()
                                .padding(.bottom)
                        }
                    }
                    .refreshable {
                        await viewModel.refresh()
                    }
                }
            }
            .navigationTitle("Gallery")
            .toolbar {
                if viewModel.isOfflineMode {
                    ToolbarItem(placement: .topBarTrailing) {
                        Label("Offline", systemImage: "wifi.slash")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let error = viewModel.errorMessage, !viewModel.photos.isEmpty {
                    Text(error)
                        .font(.caption)
                        .padding(8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 8)
                }
            }
        }
        .task {
            await viewModel.onAppear()
        }
    }
}

#Preview {
    GalleryView(
        viewModel: GalleryViewModel(
            repository: PhotoRepository(
                modelContext: PersistenceController.preview.mainContext
            )
        )
    )
    .modelContainer(PersistenceController.preview)
}
