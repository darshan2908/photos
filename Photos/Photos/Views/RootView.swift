//
//  RootView.swift
//  Photos
//

import SwiftData
import SwiftUI

@MainActor
struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var authViewModel = AuthViewModel.makeDefault()

    var body: some View {
        Group {
            if authViewModel.isLoading && authViewModel.user == nil {
                ProgressView("Loading…")
            } else if authViewModel.isAuthenticated, let user = authViewModel.user {
                MainTabView(user: user, authViewModel: authViewModel)
            } else {
                LoginView(viewModel: authViewModel)
            }
        }
        .task {
            await authViewModel.bootstrap()
        }
    }
}
