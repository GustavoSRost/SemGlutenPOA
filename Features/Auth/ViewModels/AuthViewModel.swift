// AuthViewModel.swift

import AuthenticationServices
import CryptoKit
import Foundation
import Observation
import Supabase

@Observable
final class AuthViewModel: NSObject {
    // MARK: - State

    var isLoading = false
    var errorMessage: String?
    var isEmailConfirmationPending = false
    var session: Session?

    // MARK: - SIWA continuation

    private var siwaContinuation: CheckedContinuation<ASAuthorization, Error>?
    private var currentNonce: String?

    // MARK: - Initialisation

    override init() {
        super.init()
        Task { await refreshSession() }
    }

    // MARK: - Session

    @MainActor
    func refreshSession() async {
        session = await SupabaseService.shared.currentSession
    }

    var isAuthenticated: Bool { session != nil }

    // MARK: - Email / Password

    @MainActor
    func loginWithEmail(email: String, password: String) async {
        await run {
            let s = try await SupabaseService.shared.signInWithEmail(email: email, password: password)
            self.session = s
        }
    }

    @MainActor
    func signUpWithEmail(email: String, password: String, displayName: String) async {
        await run {
            let response = try await SupabaseService.shared.signUpWithEmail(
                email: email,
                password: password,
                displayName: displayName
            )
            if response.session == nil {
                // Email confirmation required
                self.isEmailConfirmationPending = true
            } else {
                self.session = response.session
            }
        }
    }

    // MARK: - Sign In with Apple

    @MainActor
    func signInWithApple() async {
        await run {
            let nonce = randomNonce()
            self.currentNonce = nonce

            let authorization = try await withCheckedThrowingContinuation { [weak self] cont in
                self?.siwaContinuation = cont
                let provider = ASAuthorizationAppleIDProvider()
                let request = provider.createRequest()
                request.requestedScopes = [.fullName, .email]
                request.nonce = sha256(nonce)

                let controller = ASAuthorizationController(authorizationRequests: [request])
                controller.delegate = self
                controller.presentationContextProvider = self
                controller.performRequests()
            }

            guard
                let appleIdCredential = authorization.credential as? ASAuthorizationAppleIDCredential,
                let idTokenData = appleIdCredential.identityToken,
                let idToken = String(data: idTokenData, encoding: .utf8),
                let nonce = self.currentNonce
            else {
                throw AuthError.siwaFailed
            }

            let s = try await SupabaseService.shared.signInWithApple(idToken: idToken, nonce: nonce)
            self.session = s
        }
    }

    // MARK: - Sign out

    @MainActor
    func signOut() async {
        await run {
            try await SupabaseService.shared.signOut()
            self.session = nil
        }
    }

    // MARK: - Helpers

    @MainActor
    private func run(_ action: @escaping () async throws -> Void) async {
        isLoading = true
        errorMessage = nil
        do {
            try await action()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

// MARK: - SIWA Delegates

extension AuthViewModel: ASAuthorizationControllerDelegate {
    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        siwaContinuation?.resume(returning: authorization)
        siwaContinuation = nil
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        siwaContinuation?.resume(throwing: error)
        siwaContinuation = nil
    }
}

extension AuthViewModel: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Returns the key window on iOS 17+
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first { $0.isKeyWindow }
        ?? ASPresentationAnchor()
    }
}

// MARK: - Crypto helpers (SIWA nonce)

private func randomNonce(length: Int = 32) -> String {
    var randomBytes = [UInt8](repeating: 0, count: length)
    _ = SecRandomCopyBytes(kSecRandomDefault, length, &randomBytes)
    return randomBytes.map { String(format: "%02x", $0) }.joined()
}

private func sha256(_ input: String) -> String {
    let data = Data(input.utf8)
    let hash = SHA256.hash(data: data)
    return hash.compactMap { String(format: "%02x", $0) }.joined()
}

// MARK: - Errors

enum AuthError: LocalizedError {
    case siwaFailed

    var errorDescription: String? {
        switch self {
        case .siwaFailed: return "Sign In with Apple falhou. Tente novamente."
        }
    }
}
