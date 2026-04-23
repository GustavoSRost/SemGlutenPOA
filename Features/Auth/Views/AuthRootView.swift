// AuthRootView.swift

import SwiftUI

struct AuthRootView: View {
    @State private var viewModel = AuthViewModel()
    @State private var showSignUp = false

    var body: some View {
        Group {
            if viewModel.isAuthenticated {
                MainTabView()
            } else {
                authFlow
            }
        }
        // Re-check session when app foregrounds
        .task {
            await viewModel.refreshSession()
        }
    }

    @ViewBuilder
    private var authFlow: some View {
        if showSignUp {
            SignUpView(viewModel: viewModel, onShowLogin: { showSignUp = false })
                .transition(.move(edge: .trailing))
        } else {
            LoginView(viewModel: viewModel, onShowSignUp: { showSignUp = true })
                .transition(.move(edge: .leading))
        }
    }
}

#Preview {
    AuthRootView()
}
