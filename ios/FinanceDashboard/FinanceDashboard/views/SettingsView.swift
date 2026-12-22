import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var authViewModel: AuthViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    SettingsRow(title: "Profile", symbol: "person.crop.circle")
                    SettingsRow(title: "Notifications", symbol: "bell")
                }

                Section("Preferences") {
                    SettingsRow(title: "Appearance", symbol: "paintbrush")
                    SettingsRow(title: "Privacy and security", symbol: "lock.shield")
                }

                Section {
                    Text("Settings will be connected to your account in a later step.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    if let errorMessage = authViewModel.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    Button("Sign out", role: .destructive) {
                        Task {
                            await authViewModel.signOut()
                        }
                    }
                    .disabled(authViewModel.isWorking)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct SettingsRow: View {
    let title: String
    let symbol: String

    var body: some View {
        Label(title, systemImage: symbol)
    }
}
