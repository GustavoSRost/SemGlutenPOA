// SignUpView.swift

import SwiftUI

struct SignUpView: View {
    @Bindable var viewModel: AuthViewModel
    var onShowLogin: () -> Void

    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    private var passwordsMatch: Bool { password == confirmPassword }
    private var canSubmit: Bool {
        !viewModel.isLoading
        && !displayName.isEmpty
        && !email.isEmpty
        && password.count >= 6
        && passwordsMatch
    }

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 56))
                    .foregroundStyle(.green)
                Text(String(localized: "auth.signup.title"))
                    .font(.largeTitle.bold())
            }
            .padding(.top, 40)

            // Confirmation pending banner
            if viewModel.isEmailConfirmationPending {
                HStack {
                    Image(systemName: "envelope.badge")
                    Text(String(localized: "auth.email_confirmation"))
                        .font(.subheadline)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(.blue)
            }

            // Fields
            VStack(spacing: 12) {
                TextField(String(localized: "auth.signup.name.placeholder"), text: $displayName)
                    .textInputAutocapitalization(.words)
                    .textFieldStyle(.roundedBorder)

                TextField(String(localized: "auth.email.placeholder"), text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textFieldStyle(.roundedBorder)

                SecureField(String(localized: "auth.password.placeholder"), text: $password)
                    .textFieldStyle(.roundedBorder)

                SecureField(String(localized: "auth.signup.confirm_password.placeholder"), text: $confirmPassword)
                    .textFieldStyle(.roundedBorder)

                if !confirmPassword.isEmpty && !passwordsMatch {
                    Text(String(localized: "error.password_mismatch"))
                        .foregroundStyle(.red)
                        .font(.caption)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // Error
            if let msg = viewModel.errorMessage {
                Text(msg)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            // Submit
            Button {
                Task {
                    await viewModel.signUpWithEmail(
                        email: email,
                        password: password,
                        displayName: displayName
                    )
                }
            } label: {
                Group {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Text(String(localized: "auth.signup.submit"))
                    }
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!canSubmit)

            Divider()

            Button(String(localized: "auth.already_have_account")) {
                onShowLogin()
            }
            .font(.subheadline)

            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

#Preview {
    SignUpView(viewModel: AuthViewModel(), onShowLogin: {})
}
