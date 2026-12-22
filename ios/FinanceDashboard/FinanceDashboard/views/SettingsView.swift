import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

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
