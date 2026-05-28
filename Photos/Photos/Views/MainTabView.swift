//
//  MainTabView.swift
//  Photos
//

import SwiftData
import SwiftUI

struct MainTabView: View {
    let user: UserProfile
    @Bindable var authViewModel: AuthViewModel

    @Environment(\.modelContext) private var modelContext
    @State private var galleryViewModel: GalleryViewModel?

    var body: some View {
        TabView {
            Group {
                if let galleryViewModel {
                    GalleryView(viewModel: galleryViewModel)
                } else {
                    ProgressView()
                }
            }
            .tabItem {
                Label("Gallery", systemImage: "photo.on.rectangle.angled")
            }

            ProfileView(user: user, onLogout: { authViewModel.signOut() })
                .tabItem {
                    Label("Profile", systemImage: "person.circle")
                }
        }
        .onAppear {
            if galleryViewModel == nil {
                galleryViewModel = GalleryViewModel(
                    repository: PhotoRepository(modelContext: modelContext)
                )
            }
        }
    }
}
