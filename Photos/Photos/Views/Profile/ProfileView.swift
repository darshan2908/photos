//
//  ProfileView.swift
//  Photos
//

import SwiftData
import SwiftUI

struct ProfileView: View {
    let user: UserProfile
    let onLogout: () -> Void

    @Query private var cachedPhotos: [CachedPhoto]
    @State private var showLogoutConfirmation = false

    private var profileViewModel: ProfileViewModel {
        ProfileViewModel(user: user, cachedPhotoCount: cachedPhotos.count)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 16) {
                        avatar
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.title3.bold())
                            Text(user.email)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 8)
                }

                Section("Library") {
                    LabeledContent("Cached wallpapers", value: "\(cachedPhotos.count)")
                    LabeledContent("Offline access", value: "Enabled when images are downloaded")
                }

                Section {
                    Button(role: .destructive) {
                        showLogoutConfirmation = true
                    } label: {
                        Label("Log Out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Profile")
            .confirmationDialog(
                "Log out of your account?",
                isPresented: $showLogoutConfirmation,
                titleVisibility: .visible
            ) {
                Button("Log Out", role: .destructive, action: onLogout)
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    @ViewBuilder
    private var avatar: some View {
        if let url = user.photoURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                default:
                    initialsAvatar
                }
            }
            .frame(width: 64, height: 64)
            .clipShape(Circle())
        } else {
            initialsAvatar
        }
    }

    private var initialsAvatar: some View {
        Circle()
            .fill(Color.accentColor.opacity(0.2))
            .frame(width: 64, height: 64)
            .overlay {
                Text(profileViewModel.initials)
                    .font(.title2.bold())
                    .foregroundStyle(Color.accentColor)
            }
    }
}

#Preview {
    ProfileView(
        user: UserProfile(
            id: "1",
            name: "Jane Doe",
            email: "jane@example.com",
            photoURL: nil
        ),
        onLogout: {}
    )
    .modelContainer(PersistenceController.preview)
}
