import Foundation
import Combine
import Supabase

@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var session: Session?
    @Published private(set) var isCheckingSession = true
    @Published private(set) var isWorking = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?
    @Published private(set) var configurationError: String?

    private let client: SupabaseClient?

    init() {
        do {
            client = try SupabaseClientProvider.makeClient()
        } catch {
            client = nil
            configurationError = error.localizedDescription
            isCheckingSession = false
        }
    }

    func observeSession() async {
        guard let client else {
            isCheckingSession = false
            return
        }

        for await (_, session) in await client.auth.authStateChanges {
            self.session = session
            isCheckingSession = false
        }
    }

    func signIn(email: String, password: String) async {
        guard let client else { return }
        beginRequest()
        defer { isWorking = false }

        do {
            _ = try await client.auth.signIn(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(email: String, password: String) async {
        guard let client else { return }
        beginRequest()
        defer { isWorking = false }

        do {
            let response = try await client.auth.signUp(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password
            )
            if response.session == nil {
                statusMessage = "Check your email to confirm your account, then return here to sign in."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() async {
        guard let client else { return }
        beginRequest()
        defer { isWorking = false }

        do {
            try await client.auth.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearMessages() {
        errorMessage = nil
        statusMessage = nil
    }

    private func beginRequest() {
        errorMessage = nil
        statusMessage = nil
        isWorking = true
    }
}
