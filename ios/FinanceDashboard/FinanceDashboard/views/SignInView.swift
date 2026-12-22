import SwiftUI

struct SignInView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var isCreatingAccount = false

    private var canSubmit: Bool {
        !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && !authViewModel.isWorking
            && authViewModel.configurationError == nil
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 10) {
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(.indigo)

                        Text("Savor")
                            .font(.largeTitle.bold())

                        Text("Your finances, in one place.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 36)

                    VStack(spacing: 14) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(16)
                            .background(
                                Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 14)
                            )

                        SecureField("Password", text: $password)
                            .textContentType(isCreatingAccount ? .newPassword : .password)
                            .padding(16)
                            .background(
                                Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                    }

                    if let configurationError = authViewModel.configurationError {
                        MessageText(
                            text: configurationError,
                            color: .orange
                        )
                    }

                    if let errorMessage = authViewModel.errorMessage {
                        MessageText(text: errorMessage, color: .red)
                    }

                    if let statusMessage = authViewModel.statusMessage {
                        MessageText(text: statusMessage, color: .green)
                    }

                    Button {
                        Task {
                            if isCreatingAccount {
                                await authViewModel.signUp(email: email, password: password)
                            } else {
                                await authViewModel.signIn(email: email, password: password)
                            }
                        }
                    } label: {
                        HStack {
                            if authViewModel.isWorking {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text(isCreatingAccount ? "Create account" : "Sign in")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.indigo)
                    .disabled(!canSubmit)

                    Button(isCreatingAccount ? "Already have an account? Sign in" : "Create an account") {
                        isCreatingAccount.toggle()
                        authViewModel.clearMessages()
                    }
                    .font(.subheadline.weight(.medium))
                }
                .frame(maxWidth: 440)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct MessageText: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(text)
    }
}
