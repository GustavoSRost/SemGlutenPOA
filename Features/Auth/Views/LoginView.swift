// LoginView.swift

import SwiftUI

struct LoginView: View {
    @Bindable var viewModel: AuthViewModel
    var onShowSignUp: () -> Void

    @State private var email = ""
    @State private var password = ""

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "fork.knife.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(.green)
                Text(String(localized: "auth.login.title"))
                    .font(.largeTitle.bold())
                Text(String(localized: "auth.login.subtitle"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 40)

            // Fields
            VStack(spacing: 12) {
                TextField(String(localized: "auth.email.placeholder"), text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                SecureField(String(localized: "auth.password.placeholder"), text: $password)
                    .textFieldStyle(.roundedBorder)
            }

            // Error
            if let msg = viewModel.errorMessage {
                Text(msg)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            // Login button
            Button {
                Task { await viewModel.loginWithEmail(email: email, password: password) }
            } label: {
                Group {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Text(String(localized: "auth.login.button"))
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading || email.isEmpty || password.isEmpty)

            // Sign In with Apple
            SignInWithAppleButton { viewModel, onShowSignUp in
                Task { await viewModel.signInWithApple() }
            }
            .appleSignInButton(viewModel: viewModel)

            Divider()

            Button(String(localized: "auth.no_account")) {
                onShowSignUp()
            }
            .font(.subheadline)

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Apple Sign-In button wrapper

private extension View {
    func appleSignInButton(viewModel: AuthViewModel) -> some View {
        self
    }
}

// Simple Apple button using system label
private struct SignInWithAppleButton: View {
    let action: (AuthViewModel, () -> Void) -> Void

    // Injected via init to avoid capturing issues
    init(_ action: @escaping (AuthViewModel, () -> Void) -> Void) {
        self.action = action
    }

    var body: some View {
        EmptyView() // replaced below via the actual call site
    }
}

// ── Actual Apple Sign-In button ────────────────────────────────────────────

struct AppleSignInButton: View {
    var viewModel: AuthViewModel

    var body: some View {
        Button {
            Task { await viewModel.signInWithApple() }
        } label: {
            Label(
                String(localized: "auth.apple.button"),
                systemImage: "apple.logo"
            )
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .tint(.primary)
        .disabled(viewModel.isLoading)
    }
}

// MARK: - Preview

#Preview {
    LoginView(viewModel: AuthViewModel(), onShowSignUp: {})
}
